// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 huamidev
import SwiftUI
import UniformTypeIdentifiers

private enum IncomingShareOffer {
    case plist(PlistImportOffer)
    case wallpaper(SharedWallpaperOffer)
}

struct ContentView: View {
    @StateObject private var model = GestaltManager()
    @StateObject private var systemSettings = SystemSettingsModel()
    @StateObject private var customizations = CustomizationModel()
    @StateObject private var launchCatalog = LaunchArtworkCatalogModel()
    @ObservedObject private var starPrompt = StarPromptController.shared
    @Environment(\.scenePhase) private var scenePhase
    @State private var importOffer: PlistImportOffer?
    @State private var showsImportConfirmation = false
    @State private var wallpaperOffer: SharedWallpaperOffer?
    @State private var showsWallpaperConfirmation = false
    @State private var showsSharedWallpapers = false
    @State private var isCheckingSharedImport = false
    @State private var pendingSharedImport = false
    /// A file opened from Files while GestaltX was busy (for example reading at launch).
    @State private var pendingFileImport: URL?
    @State private var capturingDirectImports = 0
    @State private var sharesFile: TemporaryExport?
    @State private var activeExport: TemporaryExport?
    @State private var showsChanges = false
    @State private var asksRespring = false
    @State private var showsShareNotice = false
    @AppStorage("GestaltX.sharedImportNotice.v1") private var sharedImportNoticeShown = false
    @State private var selectedTab = 0
    @State private var didStart = false
    @State private var didAutoRead = false
    #if targetEnvironment(simulator)
    @State private var previewCategory: CapabilityCategory?
    #endif
    @AppStorage("GestaltX.acceptedWelcome.v1") private var acceptedWelcome = false

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack { tools }
                .tabItem { Label(L("Tools"), systemImage: "square.grid.2x2") }.tag(0)
            NavigationStack { FieldsView() }
                .tabItem { Label(L("MG Control"), systemImage: "slider.horizontal.3") }.tag(1)
            NavigationStack { BackupsView(share: presentShare, importFile: { importFile($0) }) }
                .tabItem { Label(L("Backups"), systemImage: "clock.arrow.circlepath") }.tag(2)
            NavigationStack { AboutView() }
                .tabItem { Label(L("About"), systemImage: "info.circle") }.tag(3)
        }
        .environmentObject(model)
        .tint(.blue)
        #if targetEnvironment(simulator)
        .sheet(item: $previewCategory) { category in
            NavigationStack { CategoryView(category: category) }.environmentObject(model)
        }
        #endif
        .sheet(isPresented: Binding(get: { !acceptedWelcome && !isPreviewSession }, set: { _ in })) {
            WelcomeView { acceptedWelcome = true }
        }
        .sheet(isPresented: $starPrompt.isPresented, onDismiss: { starPrompt.sheetDismissed() }) {
            StarPromptView(controller: starPrompt)
        }
        .sheet(item: $sharesFile, onDismiss: {
            activeExport?.cleanUp()
            activeExport = nil
        }) { ShareSheet(export: $0) }
        .sheet(isPresented: $showsChanges) { ChangeReviewView().environmentObject(model) }
        .sheet(isPresented: $showsSharedWallpapers) {
            NavigationStack {
                WallpapersView(model: customizations)
                    .toolbar { ToolbarItem(placement: .topBarTrailing) { Button(L("Done")) { showsSharedWallpapers = false } } }
            }
        }
        .fullScreenCover(isPresented: $model.isRespringing) { NeoSpringView() }
        .alert(L("GestaltX"), isPresented: Binding(get: { model.message != nil && !showsChanges }, set: { if !$0 { model.message = nil } })) {
            Button(L("OK"), role: .cancel) { model.message = nil }
        } message: { Text(model.message ?? "") }
        .alert(L("Respring now?"), isPresented: $asksRespring) {
            Button(L("Cancel"), role: .cancel) {}
            Button(L("Respring")) { model.isRespringing = true }
        } message: { Text(L("This will attempt to restart SpringBoard using NeoSpring.")) }
        .alert(L(importOffer?.archive == nil ? "Import Plist" : "Import Backup Archive"), isPresented: $showsImportConfirmation) {
            Button(L("Cancel"), role: .cancel) {
                if let offer = importOffer { model.discardImport(offer) }
                importOffer = nil
                pendingSharedImport = true
            }
            Button(L("Import")) {
                guard let offer = importOffer else { return }
                isCheckingSharedImport = true
                importOffer = nil
                pendingSharedImport = true
                Task {
                    if await model.acceptImport(offer) { selectedTab = 2 }
                    isCheckingSharedImport = false
                    resumePendingImports()
                }
            }
        } message: {
            Text(verbatim: (importOffer?.name ?? "") + "\n\n" + importMessage)
        }
        .alert(L("Import Wallpaper"), isPresented: $showsWallpaperConfirmation) {
            Button(L("Cancel"), role: .cancel) {
                if let offer = wallpaperOffer {
                    do { try offer.inbox.acknowledge(offer.entry) } catch { model.message = error.localizedDescription }
                    offer.cleanUp()
                }
                wallpaperOffer = nil
                pendingSharedImport = true
            }
            Button(L("Import")) {
                guard let offer = wallpaperOffer else { return }
                wallpaperOffer = nil
                isCheckingSharedImport = true
                Task {
                    let imported = await customizations.importWallpaper(offer.file, id: offer.id)
                    if imported {
                        do {
                            try offer.inbox.acknowledge(offer.entry)
                            showsSharedWallpapers = true
                        } catch { model.message = error.localizedDescription }
                    } else {
                        model.message = customizations.message
                        customizations.message = nil
                        offer.inbox.reject(offer.entry)
                    }
                    offer.cleanUp()
                    pendingSharedImport = true
                    isCheckingSharedImport = false
                    await resumeSharedImports()
                }
            }
        } message: {
            Text(verbatim: (wallpaperOffer?.name ?? "") + "\n\n" + L("Import this wallpaper pack? It will be added to Wallpaper Settings."))
        }
        .alert(L("Import Plist"), isPresented: $showsShareNotice) {
            Button(L("OK"), role: .cancel) {}
        } message: {
            Text(L("Import a plist from Files in the Backups tab, or share it to GestaltX. After you confirm, the file is saved to Backups, where you can restore it to this device or open it for editing."))
        }
        .onOpenURL { url in
            if url.scheme?.lowercased() == SharedAppGroups.hostURLScheme.lowercased(), url.host == "share" {
                Task { await checkSharedImport() }
            } else if url.isFileURL {
                if SharedPlistInbox.isWallpaperName(url.lastPathComponent) {
                    do {
                        // Own the bytes before deferring presentation.
                        let capture = SharedWallpaperImports.capture(url, in: try SharedWallpaperImports.inbox())
                        capturingDirectImports += 1
                        pendingSharedImport = true
                        Task {
                            do {
                                _ = try await withTaskCancellationHandler {
                                    try await capture.value
                                } onCancel: { capture.cancel() }
                                capturingDirectImports -= 1
                                guard !Task.isCancelled else { return }
                                await resumeSharedImports()
                            } catch {
                                capturingDirectImports -= 1
                                if !Task.isCancelled && !(error is CancellationError) { model.message = error.localizedDescription }
                            }
                        }
                    } catch { model.message = error.localizedDescription }
                } else {
                    importFile(url)
                }
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active && !isPreviewSession {
                launchCatalog.refreshIfLoaded()
                Task { await checkSharedImport() }
            }
        }
        .onChange(of: model.isBusy) { _, busy in
            if !busy { resumePendingImports() }
        }
        .onChange(of: showsImportConfirmation) { _, shown in
            if !shown { resumePendingImports() }
        }
        .onChange(of: showsWallpaperConfirmation) { _, shown in
            if !shown { resumePendingImports() }
        }
        .onChange(of: showsChanges) { _, shown in
            if !shown { resumePendingImports() }
        }
        .task(id: acceptedWelcome) {
            if acceptedWelcome && !isPreviewSession { await launchCatalog.migrateBackups() }
        }
        .onChange(of: acceptedWelcome) { _, accepted in
            if accepted && !isPreviewSession {
                Task { await autoRead(); showShareNoticeIfNeeded() }
                starPrompt.startIfEligible()
            }
        }
        .task {
            guard !didStart else { return }
            didStart = true
            if acceptedWelcome && !isPreviewSession { starPrompt.startIfEligible() }
            await model.reloadBackups()
            #if targetEnvironment(simulator)
            let arguments = ProcessInfo.processInfo.arguments
            if let flag = arguments.firstIndex(of: "--preview-document"), arguments.indices.contains(flag + 1) {
                await model.open(URL(fileURLWithPath: arguments[flag + 1]))
            }
            if let flag = arguments.firstIndex(of: "--preview-tab"), arguments.indices.contains(flag + 1), let tab = Int(arguments[flag + 1]) {
                selectedTab = tab
            }
            if arguments.contains("--preview-review") {
                if !arguments.contains("--preview-cache-option") { model.choices["pencil"] = .enable }
                showsChanges = true
            }
            if arguments.contains("--preview-cache-option") {
                model.stageCacheOption(.enable)
            }
            if let flag = arguments.firstIndex(of: "--preview-category"), arguments.indices.contains(flag + 1) {
                previewCategory = CapabilityCategory(rawValue: arguments[flag + 1])
            }
            if arguments.contains("--preview-document") || arguments.contains("--preview-tab") { return }
            #endif
            if acceptedWelcome { await autoRead(); showShareNoticeIfNeeded() }
        }
    }

    private var isPreviewSession: Bool {
        #if targetEnvironment(simulator)
        let arguments = ProcessInfo.processInfo.arguments
        return arguments.contains("--preview-tab") || arguments.contains("--preview-document")
        #else
        return false
        #endif
    }

    private func autoRead() async {
        guard !didAutoRead else { return }
        didAutoRead = true
        defer { resumePendingImports() }
        if await checkSharedImport() || model.hasDocument { return }
        // A plist opened from Files at launch may be verifying; read the device after it.
        while model.isBusy { try? await Task.sleep(for: .milliseconds(100)) }
        await model.connect(showErrorAlert: false)
    }

    private var importMessage: String {
        let warning = L("Make sure you know where this file came from. Do not restore files from unknown sources.")
        guard let archive = importOffer?.archive else { return L("Save this plist to Backups?") + "\n\n" + warning }
        return String(format: L("This archive contains %lld backups and GestaltX settings. Add them to Backups? Existing backups are kept."),
                      Int64(archive.backupCount)) + "\n\n" + warning
    }

    /// Imports go to the backup library, so staged edits do not need to be resolved first.
    private var canPresentSharedImport: Bool {
        acceptedWelcome && !model.isBusy && !showsChanges && !model.isRespringing
            && importOffer == nil && !showsImportConfirmation
            && wallpaperOffer == nil && !showsWallpaperConfirmation && !showsSharedWallpapers
            && !customizations.busy && !customizations.isPresenting && customizations.message == nil
            && sharesFile == nil && !asksRespring && !showsShareNotice && model.message == nil
    }

    /// Reads a plist from Files or Open In and asks to save it to Backups.
    /// Imports never depend on staged changes. While GestaltX is busy, the file waits
    /// instead of being refused, so opening a plist at launch works.
    private func importFile(_ url: URL) {
        guard acceptedWelcome, !model.isBusy, importOffer == nil, !showsImportConfirmation,
              wallpaperOffer == nil, !showsWallpaperConfirmation,
              !isCheckingSharedImport, !model.isRespringing else {
            pendingFileImport = url
            return
        }
        pendingFileImport = nil
        isCheckingSharedImport = true
        Task {
            importOffer = await model.prepareFileImport(url)
            isCheckingSharedImport = false
            if importOffer != nil { showsImportConfirmation = true }
        }
    }

    private func resumePendingImports() {
        if let url = pendingFileImport { importFile(url) }
        else if pendingSharedImport { Task { await resumeSharedImports() } }
    }

    private func resumeSharedImports() async {
        guard acceptedWelcome, !isPreviewSession else { return }
        if await checkSharedImport() { return }
        // Initial automatic reading may have yielded to an import that was
        // subsequently cancelled or rejected. Resume it when the queue empties.
        if didAutoRead && !model.hasDocument && !model.isBusy {
            await model.connect(showErrorAlert: false)
        }
    }

    @discardableResult
    private func checkSharedImport() async -> Bool {
        guard acceptedWelcome else { return false }
        guard !isCheckingSharedImport, importOffer == nil, wallpaperOffer == nil else { return true }
        do {
            let inboxes = [try DirectFileImports.inbox(), try SharedWallpaperImports.inbox()]
                + SharedAppGroups.inboxes + SharedAppGroups.wallpaperInboxes
            let entries = try SharedImportQueue.snapshot(in: inboxes)
            guard !entries.isEmpty else {
                pendingSharedImport = capturingDirectImports > 0
                return pendingSharedImport
            }
            guard canPresentSharedImport else {
                pendingSharedImport = true
                return true
            }
            pendingSharedImport = false
            isCheckingSharedImport = true
            defer { isCheckingSharedImport = false }
            sharedImportNoticeShown = true
            let selection: SharedImportQueue.Selection<IncomingShareOffer> = await SharedImportQueue.next(in: entries) { inbox, entry in
                guard canPresentSharedImport else { return .deferred(nil) }
                if inbox.kind == .wallpaper {
                    do { return .ready(.wallpaper(try await SharedWallpaperImports.prepare(entry, from: inbox))) }
                    catch {
                        if SharedPlistError.canRetry(error) { return .deferred(error.localizedDescription) }
                        inbox.reject(entry)
                        return .rejected(error.localizedDescription)
                    }
                }
                switch await model.prepareSharedPlist(entry, from: inbox) {
                case .ready(let offer): return .ready(.plist(offer))
                case .deferred(let message): return .deferred(message)
                case .rejected(let message): return .rejected(message)
                }
            }
            switch selection {
            case .ready(let offer):
                // Preparing the offer suspends, so recheck presentation after
                // that await; the unacknowledged inbox file remains available
                // when the new modal/busy gate clears.
                guard canPresentSharedImport else {
                    if case .wallpaper(let wallpaper) = offer { wallpaper.cleanUp() }
                    pendingSharedImport = true
                    return true
                }
                pendingSharedImport = true
                switch offer {
                case .plist(let plist): importOffer = plist; showsImportConfirmation = true
                case .wallpaper(let wallpaper): wallpaperOffer = wallpaper; showsWallpaperConfirmation = true
                }
            case .deferred(let message):
                // A UI/busy gate resumes automatically. A deferral with a message
                // waits for the next foreground/share event, avoiding an
                // isBusy -> retry -> isBusy loop on the same retained file.
                pendingSharedImport = message == nil
                if let message { model.message = message }
            case .empty(let lastRejection):
                pendingSharedImport = false
                if let lastRejection { model.message = lastRejection }
            }
            return selection.blocksAutomaticRead
        } catch {
            model.message = error.localizedDescription
            return true
        }
    }

    private func showShareNoticeIfNeeded() {
        guard !sharedImportNoticeShown, acceptedWelcome, !isPreviewSession,
              importOffer == nil, model.message == nil, !pendingSharedImport else { return }
        sharedImportNoticeShown = true
        showsShareNotice = true
    }

    private func presentShare(_ export: TemporaryExport) {
        guard sharesFile == nil, activeExport == nil else { export.cleanUp(); return }
        activeExport = export
        sharesFile = export
    }

    private var tools: some View {
        Form {
            Section(L("Device")) {
                LabeledContent(L("Model"), value: model.hasDocument ? model.displayedName : UIDevice.current.model)
                LabeledContent("iOS", value: "\(UIDevice.current.systemVersion) (\(VersionSupport.label))")
                LabeledContent(L("Status"), value: L(model.hasDocument ? (model.sourceIsDevice ? "Connected" : "Local File") : (model.isBusy ? "Reading…" : "Not Loaded")))
                if let document = model.working {
                    LabeledContent("CacheExtra", value: String(document.extra.count))
                }
            }
            Section {
                Button { Task { await model.connect() } } label: {
                    Label(L(model.isBusy ? "Reading…" : model.hasDocument ? "Read Again" : "Read MobileGestalt"), systemImage: "arrow.clockwise")
                }.disabled(model.isBusy || model.changeCount > 0)
            }
            Section(L("Device Pairing")) {
                NavigationLink { DeviceConnectionView() } label: {
                    Label(L("Pairing & Device Connection"), systemImage: "link.badge.plus")
                }
            }
            Section("MobileGestalt") {
                ForEach(CapabilityCategory.allCases) { category in
                    NavigationLink { CategoryView(category: category) } label: {
                        Label(L(category.rawValue), systemImage: category.symbol)
                    }
                    .disabled(!model.hasDocument || model.isBusy)
                }
                NavigationLink { GestaltAuditView() } label: {
                    Label(L("Check Unofficial Settings"), systemImage: "checkmark.shield")
                }
                .disabled(!model.hasDocument || model.isBusy)
            }
            Section(L("Customization")) {
                NavigationLink { SystemSettingsView(model: systemSettings) } label: {
                    Label(L("System Settings"), systemImage: "gearshape")
                }.disabled(model.isBusy)
                NavigationLink { WallpapersView(model: customizations) } label: {
                    Label(L("Wallpaper Settings"), systemImage: "photo.on.rectangle.angled")
                }.disabled(model.isBusy)
                NavigationLink { LaunchArtworkApplicationsView(customizations: customizations, catalog: launchCatalog) } label: {
                    Label(L("App Launch Images"), systemImage: "app.badge")
                }
                NavigationLink { AppSoundApplicationsView(customizations: customizations) } label: {
                    Label(L("App Audio Library"), systemImage: "bell.badge")
                }.disabled(model.isBusy)
                NavigationLink { DialerThemerView() } label: {
                    Label(L("Dialer Themer"), systemImage: "circle.grid.3x3")
                }.disabled(model.isBusy)
            }
            Section {
                Button { showsChanges = true } label: {
                    HStack {
                        Label(L("Apply Changes"), systemImage: "checkmark")
                        Spacer()
                        if model.changeCount > 0 { Text(String(model.changeCount)).foregroundStyle(.secondary) }
                    }
                    .foregroundStyle(model.changeCount == 0 || model.isBusy ? Color(uiColor: .tertiaryLabel) : Color.blue)
                }
                .disabled(model.changeCount == 0 || model.isBusy)
                Button(role: .destructive) { model.clearStaged() } label: {
                    Label(L("Discard Changes"), systemImage: "xmark")
                        .foregroundStyle(model.changeCount == 0 || model.isBusy ? Color(uiColor: .tertiaryLabel) : Color.red)
                }
                .disabled(model.changeCount == 0 || model.isBusy)
                Button {
                    if let export = model.exportDocument() { presentShare(export) }
                } label: { Label(L("Export Plist"), systemImage: "square.and.arrow.up") }
                    .disabled(!model.canExportDocument)
                Button { asksRespring = true } label: { Label(L("Respring"), systemImage: "arrow.trianglehead.2.clockwise.rotate.90") }
                    .disabled(model.isBusy)
            } header: {
                Text(L("Actions"))
            } footer: {
                if model.hasDocument && model.changeCount > 0 {
                    Text(L("Apply or discard staged changes before exporting. Backups are in the Backups tab."))
                }
            }
            if model.needsRespring {
                Section { Label(L("Some changes require a device restart."), systemImage: "info.circle").font(.footnote).foregroundStyle(.secondary) }
            }
            Section(L("Extended Tools")) {
                NavigationLink { ContainerCacheView() } label: {
                    Label(L("Container Cache Cleaner"), systemImage: "externaldrive.badge.minus")
                }.disabled(model.isBusy)
            }
            Section { NavigationLink { SessionLogView() } label: { Label(L("Log"), systemImage: "text.alignleft") } }
        }
        .navigationTitle("GestaltX")
        .toolbar { ToolbarItem(placement: .topBarTrailing) { if model.isBusy { ProgressView() } } }
    }
}

struct CategoryView: View {
    let category: CapabilityCategory
    @EnvironmentObject private var model: GestaltManager
    @AppStorage("GestaltX.showsBuiltInPresets.v1") private var showsBuiltIn = false
    private let machine = GestaltAudit.liveMachine()

    private var capabilities: [Capability] { Capability.all.filter { $0.category == category } }
    private func isBuiltIn(_ capability: Capability) -> Bool { GestaltAudit.isBuiltIn(capability.id, machine: machine) }
    /// A built-in preset is hidden only while it has nothing to show: no staged choice
    /// and no value that differs from the original.
    private func isHidden(_ capability: Capability) -> Bool {
        !showsBuiltIn && isBuiltIn(capability) && (model.choices[capability.id] ?? .keep) == .keep
            && !model.differsFromOriginal(capability)
    }

    @State private var asksInternalBuild = false
    var body: some View {
        Form {
            if category == .display {
                Section {
                    Picker(L("Dynamic Island Layout"), selection: $model.subtype) {
                        Text(L("Keep Current")).tag(0)
                        Text("iPhone 14 Pro · 2556").tag(2556)
                        Text("iPhone 14 Pro Max · 2796").tag(2796)
                        Text("iPhone Air · 2736").tag(2736)
                        Text("iPhone 16 Pro · 2622").tag(2622)
                        Text("iPhone 16 Pro Max · 2868").tag(2868)
                    }
                    .onChange(of: model.subtype) { _, value in if value != 0 { model.choices["dynamicIsland"] = .keep } }
                    if let error = model.artworkEditingError {
                        Text(error.localizedDescription).font(.caption).foregroundStyle(.secondary)
                    }
                }.disabled(model.artworkEditingError != nil)
            }
            if category == .device {
                Section(L("Device Identity")) {
                    Toggle(L("Change Model Name"), isOn: $model.changesName)
                    if model.changesName {
                        TextField(L("Model Name"), text: $model.modelName).autocorrectionDisabled()
                        Text(L("A device restart may be required.")).font(.caption).foregroundStyle(.secondary)
                    }
                    if let error = model.artworkEditingError {
                        Text(error.localizedDescription).font(.caption).foregroundStyle(.secondary)
                    }
                }.disabled(model.artworkEditingError != nil)
            }
            if category == .intelligence {
                Section {
                    Picker(L("Region Code"), selection: $model.regionCodeID) {
                        ForEach(RegionPreset.all) { Text(L($0.title)).tag($0.id) }
                    }
                    if model.regionCodeID != "keep" { Text(L("A device restart may be required.")).font(.caption).foregroundStyle(.secondary) }
                } footer: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(L("Usually, changing the region code is enough. There is no need to change Sales Region."))
                        Text(L("* If you previously changed Sales Region, restore your device's original sales region and apply it first."))
                    }
                }
                Section {
                    Picker(L("Sales Region"), selection: $model.regionID) {
                        ForEach(RegionPreset.all) { Text(L($0.title)).tag($0.id) }
                    }
                    if model.regionID != "keep" { Text(L("Restart the device after changing the region.")).font(.caption).foregroundStyle(.secondary) }
                } footer: {
                    Text(L("Changing the sales-region suffix may cause verification tools to report a mismatch with factory information."))
                }
                Section {
                    Picker(L("Model Number"), selection: $model.modelID) {
                        ForEach(model.modelPresets) { Text($0.displayTitle).tag($0.id) }
                    }
                    HStack(alignment: .firstTextBaseline) {
                        if model.modelID != "keep" {
                            Text(L("A device restart may be required after changing the model number.")).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 8)
                        Button(L("Revert")) { Task { await model.restoreCapability(ModelPreset.restoration) } }
                            .font(.caption).buttonStyle(.borderless)
                            .disabled(!model.canRestore(ModelPreset.restoration))
                    }
                } footer: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(L("Listed values apply to iPhone Air, iPhone 18 Pro and iPhone 18 Pro Max only. Choosing a model number that does not match your hardware can make verification tools report a mismatch."))
                        if model.modelPresets.contains(where: { $0.id == ModelPreset.usEquivalentID }) {
                            Text(L("The US model for this device is looked up from its hardware model and original model number."))
                        }
                    }
                }
            }
            Section {
                ForEach(capabilities.filter { !isHidden($0) }) { capability in
                    VStack(alignment: .leading, spacing: 4) {
                    Picker(selection: Binding(
                        get: { model.choices[capability.id] ?? .keep },
                        set: {
                            if capability.requiresEnableConfirmation, $0 == .enable,
                               model.choices[capability.id] != .enable {
                                asksInternalBuild = true
                                return
                            }
                            model.choices[capability.id] = $0
                            if capability.id == "dynamicIsland" && $0 != .keep { model.subtype = 0 }
                        }
                    )) {
                        ForEach(capability.availableChoices) { choice in
                            let title = capability.id == "siriOnDevice" && choice == .disable
                                ? "Restore Original" : choice.title
                            Text(L(title)).tag(choice)
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Text(L(capability.title))
                            if capability.caution {
                                Image(systemName: "exclamationmark.triangle").font(.caption2).foregroundStyle(.orange)
                                    .accessibilityLabel(L("Experimental"))
                            }
                        }
                    }.pickerStyle(.menu)
                    if capability.requiresEnableConfirmation || capability.id == "siriOnDevice" || capability.id == "siriAIMode" {
                        Text(L(capability.detail)).font(.caption).foregroundStyle(.secondary)
                    }
                    HStack(alignment: .firstTextBaseline) {
                        if (model.choices[capability.id] ?? .keep) != .keep {
                            Text(L(capability.effectHint)).font(.caption).foregroundStyle(.secondary)
                        } else if isBuiltIn(capability) {
                            Text(L("Built in on this device")).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 8)
                        Button(L("Revert")) { Task { await model.restoreCapability(capability) } }
                            .font(.caption).buttonStyle(.borderless)
                            .disabled(!model.canRestore(capability))
                    }
                    }
                }
                if category == .device {
                    AdditionalOptionsRow()
                    WAPIPresetRow()
                }
                if capabilities.contains(where: isBuiltIn) {
                    Toggle(L("Show Built-in Features"), isOn: $showsBuiltIn)
                }
            } header: {
                Text(L("Presets"))
            } footer: {
                if capabilities.contains(where: isHidden) {
                    Text(L("Presets for features this device already has are hidden."))
                }
            }
            if category == .ipad || category == .advanced {
                Section { Text(L("Experimental settings. Back up before applying.")).font(.footnote).foregroundStyle(.secondary) }
            }
            if model.changeCount > 0 {
                Section { NavigationLink(L("Review Changes")) { ChangeReviewView(isSheet: false) } }
            }
        }
        .navigationTitle(L(category.rawValue)).disabled(model.isBusy)
        .alert(L("Enable Internal Build?"), isPresented: $asksInternalBuild) {
            Button(L("Cancel"), role: .cancel) {}
            Button(L("Enable"), role: .destructive) {
                guard !model.isBusy, model.hasDocument else { return }
                model.choices["storage"] = .enable
            }
        } message: {
            Text(L("This stages the system-wide InternalBuild flag. It can affect system services beyond the storage screen. You can review the change before applying it."))
        }
    }
}

struct AdditionalOptionsRow: View {
    @EnvironmentObject private var model: GestaltManager

    private var support: Result<CachedOptionFlags, Error> {
        Result {
            guard let document = model.preview else { throw GestaltFailure("Load a document first.") }
            return try DeviceCacheOptions.flags(in: document)
        }
    }

    var body: some View {
        switch support {
        case .success:
            VStack(alignment: .leading, spacing: 8) {
                Picker(L("Remove CH/A Restriction"), selection: Binding(
                    get: { model.cacheOptionChoice },
                    set: { model.stageCacheOption($0) }
                )) {
                    ForEach(CacheOptionChoice.allCases) { choice in
                        Text(choice.title).tag(choice)
                    }
                }
                .pickerStyle(.menu)
                .accessibilityIdentifier("cache-option-choice")
                Text(L("May enable Siri AI / Apple Intelligence and remove eSIM addition limits; restart required."))
                    .font(.caption).foregroundStyle(.secondary)
                HStack(alignment: .firstTextBaseline) {
                    Spacer(minLength: 8)
                    Button(L("Revert")) { Task { await model.restoreCacheOption() } }
                        .font(.caption).buttonStyle(.borderless)
                        .disabled(!model.canRestoreCacheOption)
                        .accessibilityIdentifier("cache-option-revert")
                }
            }
        case .failure(let error):
            VStack(alignment: .leading, spacing: 4) {
                LabeledContent(L("Remove CH/A Restriction")) { Text(L("Unsupported")).foregroundStyle(.secondary) }
                Text(error.localizedDescription).font(.caption).foregroundStyle(.secondary)
            }
        }
    }
}

struct WAPIPresetRow: View {
    @EnvironmentObject private var model: GestaltManager
    private var supported: Bool {
        guard let document = model.preview else { return false }
        return (try? DeviceCacheOptions.wapi(in: document)) != nil
    }
    var body: some View {
        if supported {
            VStack(alignment: .leading, spacing: 8) {
                Picker("WAPI", selection: Binding(get: { model.wapiChoice }, set: { model.stageWAPI($0) })) {
                    ForEach(WAPIChoice.allCases) { choice in Text(choice.title).tag(choice) }
                }
                .pickerStyle(.menu)
                .accessibilityIdentifier("wapi-choice")
                Text(L("Disabling may show a Wi-Fi entry instead of WLAN. Restart to apply."))
                    .font(.caption).foregroundStyle(.secondary)
            }
        } else {
            LabeledContent("WAPI") { Text(L("Unsupported")).foregroundStyle(.secondary) }
        }
    }
}

struct FieldsView: View {
    @EnvironmentObject private var model: GestaltManager
    @State private var search = ""
    @State private var draft: FieldDraft?
    @State private var deletesKey: String?
    private var keys: [String] {
        // Preview applies staged presets. Reuse one snapshot while filtering so each value
        // lookup does not rebuild the complete document on the main actor.
        let extra = model.preview?.extra ?? [:]
        return extra.keys.sorted().filter { key in
            search.isEmpty || key.localizedCaseInsensitiveContains(search) || valueText(key, in: extra).localizedCaseInsensitiveContains(search)
        }
    }
    private func valueText(_ key: String, in extra: [String: Any]? = nil) -> String {
        guard let value = (extra ?? model.preview?.extra)?[key] else { return "" }
        let type = PlistValueKind.detect(value)
        if type == .data { return String(format: L("%lld bytes"), Int64((value as? Data)?.count ?? 0)) }
        return type.text(for: value)
    }
    var body: some View {
        List {
            if !model.hasDocument {
                ContentUnavailableView(L("No Document Open"), systemImage: "doc.text.magnifyingglass", description: Text(L("Read MobileGestalt in Tools, or open a backup as a local document.")))
            } else {
                Section {
                    ForEach(keys, id: \.self) { key in
                        Button {
                            guard let value = model.preview?.extra[key] else { return }
                            let kind = PlistValueKind.detect(value)
                            draft = FieldDraft(originalKey: key, key: key, kind: kind, text: kind.text(for: value), originalValue: value)
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack(alignment: .firstTextBaseline) {
                                    Text(key).font(.system(.subheadline, design: .monospaced)).foregroundStyle(.primary).lineLimit(2)
                                    Spacer(minLength: 4)
                                    if let value = model.preview?.extra[key] {
                                        Text(L(PlistValueKind.detect(value).rawValue)).font(.caption2).foregroundStyle(Color.gestaltAccent)
                                    }
                                }
                                Text(valueText(key)).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                            }.padding(.vertical, 5)
                        }
                        .swipeActions(allowsFullSwipe: false) { Button(L("Delete")) { deletesKey = key }.tint(.red) }
                    }
                } header: { Text("CacheExtra") }
                if keys.isEmpty { ContentUnavailableView.search(text: search) }
            }
        }
        .navigationTitle(L("MG Control"))
        .searchable(text: $search, prompt: L("Search keys and values"))
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { draft = FieldDraft() } label: { Image(systemName: "plus").accessibilityLabel(L("Add Field")) }
                    .disabled(!model.hasDocument || model.isBusy)
            }
        }
        .sheet(item: $draft) { FieldEditorView(draft: $0).environmentObject(model) }.disabled(model.isBusy)
        .alert(L("Delete this field?"), isPresented: Binding(get: { deletesKey != nil }, set: { if !$0 { deletesKey = nil } })) {
            Button(L("Cancel"), role: .cancel) { deletesKey = nil }
            Button(L("Delete"), role: .destructive) { if let key = deletesKey { model.removeField(key) }; deletesKey = nil }
        } message: { Text(L("The deletion is staged. The device file changes only after you apply.")) }
    }
}

struct FieldEditorView: View {
    @State var draft: FieldDraft
    @State private var error: String?
    @EnvironmentObject private var model: GestaltManager
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            Form {
                Section(L("Key")) {
                    TextField(L("Field Key"), text: $draft.key).font(.system(.subheadline, design: .monospaced))
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                }
                Section(L("Value")) {
                    Picker(L("Type"), selection: $draft.kind) { ForEach(PlistValueKind.allCases) { Text(L($0.rawValue)).tag($0) } }
                    TextEditor(text: $draft.text).font(.system(.subheadline, design: .monospaced))
                        .frame(minHeight: 150).textInputAutocapitalization(.never).autocorrectionDisabled()
                }
                if draft.kind == .array || draft.kind == .dictionary {
                    Section { Text(L("Use an XML plist fragment, including the array or dict tags. Nested data and numeric types are preserved.")).font(.footnote).foregroundStyle(.secondary) }
                } else if draft.kind == .data {
                    Section { Text(L("Data values use Base64 encoding.")).font(.footnote).foregroundStyle(.secondary) }
                }
                if let error { Section { Text(error).foregroundStyle(.red).font(.footnote) } }
            }
            .navigationTitle(L(draft.originalKey == nil ? "Add Field" : "Edit Field"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(L("Cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L("Stage")) {
                        do { try model.stage(draft); dismiss() } catch { self.error = error.localizedDescription }
                    }.fontWeight(.semibold)
                }
            }
        }
    }
}

struct ChangeReviewView: View {
    var isSheet = true
    @EnvironmentObject private var model: GestaltManager
    @Environment(\.dismiss) private var dismiss
    @State private var asksApply = false
    var body: some View {
        Group {
            if isSheet { NavigationStack { contents } } else { contents }
        }
    }
    private var contents: some View {
        List {
            Section {
                Label(L(model.sourceIsDevice ? "Write to this device" : "Save local document"), systemImage: model.sourceIsDevice ? "iphone" : "doc.text")
                Text(L(model.sourceIsDevice ? "A backup is created before writing. The result is read back and compared." : "This edits the opened file in GestaltX. Export it to save a copy; the system file is not changed."))
                    .font(.footnote).foregroundStyle(.secondary)
            }
            if let message = model.message { Section { Text(message).font(.footnote).foregroundStyle(.red) } }
            ForEach(model.changeKeys, id: \.self) { key in
                Section {
                    Text(key).font(.system(.caption, design: .monospaced)).textSelection(.enabled)
                    valueRow("Before", value: model.snapshot?.document.extra[key])
                    valueRow("After", value: model.preview?.extra[key])
                    if let capability = Capability.all.first(where: { $0.keys.contains(key) }) {
                        Text(L(capability.effectHint)).font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
            ForEach(model.cacheDataChanges) { change in
                Section {
                    Text(verbatim: "CacheData · \(change.name)")
                        .font(.system(.caption, design: .monospaced)).textSelection(.enabled)
                    valueRow("Before", value: NSNumber(value: change.before))
                    valueRow("After", value: NSNumber(value: change.after))
                }
            }
            Section {
                Button(L(model.sourceIsDevice ? "Apply to Device" : "Save Local Changes")) { asksApply = true }
                    .fontWeight(.semibold).disabled(model.changeCount == 0 || model.isBusy)
                Button(L("Discard Changes"), role: .destructive) { model.clearStaged(); dismiss() }.disabled(model.isBusy)
            }
        }
        .navigationTitle(L("Review Changes")).navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if isSheet { ToolbarItem(placement: .cancellationAction) { Button(L("Done")) { dismiss() }.disabled(model.isBusy) } }
            ToolbarItem(placement: .topBarTrailing) { if model.isBusy { ProgressView() } }
        }
        .alert(L("Apply these changes?"), isPresented: $asksApply) {
            Button(L("Cancel"), role: .cancel) {}
            Button(L("Apply")) { Task { await model.apply(); if model.changeCount == 0 { dismiss() } } }
        } message: { Text(L(model.sourceIsDevice ? "Incorrect system values can affect device behavior. A verified backup will be kept. No respring is triggered automatically." : "The current local document will be backed up before saving your edits.")) }
    }
    private func valueRow(_ title: String, value: Any?) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(L(title)).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            Text(value.map { PlistValueKind.detect($0).text(for: $0) } ?? L("Not present"))
                .font(.system(.caption, design: .monospaced)).lineLimit(6).textSelection(.enabled)
        }
    }
}

struct BackupsView: View {
    let share: (TemporaryExport) -> Void
    let importFile: (URL) -> Void
    @EnvironmentObject private var model: GestaltManager
    @State private var restores: BackupRecord?
    @State private var deletes: BackupRecord?
    @State private var renames: BackupRecord?
    @State private var newName = ""
    @State private var showsImporter = false
    @State private var asksRebuild = false
    @State private var hardwareRestore: BackupRecord?
    var body: some View {
        List {
            Section {
                Button { Task { await model.backup() } } label: { Label(L("Create Backup"), systemImage: "plus.circle.fill") }
                    .disabled(!model.canCreateBackup)
                Button { showsImporter = true } label: { Label(L("Import from Files"), systemImage: "square.and.arrow.down") }
                    .disabled(model.isBusy)
                Button { Task { if let export = await model.exportAllBackups() { share(export) } } } label: {
                    Label(L("Export All Backups"), systemImage: "archivebox")
                }
                .disabled(model.isBusy || model.backups.isEmpty)
            } footer: {
                Text(L("Create Backup saves this device's current MobileGestalt file. Only restore imported files whose source you know."))
                + Text(verbatim: " ")
                + Text(L("Export All Backups saves every backup, the original-value record and GestaltX settings in one file. Import it from Files after reinstalling to bring them back."))
            }
            Section {
                Button(role: .destructive) { asksRebuild = true } label: {
                    Label(L("Rebuild Factory Cache"), systemImage: "arrow.triangle.2.circlepath.circle.fill")
                }
                .disabled(!model.canRebuildCache)
            } footer: {
                Text(L("Rebuild Factory Cache deletes the device MobileGestalt file so iOS regenerates the original factory cache from the mainboard on the next boot. A backup is saved first. Use this to fully undo every change, even when no backup matches. Restart the device immediately afterward."))
            }
            if model.backups.isEmpty {
                ContentUnavailableView(L("No Backups"), systemImage: "externaldrive.badge.timemachine", description: Text(L("A backup is created before each write.")))
            } else {
                Section {
                    ForEach(model.backups) { record in
                        row(record)
                            .swipeActions(allowsFullSwipe: false) {
                                Button(L("Delete")) { deletes = record }.tint(.red)
                                Button(L("Rename")) { beginRename(record) }.tint(.orange)
                            }
                            .contextMenu {
                                Button { beginRename(record) } label: { Label(L("Rename"), systemImage: "pencil") }
                            }
                    }
                } footer: {
                    Text(L("Restore writes a backup to this device. Open loads it as a local document for viewing and editing, and never changes the device."))
                }
            }
        }
        .navigationTitle(L("Backups")).disabled(model.isBusy)
        .task { await model.reloadBackups() }
        .refreshable { await model.reloadBackups() }
        .fileImporter(isPresented: $showsImporter, allowedContentTypes: [.propertyList, .xml]) { result in
            switch result {
            case .success(let url): importFile(url)
            case .failure(let error): model.message = error.localizedDescription
            }
        }
        .alert(L("Restore this backup to this device?"), isPresented: Binding(get: { restores != nil }, set: { if !$0 { restores = nil } })) {
            Button(L("Cancel"), role: .cancel) { restores = nil }
            Button(L("Restore"), role: .destructive) { if let record = restores { Task { await model.restore(record) } }; restores = nil }
        } message: { Text(L("The current device file is backed up first. The restored file is read back and verified. Restart the device afterward.")) }
        .alert(L("Rebuild the factory cache?"), isPresented: $asksRebuild) {
            Button(L("Cancel"), role: .cancel) { asksRebuild = false }
            Button(L("Rebuild"), role: .destructive) { asksRebuild = false; Task { await model.rebuildCacheFromSystem() } }
        } message: { Text(L("The current device file is backed up first, then deleted. iOS rebuilds the original factory cache from the mainboard on the next boot. Restart the device immediately afterward.")) }
        .alert(L("Rename Backup"), isPresented: Binding(get: { renames != nil }, set: { if !$0 { renames = nil } })) {
            TextField(L("Backup Name"), text: $newName)
            Button(L("Cancel"), role: .cancel) { renames = nil }
            Button(L("Save")) {
                if let record = renames { Task { await model.renameBackup(record, to: newName) } }
                renames = nil
            }
        } message: { Text(L("Leave the name empty to show the backup's type instead.")) }
        .alert(L("Delete this backup?"), isPresented: Binding(get: { deletes != nil }, set: { if !$0 { deletes = nil } })) {
            Button(L("Cancel"), role: .cancel) { deletes = nil }
            Button(L("Delete"), role: .destructive) { if let record = deletes { Task { await model.deleteBackup(record) } }; deletes = nil }
        } message: { Text(L("This removes the local backup permanently. It does not change the device file.")) }
        .alert(L("Restore Hardware Identity"), isPresented: Binding(get: { hardwareRestore != nil }, set: { if !$0 { hardwareRestore = nil } })) {
            Button(L("Cancel"), role: .cancel) { hardwareRestore = nil }
            Button(L("Restore"), role: .destructive) {
                if let record = hardwareRestore { Task { await model.restoreHardwareIdentity(from: record) } }
                hardwareRestore = nil
            }
        } message: {
            Text(L("Restore only the original product, board, CPU and model number from this backup. AI and region settings are kept. Restart and test Face ID and dictation afterward."))
        }
    }

    private func beginRename(_ record: BackupRecord) {
        newName = record.name ?? ""
        renames = record
    }

    private func row(_ record: BackupRecord) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: record.reason == "Imported" ? "square.and.arrow.down" : record.source == .device ? "iphone" : "doc.text")
                    .foregroundStyle(Color.gestaltAccent)
                Text(record.name ?? L(record.reason)).fontWeight(.medium).lineLimit(2)
                Spacer()
            }
            if record.name != nil {
                Text(L(record.reason)).font(.caption).foregroundStyle(.secondary)
            }
            Text(record.date, format: .dateTime.year().month().day().hour().minute().second()).font(.subheadline)
            Text(L(record.source == .device ? "Device Backup" : "Local File Backup") + " · " + ByteCountFormatter.string(fromByteCount: Int64(record.byteCount), countStyle: .file))
                .font(.caption).foregroundStyle(.secondary)
            if record.source != .device {
                Text(L("Local file backups can be opened or exported, but not restored to this device."))
                    .font(.caption).foregroundStyle(.secondary)
            }
            HStack {
                Button(L("Restore")) { restores = record }
                    .disabled(!model.canRestore(record))
                Spacer()
                Button(L("Open")) { Task { await model.openBackup(record) } }
                    .disabled(model.isBusy || model.changeCount > 0)
                Spacer()
                Button(L("Export")) { Task { if let export = await model.exportBackup(record) { share(export) } } }
            }.font(.subheadline).buttonStyle(.borderless).padding(.top, 6)
            if record.source == .device && record.sha256 != nil {
                Button(L("Restore Hardware Identity")) { hardwareRestore = record }
                    .font(.subheadline).buttonStyle(.borderless)
                    .disabled(model.isBusy || model.changeCount > 0 || !model.sourceIsDevice)
            }
        }.padding(.vertical, 6)
    }
}

struct SessionLogView: View {
    @EnvironmentObject private var model: GestaltManager
    @State private var export: TemporaryExport?

    private func shareLog() {
        let text = model.logs.joined(separator: "\n") + "\n"
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        let name = "GestaltX-session-\(Int(Date.now.timeIntervalSince1970)).log"
        export = try? TemporaryExport(data: Data(text.utf8), name: name)
    }

    var body: some View {
        ScrollView {
            Text(model.logs.isEmpty ? L("No activity yet.") : model.logs.joined(separator: "\n"))
                .font(.system(.caption, design: .monospaced)).textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading).padding()
                .environment(\.layoutDirection, .leftToRight)
        }
        .navigationTitle(L("Session Log"))
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { shareLog() } label: { Image(systemName: "square.and.arrow.up") }
                    .disabled(model.logs.isEmpty)
                    .accessibilityLabel(L("Share Log"))
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(L("Clear")) { model.clearLog() }
            }
        }
        .sheet(item: $export) { ShareSheet(export: $0) }
    }
}

struct BrandMark: View {
    var size: CGFloat = 44
    var body: some View {
        Image("AppMark").resizable().frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.22, style: .continuous)).accessibilityHidden(true)
    }
}
extension Color { static let gestaltAccent = Color.blue }
struct ShareSheet: UIViewControllerRepresentable {
    let export: TemporaryExport
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: [export.url], applicationActivities: nil)
        controller.completionWithItemsHandler = { _, _, _, _ in export.cleanUp() }
        return controller
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
