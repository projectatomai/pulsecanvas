import SwiftUI

/// Onboarding, backup, iCloud and legal information, opened from the info button.
struct VisionInfoView: View {
    @ObservedObject var session: VisionSession
    let close: () -> Void
    let replayOnboarding: () -> Void
    @State private var page = Page.onboarding
    private enum Page { case onboarding, backup, cloud, legal }

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            HStack {
                Label("PulseCanvas Studio", systemImage: "waveform").font(.title2.bold())
                Spacer()
                Button("Done", action: close).accessibilityIdentifier("closeVisionInfoButton")
            }
            Picker("Information", selection: $page) {
                Text("Onboarding").tag(Page.onboarding)
                Text("Backup & Restore").tag(Page.backup)
                Text("iCloud").tag(Page.cloud)
                Text("Legal & Credits").tag(Page.legal)
            }.pickerStyle(.segmented)
            ScrollView {
                if page == .onboarding { onboarding }
                else if page == .backup {
                    UserBackupView(currentProject: {
                        let editor = session.editor
                        return try editor.project.portableData(duration: editor.transport.duration, scene: editor.selectedScene)
                    }, prepare: { session.suspend() }, openProject: { data in
                        do {
                            let project = try VisionProject.openPortable(data)
                            Task { await session.editor.replaceProject(project) }
                        } catch { session.editor.message = error.localizedDescription }
                    })
                        .disabled(session.editor.loading)
                }
                else if page == .cloud {
                    CloudSyncView(prepare: { session.suspend() }, openProject: { data in
                        do {
                            let project = try VisionProject.openPortable(data)
                            Task { await session.editor.replaceProject(project) }
                        } catch { session.editor.message = error.localizedDescription }
                    }).disabled(session.editor.loading)
                }
                else { legal }
            }.scrollBounceBehavior(.basedOnSize)
        }.padding(32).frame(width: 760, height: 730)
    }

    private var onboarding: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button("Welcome to PulseCanvas Studio", systemImage: "sparkles") {
                replayOnboarding()
            }.accessibilityIdentifier("settingsWelcomePulseCanvas")
            Text("See the onboarding again, from the beginning.").font(.callout).foregroundStyle(.secondary)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }

    private var legal: some View {
        VStack(alignment: .leading, spacing: 20) {
            Link("Source code on GitHub", destination: URL(string: "https://github.com/projectatomai/pulsecanvas")!)
            Text(Bundle.main.url(forResource: "PulseCanvas-LICENSE", withExtension: "txt", subdirectory: "Legal")
                .flatMap { try? String(contentsOf: $0, encoding: .utf8) } ?? "License unavailable")
                .font(.body).textSelection(.enabled)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
}
