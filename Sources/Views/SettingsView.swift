import SwiftUI
import EventKit
import UniformTypeIdentifiers
import Sparkle

/// Preferences window accessible from the menu bar.
struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var calendarService: CalendarService
    
    let updater: SPUUpdater

    var body: some View {
        TabView {
            GeneralSettingsView()
                .environmentObject(appState)
                .tabItem {
                    Label("Général", systemImage: "gearshape")
                }

            AppearanceSettingsView()
                .environmentObject(appState)
                .tabItem {
                    Label("Apparence", systemImage: "paintbrush")
                }

            CalendarSettingsView()
                .environmentObject(appState)
                .tabItem {
                    Label("Calendriers", systemImage: "calendar")
                }
                
            UpdatesSettingsView(updater: updater)
                .tabItem {
                    Label("Mises à jour", systemImage: "arrow.triangle.2.circlepath")
                }
        }
        .frame(width: 520, height: 480)
        .onAppear {
            NSApp.activate(ignoringOtherApps: true)
            DispatchQueue.main.async {
                NSApp.keyWindow?.makeKeyAndOrderFront(nil)
                NSApp.keyWindow?.orderFrontRegardless()
            }
        }
    }
}

// MARK: - Updates Settings

struct UpdatesSettingsView: View {
    let updater: SPUUpdater
    @StateObject private var updaterViewModel: UpdaterViewModel
    @State private var automaticallyChecksForUpdates: Bool
    
    init(updater: SPUUpdater) {
        self.updater = updater
        _updaterViewModel = StateObject(wrappedValue: UpdaterViewModel(updater: updater))
        _automaticallyChecksForUpdates = State(initialValue: updater.automaticallyChecksForUpdates)
    }

    private var versionText: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Inconnue"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "Version \(version) (\(build))"
    }

    var body: some View {
        Form {
            Section {
                HStack(spacing: 12) {
                    Image(systemName: "arrow.triangle.2.circlepath.circle.fill")
                        .font(.system(size: 36))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(.tint)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("ScreenAlert")
                            .font(.headline)
                        Text(versionText)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Button("Vérifier maintenant…") {
                        updater.checkForUpdates()
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(!updaterViewModel.canCheckForUpdates)
                }

                Toggle("Vérifier automatiquement les mises à jour", isOn: $automaticallyChecksForUpdates)
                    .onChange(of: automaticallyChecksForUpdates) { _, newValue in
                        updater.automaticallyChecksForUpdates = newValue
                    }
            }
            
            Section {
                LabeledContent {
                    Button("Ouvrir les Réglages…") {
                        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_AppBundles") {
                            NSWorkspace.shared.open(url)
                        }
                    }
                } label: {
                    Label("Gestion des applications", systemImage: "lock.shield")
                }
            } header: {
                Text("Permission de mise à jour")
            } footer: {
                Text("Si les mises à jour automatiques échouent, macOS bloque peut-être l'installation. Vous devez autoriser ScreenAlert à gérer les applications.")
            }
        }
        .formStyle(.grouped)
    }
}

// MARK: - General Settings

struct GeneralSettingsView: View {
    @EnvironmentObject var appState: AppState

    private let alertOptions = [0, 1, 2, 3, 5, 10, 15]
    private let availableSnoozeValues = [1, 2, 3, 5, 10, 15, 30, 60]

    var body: some View {
        Form {
            // Alert timing & on/off
            Section {
                Picker("Alerte avant l'événement", selection: $appState.alertMinutesBefore) {
                    ForEach(alertOptions, id: \.self) { minutes in
                        if minutes == 0 {
                            Text("Pile à l'heure").tag(minutes)
                        } else {
                            Text("\(minutes) minute\(minutes > 1 ? "s" : "")").tag(minutes)
                        }
                    }
                }
                .pickerStyle(.menu)

                Toggle("Alertes activées", isOn: Binding(
                    get: { !appState.isPaused },
                    set: { appState.isPaused = !$0 }
                ))
            } footer: {
                Text("Quand activé, une alerte plein écran s'affichera avant chaque événement.")
            }

            // Snooze durations
            Section {
                ForEach(availableSnoozeValues, id: \.self) { minutes in
                    Toggle(snoozeLabel(minutes: minutes), isOn: Binding(
                        get: { appState.snoozeDurations.contains(minutes) },
                        set: { enabled in
                            if enabled {
                                appState.snoozeDurations.append(minutes)
                                appState.snoozeDurations.sort()
                            } else {
                                appState.snoozeDurations.removeAll { $0 == minutes }
                            }
                        }
                    ))
                }
            } header: {
                Text("Boutons de snooze")
            } footer: {
                Text("Sélectionnez les durées de snooze affichées sur l'alerte.")
            }

            // Sound
            Section {
                Toggle("Jouer un son", isOn: $appState.alertSoundEnabled)

                if appState.alertSoundEnabled {
                    Picker("Son", selection: $appState.alertSoundName) {
                        Text("Bip système").tag("")
                        ForEach(AppState.availableSounds, id: \.self) { name in
                            Text(name).tag(name)
                        }
                        Divider()
                        Text("Son personnalisé…").tag("__custom__")
                    }
                    .pickerStyle(.menu)

                    if appState.alertSoundName == "__custom__" {
                        LabeledContent {
                            Button("Choisir…") {
                                selectCustomSoundFile()
                            }
                        } label: {
                            if appState.customSoundPath.isEmpty {
                                Text("Aucun fichier sélectionné")
                                    .foregroundStyle(.secondary)
                            } else {
                                Text(URL(fileURLWithPath: appState.customSoundPath).lastPathComponent)
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                            }
                        }
                    }

                    LabeledContent("Volume") {
                        HStack {
                            Slider(value: Binding(
                                get: { Double(appState.alertVolume) },
                                set: { appState.alertVolume = Float($0) }
                            ), in: 0.0...1.0, step: 0.05)
                            Text("\(Int(appState.alertVolume * 100)) %")
                                .monospacedDigit()
                                .foregroundStyle(.secondary)
                                .frame(width: 44, alignment: .trailing)
                        }
                    }

                    LabeledContent("Aperçu du son") {
                        Button {
                            appState.playAlertSound()
                        } label: {
                            Label("Écouter", systemImage: "play.fill")
                        }
                    }
                }
            } header: {
                Text("Son")
            } footer: {
                if appState.alertSoundEnabled && appState.alertSoundName.isEmpty {
                    Text("Le volume ne s'applique pas au bip système. Choisissez un son pour régler le volume.")
                }
            }

            // Display
            Section("Affichage") {
                Picker("Écrans", selection: $appState.alertOnAllScreens) {
                    Text("Tous les écrans").tag(true)
                    Text("Écran principal uniquement").tag(false)
                }
                .pickerStyle(.menu)

                Toggle("Inclure les événements sur la journée entière", isOn: $appState.includeAllDayEvents)
            }

            // Launch at login
            Section {
                Toggle("Lancer au démarrage", isOn: Binding(
                    get: { appState.launchAtLogin },
                    set: { appState.launchAtLogin = $0 }
                ))
            } footer: {
                Text("L'application se lancera automatiquement à l'ouverture de session.")
            }

            // Test
            Section("Test") {
                LabeledContent("Alerte plein écran") {
                    Button("Tester maintenant") {
                        AlertScheduler.shared.showTestAlert()
                    }
                }
            }
        }
        .formStyle(.grouped)
    }

    private func snoozeLabel(minutes: Int) -> String {
        if minutes < 60 {
            return "\(minutes) minute\(minutes > 1 ? "s" : "")"
        }
        let hours = minutes / 60
        return "\(hours) heure\(hours > 1 ? "s" : "")"
    }

    private func selectCustomSoundFile() {
        let panel = NSOpenPanel()
        panel.title = "Choisir un fichier son"
        panel.allowedContentTypes = [
            .audio,
            .mp3,
            .wav,
            .aiff
        ]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true

        if panel.runModal() == .OK, let url = panel.url {
            appState.customSoundPath = url.path
        }
    }
}

// MARK: - Appearance Settings

struct AppearanceSettingsView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        Form {
            // Overlay
            Section("Fond de l'alerte") {
                LabeledContent("Opacité") {
                    HStack {
                        Slider(value: $appState.overlayOpacity, in: 0.3...1.0, step: 0.05)
                        Text("\(Int(appState.overlayOpacity * 100)) %")
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                            .frame(width: 44, alignment: .trailing)
                    }
                }

                ColorPicker("Couleur de fond", selection: overlayColorBinding, supportsOpacity: false)
            }

            // Accent color
            Section("Bouton Rejoindre") {
                ColorPicker("Couleur du bouton", selection: accentColorBinding, supportsOpacity: false)
            }

            // Button style (Liquid Glass needs macOS 26+)
            if isLiquidGlassAvailable {
                Section {
                    Toggle("Style Liquid Glass", isOn: $appState.alertGlassStyle)
                } header: {
                    Text("Style de l'alerte")
                } footer: {
                    Text("Utilise l'effet verre de macOS pour l'alerte : fond flouté et boutons en verre. Désactivé : fond et boutons pleins.")
                }
            }

            // Preview
            Section("Aperçu") {
                ZStack {
                    if appState.usesAlertGlassStyle {
                        Rectangle().fill(.ultraThinMaterial)
                        appState.overlayColor.opacity(appState.overlayOpacity * glassOverlayOpacityFactor)
                    } else {
                        appState.overlayColor.opacity(appState.overlayOpacity)
                    }

                    VStack(spacing: 12) {
                        Text("Réunion d'exemple")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)

                        Text("Dans 2 min 30 s")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(.white.opacity(0.7))

                        HStack(spacing: 12) {
                            previewButton(title: "5 min", prominent: false)
                            previewButton(title: "Rejoindre", prominent: true)
                            previewButton(title: "Fermer", prominent: false)
                        }
                    }
                    .padding(20)
                }
                .frame(height: 160)
                .adaptiveConcentricClip(minimumRadius: 12)
            }
        }
        .formStyle(.grouped)
    }

    @ViewBuilder
    private func previewButton(title: String, prominent: Bool) -> some View {
        if appState.usesAlertGlassStyle {
            Button {} label: {
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white)
            }
            .adaptiveGlassButtonStyle()
            .tint(prominent ? appState.accentColor : nil)
            .buttonBorderShape(.capsule)
            .allowsHitTesting(false)
        } else {
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    prominent ? appState.accentColor : Color.white.opacity(0.15),
                    in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                )
        }
    }

    // MARK: - Color Bindings

    private var overlayColorBinding: Binding<Color> {
        Binding(
            get: {
                Color(red: appState.overlayColorRed, green: appState.overlayColorGreen, blue: appState.overlayColorBlue)
            },
            set: { newColor in
                if let components = newColor.cgColor?.components, components.count >= 3 {
                    appState.overlayColorRed = Double(components[0])
                    appState.overlayColorGreen = Double(components[1])
                    appState.overlayColorBlue = Double(components[2])
                }
            }
        )
    }

    private var accentColorBinding: Binding<Color> {
        Binding(
            get: {
                Color(red: appState.accentColorRed, green: appState.accentColorGreen, blue: appState.accentColorBlue)
            },
            set: { newColor in
                if let components = newColor.cgColor?.components, components.count >= 3 {
                    appState.accentColorRed = Double(components[0])
                    appState.accentColorGreen = Double(components[1])
                    appState.accentColorBlue = Double(components[2])
                }
            }
        )
    }
}

// MARK: - Calendar Settings

struct CalendarSettingsView: View {
    @EnvironmentObject var calendarService: CalendarService
    @EnvironmentObject var appState: AppState

    var body: some View {
        Form {
            if calendarService.calendars.isEmpty {
                ContentUnavailableView("Aucun calendrier disponible", systemImage: "calendar.badge.exclamationmark")
            } else {
                Section("Sélectionnez les calendriers à surveiller") {
                    ForEach(calendarService.calendars, id: \.calendarIdentifier) { calendar in
                        Toggle(isOn: calendarBinding(for: calendar)) {
                            HStack {
                                Circle()
                                    .fill(Color(nsColor: calendar.color ?? .systemGray))
                                    .frame(width: 10, height: 10)
                                Text(calendar.title)
                                Spacer()
                                Text(calendar.source?.title ?? "")
                                    .foregroundStyle(.secondary)
                                    .font(.caption)
                            }
                        }
                    }
                }

                Section {
                    HStack {
                        Spacer()
                        Button("Tout activer") {
                            appState.excludedCalendarIDs.removeAll()
                            CalendarService.shared.refreshEvents()
                        }

                        Button("Tout désactiver") {
                            appState.excludedCalendarIDs = Set(calendarService.calendars.map(\.calendarIdentifier))
                            CalendarService.shared.refreshEvents()
                        }
                    }
                } footer: {
                    Text("Les calendriers désactivés ne déclencheront pas d'alertes et n'apparaîtront pas dans la liste des événements.")
                }
            }
        }
        .formStyle(.grouped)
    }

    private func calendarBinding(for calendar: EKCalendar) -> Binding<Bool> {
        Binding(
            get: {
                !appState.excludedCalendarIDs.contains(calendar.calendarIdentifier)
            },
            set: { enabled in
                if enabled {
                    appState.excludedCalendarIDs.remove(calendar.calendarIdentifier)
                } else {
                    appState.excludedCalendarIDs.insert(calendar.calendarIdentifier)
                }
                CalendarService.shared.refreshEvents()
            }
        )
    }
}

// MARK: - CalendarEvent manual init for testing

extension CalendarEvent {
    init(
        id: String,
        title: String,
        startDate: Date,
        endDate: Date,
        calendarTitle: String,
        calendarColor: NSColor,
        notes: String?,
        url: URL?,
        location: String?,
        videoLink: VideoLink?
    ) {
        self.id = id
        self.title = title
        self.startDate = startDate
        self.endDate = endDate
        self.calendarTitle = calendarTitle
        self.calendarColor = calendarColor
        self.notes = notes
        self.url = url
        self.location = location
        self.videoLink = videoLink
    }
}
