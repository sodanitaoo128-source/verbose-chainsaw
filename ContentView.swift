import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @StateObject private var engine = UnityConverterEngine()
    @State private var selectedTab = 0
    @State private var showImporter = false
    @State private var isDarkMode = true
    @State private var mapIosPath = true
    @State private var shareURL: URL?

    let bgDark = Color(red: 0.043, green: 0.039, blue: 0.063)
    let cardDark = Color(red: 0.082, green: 0.075, blue: 0.118)
    let accentPurple = Color(red: 0.486, green: 0.365, blue: 0.980)

    var body: some View {
        ZStack {
            (isDarkMode ? bgDark : Color(UIColor.systemGroupedBackground))
                .ignoresSafeArea()

            VStack(spacing: 20) {
                // Header
                HStack {
                    HStack(spacing: 12) {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(accentPurple.opacity(0.2))
                            .frame(width: 38, height: 38)
                            .overlay(
                                Image(systemName: "triangle.fill")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(accentPurple)
                            )
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Aeon")
                                .font(.headline)
                                .fontWeight(.bold)
                            Text("● aeonoffline")
                                .font(.caption2)
                                .foregroundColor(.green)
                        }
                    }
                    Spacer()
                    HStack(spacing: 10) {
                        Button(action: { isDarkMode.toggle() }) {
                            Circle()
                                .fill(isDarkMode ? cardDark : Color.white)
                                .frame(width: 36, height: 36)
                                .overlay(Image(systemName: isDarkMode ? "sun.max" : "moon.fill").font(.system(size: 14)))
                        }
                        Button(action: { selectedTab = 2 }) {
                            Circle()
                                .fill(isDarkMode ? cardDark : Color.white)
                                .frame(width: 36, height: 36)
                                .overlay(Image(systemName: "clock").font(.system(size: 14)))
                        }
                        Button(action: { selectedTab = 3 }) {
                            Circle()
                                .fill(isDarkMode ? cardDark : Color.white)
                                .frame(width: 36, height: 36)
                                .overlay(Image(systemName: "slider.horizontal.3").font(.system(size: 14)))
                        }
                    }
                    .foregroundColor(isDarkMode ? .white : .black)
                }

                // Hero Card
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("UNITY BUNDLE CONVERTER")
                            .font(.caption2)
                            .fontWeight(.semibold)
                            .foregroundColor(.gray)
                        Spacer()
                        Text("ANDROID → iOS")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(accentPurple.opacity(0.2))
                            .foregroundColor(accentPurple)
                            .clipShape(Capsule())
                    }
                    Text(engine.statusTitle)
                        .font(.title2)
                        .fontWeight(.bold)
                    Text(engine.statusDesc)
                        .font(.footnote)
                        .foregroundColor(.gray)
                        .lineLimit(2)
                }
                .padding(20)
                .background(isDarkMode ? cardDark : Color.white)
                .cornerRadius(20)

                // 4 Action Buttons
                HStack(spacing: 0) {
                    ActionButton(icon: "doc.badge.plus", title: "Import ZIP", isActive: selectedTab == 0, accent: accentPurple, card: cardDark, isDark: isDarkMode) {
                        selectedTab = 0
                        showImporter = true
                    }
                    Spacer()
                    ActionButton(icon: "folder", title: "Folder", isActive: selectedTab == 1, accent: accentPurple, card: cardDark, isDark: isDarkMode) {
                        selectedTab = 1
                    }
                    Spacer()
                    ActionButton(icon: "clock", title: "History", isActive: selectedTab == 2, accent: accentPurple, card: cardDark, isDark: isDarkMode) {
                        selectedTab = 2
                    }
                    Spacer()
                    ActionButton(icon: "gearshape", title: "Settings", isActive: selectedTab == 3, accent: accentPurple, card: cardDark, isDark: isDarkMode) {
                        selectedTab = 3
                    }
                }
                .padding(.horizontal, 8)

                // Content Section
                ScrollView(showsIndicators: false) {
                    if selectedTab == 0 {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("WORKFLOW")
                                .font(.caption2)
                                .fontWeight(.semibold)
                                .foregroundColor(.gray)

                            VStack(spacing: 18) {
                                WorkflowRow(icon: "tray.and.arrow.down", title: "Select Android Skin ZIP", desc: "Pick from Files or iCloud Drive. Your original archive stays untouched.", accent: accentPurple)
                                WorkflowRow(icon: "arrow.triangle.2.circlepath", title: "Automatic iOS Rebuild", desc: "Remaps core iOS shader CABs, promotes textures losslessly, and maps /android/ → /ios/.", accent: accentPurple)
                                WorkflowRow(icon: "shippingbox", title: "Export iOS ZIP", desc: "Packages com.mobile.legends into <SkinName>_iOS.zip ready for iOS.", accent: accentPurple)
                            }
                            .padding(18)
                            .background(isDarkMode ? cardDark : Color.white)
                            .cornerRadius(18)
                        }
                    } else if selectedTab == 1 || selectedTab == 2 {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(selectedTab == 1 ? "SAVED iOS ARCHIVES" : "CONVERSION HISTORY")
                                .font(.caption2)
                                .fontWeight(.semibold)
                                .foregroundColor(.gray)

                            if engine.history.isEmpty {
                                Text("No converted archives yet.")
                                    .font(.footnote)
                                    .foregroundColor(.gray)
                                    .frame(maxWidth: .infinity, alignment: .center)
                                    .padding(30)
                                    .background(isDarkMode ? cardDark : Color.white)
                                    .cornerRadius(18)
                            } else {
                                VStack(spacing: 12) {
                                    ForEach(engine.history) { item in
                                        HStack {
                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(item.fileName)
                                                    .font(.subheadline)
                                                    .fontWeight(.semibold)
                                                    .lineLimit(1)
                                                Text(item.date.formatted(date: .abbreviated, time: .shortened))
                                                    .font(.caption2)
                                                    .foregroundColor(.gray)
                                            }
                                            Spacer()
                                            ShareLink(item: item.outputURL) {
                                                Text("Export")
                                                    .font(.caption)
                                                    .fontWeight(.bold)
                                                    .padding(.horizontal, 12)
                                                    .padding(.vertical, 6)
                                                    .background(accentPurple.opacity(0.2))
                                                    .foregroundColor(accentPurple)
                                                    .cornerRadius(8)
                                            }
                                        }
                                        if item.id != engine.history.last?.id {
                                            Divider()
                                        }
                                    }
                                }
                                .padding(16)
                                .background(isDarkMode ? cardDark : Color.white)
                                .cornerRadius(18)
                            }
                        }
                    } else {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("SETTINGS")
                                .font(.caption2)
                                .fontWeight(.semibold)
                                .foregroundColor(.gray)

                            VStack(spacing: 16) {
                                Toggle("Auto-Map /android/ → /ios/", isOn: $mapIosPath)
                                    .font(.subheadline)
                                Button(action: { engine.clearAll() }) {
                                    Text("Clear Saved Archives")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.red)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .background(Color.red.opacity(0.15))
                                        .cornerRadius(10)
                                }
                            }
                            .padding(16)
                            .background(isDarkMode ? cardDark : Color.white)
                            .cornerRadius(18)
                        }
                    }
                }

                Spacer()

                // Main Bottom Button
                Button(action: { showImporter = true }) {
                    HStack(spacing: 14) {
                        Image(systemName: "square.and.arrow.down")
                            .font(.title3)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(engine.isProcessing ? "Converting..." : "Import ZIP or Bundle")
                                .font(.headline)
                            Text("Outputs <Skin>_iOS.zip offline")
                                .font(.caption)
                                .opacity(0.85)
                        }
                        Spacer()
                    }
                    .foregroundColor(.white)
                    .padding(16)
                    .background(
                        LinearGradient(colors: [accentPurple, accentPurple.opacity(0.8)], startPoint: .leading, endPoint: .trailing)
                    )
                    .cornerRadius(16)
                }
                .disabled(engine.isProcessing)
            }
            .padding(16)
        }
        .preferredColorScheme(isDarkMode ? .dark : .light)
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [.zip, .data], allowsMultipleSelection: false) { result in
            if case .success(let urls) = result, let url = urls.first {
                engine.processArchive(sourceURL: url, mapIosPath: mapIosPath)
            }
        }
    }
}

struct ActionButton: View {
    let icon: String
    let title: String
    let isActive: Bool
    let accent: Color
    let card: Color
    let isDark: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Circle()
                    .fill(isActive ? accent : (isDark ? card : Color.white))
                    .frame(width: 52, height: 52)
                    .overlay(
                        Image(systemName: icon)
                            .font(.system(size: 18))
                            .foregroundColor(isActive ? .white : (isDark ? .white : .black))
                    )
                Text(title)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
    }
}

struct WorkflowRow: View {
    let icon: String
    let title: String
    let desc: String
    let accent: Color

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            RoundedRectangle(cornerRadius: 10)
                .fill(accent.opacity(0.18))
                .frame(width: 34, height: 34)
                .overlay(
                    Image(systemName: icon)
                        .font(.system(size: 14))
                        .foregroundColor(accent)
                )
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Text(desc)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            Spacer()
        }
    }
}
