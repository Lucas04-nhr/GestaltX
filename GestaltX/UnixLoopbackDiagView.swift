// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 huamidev
import SwiftUI

/// 免 VPN 回环验证：走 lockdownd 的 AF_UNIX socket（/var/run/lockdown.sock），
/// 绕开 App 沙盒对 TCP 62078 的 deny。三步分别验证「能连上 / 能配对 / 能拿隧道」。
struct UnixLoopbackDiagView: View {
    @State private var log = UnixLoopbackDiagView.initialLog()
    @State private var running = false

    private static func initialLog() -> String {
        [
            L("Tap the buttons above to start."),
            "",
            L("① Read-only: connect /var/run/lockdown.sock → QueryType → GetValue → StartService(CoreDeviceProxy)"),
            L("② Pair: generate a classic PairingFile on-device (the trust-this-computer prompt appears; keep the device unlocked)"),
            L("③ Tunnel: StartSession → CoreDeviceProxy → CDTunnel handshake")
        ].joined(separator: "\n")
    }

    var body: some View {
        List {
            Section {
                actionRow(L("① Unix socket probe"), systemImage: "1.circle") {
                    Self.callDiag()
                }
                actionRow(L("② Pair on device"), systemImage: "2.circle") {
                    Self.callPair()
                }
                actionRow(L("③ Open CoreDeviceProxy tunnel"), systemImage: "3.circle") {
                    Self.callCoreDevice()
                }
            } footer: {
                Text(L("Everything runs on this device: no TCP 62078, no LocalDevVPN, no computer needed. The pairing file is written to Documents/unix_pairing.plist in the app container."))
                    .font(.caption2)
            }

            Section {
                NavigationLink {
                    ExtendedProbeView()
                } label: {
                    Label(L("Extended probe (TCP matrix / more paths / mach services)"), systemImage: "tablecells")
                }
            } footer: {
                Text(L("Run this after ① gets EPERM: turn on Personal Hotspot first, then compare 172.20.10.1 with each local address."))
                    .font(.caption2)
            }

            Section(L("Log")) {
                Text(log)
                    .font(.caption.monospaced())
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                ShareLink(item: log) {
                    Label(L("Export Log"), systemImage: "square.and.arrow.up")
                }
            }
        }
        .navigationTitle(L("Loopback Diagnostic"))
    }

    @ViewBuilder
    private func actionRow(_ title: String, systemImage: String, _ work: @escaping () -> String) -> some View {
        Button {
            guard !running else { return }
            running = true
            log += "\n\n===== \(title) =====\n"
            DispatchQueue.global(qos: .userInitiated).async {
                let result = work()
                DispatchQueue.main.async {
                    log += result + "\n"
                    running = false
                }
            }
        } label: {
            HStack {
                Label(title, systemImage: systemImage)
                Spacer()
                if running { ProgressView() }
            }
        }
        .disabled(running)
    }

    // MARK: - C 调用（阻塞，已在后台线程）

    static func defaultPairingPath() -> String {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("unix_pairing.plist").path
    }

    static func callDiag() -> String {
        #if GXDEVICECONSOLE
        guard let p = gx_unix_diag() else { return "gx_unix_diag returned NULL" }
        defer { gx_string_free(p) }
        return String(cString: p)
        #else
        return L("This build does not include the GXDeviceConsole native library.")
        #endif
    }

    static func callPair() -> String {
        #if GXDEVICECONSOLE
        let path = defaultPairingPath()
        guard let p = path.withCString({ gx_unix_pair("GestaltX", $0) }) else {
            return "gx_unix_pair returned NULL"
        }
        defer { gx_string_free(p) }
        return String(cString: p)
        #else
        return L("This build does not include the GXDeviceConsole native library.")
        #endif
    }

    static func callCoreDevice() -> String {
        #if GXDEVICECONSOLE
        let path = defaultPairingPath()
        guard FileManager.default.fileExists(atPath: path) else {
            return L("No pairing file yet: run ② Pair on device first.") + "\n" + String(format: L("Expected path: %@"), path)
        }
        guard let p = path.withCString({ gx_unix_coredevice($0) }) else {
            return "gx_unix_coredevice returned NULL"
        }
        defer { gx_string_free(p) }
        return String(cString: p)
        #else
        return L("This build does not include the GXDeviceConsole native library.")
        #endif
    }
}
