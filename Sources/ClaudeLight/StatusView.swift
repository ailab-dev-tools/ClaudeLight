import SwiftUI
import ServiceManagement

struct StatusView: View {
    @ObservedObject var service: PeakHoursService
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    // FIX 6: Track error message for SMAppService
    @State private var loginItemError: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            headerSection
            Divider().padding(.vertical, 8)
            infoSection
            Divider().padding(.vertical, 8)
            scheduleSection
            Divider().padding(.vertical, 8)
            footerSection
        }
        .padding(16)
        .frame(width: 280)
        .onAppear {
            // FIX 6: Sync toggle with actual SMAppService status on appear
            launchAtLogin = SMAppService.mainApp.status == .enabled
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(service.isPeak ? Color.red : Color.green)
                .frame(width: 12, height: 12)
            Text(service.isPeak ? "Peak Hours" : "Off-Peak")
                .font(.headline)
            Spacer()
        }
    }

    // MARK: - Info

    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: "clock")
                    .foregroundColor(.secondary)
                    .frame(width: 16)
                Text(service.currentStatusText)
                    .font(.subheadline)
            }
            HStack(spacing: 8) {
                Image(systemName: "globe")
                    .foregroundColor(.secondary)
                    .frame(width: 16)
                Text("\(service.currentPTTimeString) PT")
                    .font(.subheadline)
            }
        }
    }

    // MARK: - Schedule

    private var scheduleSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Peak Schedule")
                .font(.caption)
                .foregroundColor(.secondary)
            Text("Mon-Fri, 5:00 AM - 11:00 AM PT")
                .font(.subheadline)
        }
    }

    // MARK: - Footer

    private var footerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button {
                if let url = URL(string: "https://docs.anthropic.com/en/docs/about-claude/models#model-availability") {
                    NSWorkspace.shared.open(url)
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "questionmark.circle")
                    Text("About Peak Hours")
                }
                .font(.subheadline)
            }
            .buttonStyle(.plain)
            .foregroundColor(.accentColor)

            // FIX 6: Show real SMAppService status and error feedback
            Toggle("Launch at Login", isOn: $launchAtLogin)
                .font(.subheadline)
                .onChange(of: launchAtLogin) { newValue in
                    do {
                        if newValue {
                            try SMAppService.mainApp.register()
                        } else {
                            try SMAppService.mainApp.unregister()
                        }
                        loginItemError = nil
                    } catch {
                        launchAtLogin = SMAppService.mainApp.status == .enabled
                        loginItemError = error.localizedDescription
                    }
                }

            if let errorMsg = loginItemError {
                Text(errorMsg)
                    .font(.caption2)
                    .foregroundColor(.red)
                    .fixedSize(horizontal: false, vertical: true)
            }

            // FIX 8: Notification toggle
            Toggle("Notify when off-peak", isOn: Binding(
                get: { service.notifyOnOffPeak },
                set: { service.notifyOnOffPeak = $0 }
            ))
                .font(.subheadline)

            Divider().padding(.vertical, 4)

            Button {
                NSApplication.shared.terminate(nil)
            } label: {
                HStack {
                    Text("Quit ClaudeLight")
                    Spacer()
                    Text("\u{2318}Q")
                        .foregroundColor(.secondary)
                }
                .font(.subheadline)
            }
            .buttonStyle(.plain)
            .keyboardShortcut("q", modifiers: .command)
        }
    }
}
