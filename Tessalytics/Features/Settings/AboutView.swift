import SwiftUI

struct AboutView: View {
    var body: some View {
        SettingsPage {
            Section {
                VStack(spacing: 10) {
                    Image(systemName: "point.3.connected.trianglepath.dotted")
                        .font(.system(.largeTitle, weight: .semibold))
                        .foregroundStyle(Tone.live.text)
                        .frame(width: 84, height: 84)
                        .background(Tone.live.wash, in: .circle)
                        .accessibilityHidden(true)
                    Text("Tessalytics").textRole(.reading).foregroundStyle(DS.textPrimary)
                    Text("An open-source client for TeslaMate")
                        .textRole(.body)
                        .foregroundStyle(DS.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
            }

            Section {
                link("iPhone and iPad app", "iphone", "https://github.com/johnyang007/tessalytics-ios")
                link("Backend", "server.rack", "https://github.com/echo-cool/tessalytics-backend")
                link("Web dashboard", "macbook.and.iphone", "https://github.com/echo-cool/tessalytics-web")
            } header: {
                Text("Open source")
            } footer: {
                SettingsNote("All three are open source. Issues and pull requests are welcome.")
            }

            // The licence, in the app rather than only in the repository.
            // Distributing a copy of AGPL software means telling the person
            // holding it what its terms are and where the source is — and on the
            // App Store this screen is the only place that can happen.
            Section {
                paragraph("Tessalytics is free software under the GNU Affero General Public License, version 3 or later. You may use, study, modify and share it; a modified version offered to others over a network must offer them its source.")
                link("Licence (AGPL-3.0-or-later)", "doc.text", "https://github.com/johnyang007/tessalytics-ios/blob/main/LICENSE")
                link("Source code", "chevron.left.forwardslash.chevron.right", "https://github.com/johnyang007/tessalytics-ios")
                link("Trademark policy", "checkmark.seal", "https://github.com/echo-cool/tessalytics-ios/blob/main/TRADEMARK.md")
            } header: {
                Text("Licence")
            } footer: {
                SettingsNote("The licence covers the code. The Tessalytics name and icon are covered by the trademark policy.")
            }

            Section("Community project") {
                paragraph("This project is an unofficial community tool and is not affiliated with, endorsed by, or supported by the official TeslaMate project or Tesla, Inc. \"TeslaMate\" and \"Tesla\" are the trademarks of their respective owners and are used here only to say what this app connects to.")
                link("TeslaMate", "car.2.fill", "https://github.com/teslamate-org/teslamate")
                link("TeslaMate trademark policy", "checkmark.seal", "https://github.com/teslamate-org/teslamate/blob/main/TRADEMARK.md")
            }

            Section("Safety") {
                paragraph("Tessalytics only reads. It has no way to lock, unlock, start or wake a car.")
            }
        }
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("about-screen")
    }

    private func link(_ title: String, _ symbol: String, _ address: String) -> some View {
        Link(destination: URL(string: address)!) { SettingsLabel(title: title, symbol: symbol) }
    }

    private func paragraph(_ text: LocalizedStringKey) -> some View {
        Text(text).textRole(.body).foregroundStyle(DS.textSecondary)
    }
}

struct PrivacyView: View {
    var body: some View {
        SettingsPage {
            section("Direct connection", "Tessalytics connects directly from this device to each server you add. No Tessalytics-operated service receives your vehicle data.")
            section("Credentials", "Server credentials are stored in iCloud Keychain, end-to-end encrypted, so they follow your Apple Account to your other devices. They are readable only while a device is unlocked, and are never stored in app preferences or the offline database.")
            section("Local data", "Historical drives, routes, charging sessions, battery estimates, and updates may be stored on this device for offline use and are partitioned by server and vehicle.")
            section("Maps", "Maps, place names and route pictures come from Apple Maps, which is sent the area being shown.")
            section("No tracking", "Tessalytics contains no advertising, analytics SDK, or third-party tracking.")
        }
        .navigationTitle("Privacy")
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("privacy-screen")
    }

    private func section(_ title: LocalizedStringKey, _ text: LocalizedStringKey) -> some View {
        Section(title) { Text(text).textRole(.body).foregroundStyle(DS.textSecondary) }
    }
}
