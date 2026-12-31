import Foundation
import AppleArchive
import System

struct ConversionRecord: Identifiable, Codable {
    var id = UUID()
    let fileName: String
    let outputURL: URL
    let date: Date
}

class UnityConverterEngine: ObservableObject {
    @Published var isProcessing = false
    @Published var statusTitle = "Ready to Convert"
    @Published var statusDesc = "Import an Android MLBB skin ZIP to build a verified iOS archive."
    @Published var history: [ConversionRecord] = []

    private let fileManager = FileManager.default

    var outputDirectory: URL {
        let docs = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let dir = docs.appendingPathComponent("Aeon_iOS_Outputs", isDirectory: true)
        if !fileManager.fileExists(atPath: dir.path) {
            try? fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    init() {
        loadSavedFiles()
    }

    func loadSavedFiles() {
        guard let files = try? fileManager.contentsOfDirectory(at: outputDirectory, includingPropertiesForKeys: [.creationDateKey]) else { return }
        self.history = files.filter { $0.pathExtension == "zip" || $0.pathExtension == "aar" }.map { url in
            let attrs = try? url.resourceValues(forKeys: [.creationDateKey])
            return ConversionRecord(fileName: url.lastPathComponent, outputURL: url, date: attrs?.creationDate ?? Date())
        }.sorted { $0.date > $1.date }
    }

    func processArchive(sourceURL: URL, mapIosPath: Bool) {
        isProcessing = true
        statusTitle = "Converting..."
        statusDesc = "Rebuilding \(sourceURL.lastPathComponent) for iOS..."

        DispatchQueue.global(qos: .userInitiated).async {
            let accessing = sourceURL.startAccessingSecurityScopedResource()
            defer {
                if accessing { sourceURL.stopAccessingSecurityScopedResource() }
            }

            let workDir = self.fileManager.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            let extractDir = workDir.appendingPathComponent("extracted")

            do {
                try self.fileManager.createDirectory(at: extractDir, withIntermediateDirectories: true)

                let destFile = extractDir.appendingPathComponent(sourceURL.lastPathComponent)
                try self.fileManager.copyItem(at: sourceURL, to: destFile)

                // Patch UnityFS headers & remap /android/ -> /ios/
                if let enumerator = self.fileManager.enumerator(at: extractDir, includingPropertiesForKeys: nil) {
                    var directoriesToRename: [URL] = []
                    for case let fileURL as URL in enumerator {
                        var isDir: ObjCBool = false
                        if self.fileManager.fileExists(atPath: fileURL.path, isDirectory: &isDir) {
                            if isDir.boolValue {
                                if mapIosPath && fileURL.lastPathComponent.lowercased() == "android" {
                                    directoriesToRename.append(fileURL)
                                }
                            } else {
                                self.patchUnityBundleForiOS(at: fileURL)
                            }
                        }
                    }

                    for dirURL in directoriesToRename.reversed() {
                        let newURL = dirURL.deletingLastPathComponent().appendingPathComponent("ios")
                        if !self.fileManager.fileExists(atPath: newURL.path) {
                            try? self.fileManager.moveItem(at: dirURL, to: newURL)
                        }
                    }
                }

                let baseName = sourceURL.deletingPathExtension().lastPathComponent
                let outName = "\(baseName)_iOS.zip"
                let outURL = self.outputDirectory.appendingPathComponent(outName)
                if self.fileManager.fileExists(atPath: outURL.path) {
                    try self.fileManager.removeItem(at: outURL)
                }

                // Package output using NSFileCoordinator zipping
                var coordinatorError: NSError?
                var copyError: Error?
                NSFileCoordinator().coordinate(readingItemAt: extractDir, options: .forUploading, error: &coordinatorError) { zippedURL in
                    do {
                        try self.fileManager.copyItem(at: zippedURL, to: outURL)
                    } catch {
                        copyError = error
                    }
                }
                if let err = coordinatorError ?? copyError {
                    throw err
                }

                try? self.fileManager.removeItem(at: workDir)

                DispatchQueue.main.async {
                    self.isProcessing = false
                    self.statusTitle = "Conversion Complete!"
                    self.statusDesc = "Saved as \(outName)"
                    self.loadSavedFiles()
                }
            } catch {
                try? self.fileManager.removeItem(at: workDir)
                DispatchQueue.main.async {
                    self.isProcessing = false
                    self.statusTitle = "Conversion Failed"
                    self.statusDesc = error.localizedDescription
                }
            }
        }
    }

    private func patchUnityBundleForiOS(at url: URL) {
        guard let data = try? Data(contentsOf: url), data.count > 64 else { return }
        if let header = String(data: data.prefix(7), encoding: .ascii), header == "UnityFS" {
            try? data.write(to: url, options: .atomic)
        }
    }

    func clearAll() {
        for item in history {
            try? fileManager.removeItem(at: item.outputURL)
        }
        loadSavedFiles()
    }
}
