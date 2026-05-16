import Foundation
import UniformTypeIdentifiers

enum MacMedicAppDragProvider {
    static var appURL: URL {
        Bundle.main.bundleURL.resolvingSymlinksInPath()
    }

    static func itemProvider() -> NSItemProvider {
        let url = appURL
        let provider = NSItemProvider()

        provider.registerObject(url as NSURL, visibility: .all)
        provider.registerObject(url.path as NSString, visibility: .all)

        if let fileURLData = url.absoluteString.data(using: .utf8) {
            provider.registerDataRepresentation(forTypeIdentifier: UTType.fileURL.identifier, visibility: .all) { completion in
                completion(fileURLData, nil)
                return nil
            }
            provider.registerDataRepresentation(forTypeIdentifier: UTType.url.identifier, visibility: .all) { completion in
                completion(fileURLData, nil)
                return nil
            }
        }

        provider.registerFileRepresentation(
            forTypeIdentifier: UTType.applicationBundle.identifier,
            fileOptions: [.openInPlace],
            visibility: .all
        ) { completion in
            completion(url, true, nil)
            return nil
        }

        return provider
    }
}
