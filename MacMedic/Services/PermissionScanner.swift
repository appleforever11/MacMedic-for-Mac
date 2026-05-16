import AppKit
import AVFoundation
import CoreGraphics
import Foundation

struct PermissionScanner {
    func scan() -> [PermissionDiagnostic] {
        [
            fullDiskAccess(),
            accessibility(),
            screenRecording(),
            camera(),
            microphone(),
            inputMonitoring(),
            filesAndFolders(),
            notifications()
        ]
    }

    private func fullDiskAccess() -> PermissionDiagnostic {
        #if APPSTORE
        return PermissionDiagnostic(
            id: "full-disk-access",
            title: "Full Disk Access",
            state: .unknown,
            detail: "The Mac App Store sandbox can still limit file access. Use folder pickers and System Settings guidance for broader diagnostics."
        )
        #else
        let protectedFolders = [
            "Library/Mail",
            "Library/Safari",
            "Library/Messages"
        ]
        .map { FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent($0) }
        .filter { FileManager.default.fileExists(atPath: $0.path) }

        guard !protectedFolders.isEmpty else {
            return PermissionDiagnostic(
                id: "full-disk-access",
                title: "Full Disk Access",
                state: .unknown,
                detail: "No standard protected folders were found for a safe local access probe."
            )
        }

        let canReadProtectedFolder = protectedFolders.contains { folder in
            (try? FileManager.default.contentsOfDirectory(
                at: folder,
                includingPropertiesForKeys: nil,
                options: [.skipsHiddenFiles]
            )) != nil
        }

        return PermissionDiagnostic(
            id: "full-disk-access",
            title: "Full Disk Access",
            state: canReadProtectedFolder ? .allowed : .needsPermission,
            detail: canReadProtectedFolder
                ? "MacMedic can read at least one protected Apple data location. Full Disk Access appears to be enabled."
                : "MacMedic could not read protected Apple data locations. Enable Full Disk Access, then quit and reopen MacMedic if macOS asks."
        )
        #endif
    }

    private func accessibility() -> PermissionDiagnostic {
        let allowed = AXIsProcessTrusted()
        return PermissionDiagnostic(
            id: "accessibility",
            title: "Accessibility",
            state: allowed ? .allowed : .needsPermission,
            detail: allowed
                ? "macOS reports Accessibility access is enabled for MacMedic."
                : "macOS reports Accessibility access is not enabled for MacMedic."
        )
    }

    private func screenRecording() -> PermissionDiagnostic {
        let allowed = CGPreflightScreenCaptureAccess()
        return PermissionDiagnostic(
            id: "screen-recording",
            title: "Screen Recording",
            state: allowed ? .allowed : .needsPermission,
            detail: allowed
                ? "macOS reports Screen Recording access is enabled."
                : "macOS reports Screen Recording access is not enabled."
        )
    }

    private func camera() -> PermissionDiagnostic {
        authorizationDiagnostic(
            id: "camera",
            title: "Camera",
            status: AVCaptureDevice.authorizationStatus(for: .video),
            allowedDetail: "macOS reports Camera access is enabled.",
            deniedDetail: "macOS reports Camera access is blocked or restricted.",
            notDeterminedDetail: "Camera access has not been requested by MacMedic."
        )
    }

    private func microphone() -> PermissionDiagnostic {
        authorizationDiagnostic(
            id: "microphone",
            title: "Microphone",
            status: AVCaptureDevice.authorizationStatus(for: .audio),
            allowedDetail: "macOS reports Microphone access is enabled.",
            deniedDetail: "macOS reports Microphone access is blocked or restricted.",
            notDeterminedDetail: "Microphone access has not been requested by MacMedic."
        )
    }

    private func authorizationDiagnostic(
        id: String,
        title: String,
        status: AVAuthorizationStatus,
        allowedDetail: String,
        deniedDetail: String,
        notDeterminedDetail: String
    ) -> PermissionDiagnostic {
        switch status {
        case .authorized:
            PermissionDiagnostic(id: id, title: title, state: .allowed, detail: allowedDetail)
        case .denied, .restricted:
            PermissionDiagnostic(id: id, title: title, state: .needsPermission, detail: deniedDetail)
        case .notDetermined:
            PermissionDiagnostic(id: id, title: title, state: .notDetermined, detail: notDeterminedDetail)
        @unknown default:
            PermissionDiagnostic(id: id, title: title, state: .unknown, detail: "macOS returned an unknown authorization state.")
        }
    }

    private func inputMonitoring() -> PermissionDiagnostic {
        PermissionDiagnostic(
            id: "input-monitoring",
            title: "Input Monitoring",
            state: .unknown,
            detail: "macOS does not provide a simple read-only public status check for Input Monitoring. Open System Settings to verify it."
        )
    }

    private func filesAndFolders() -> PermissionDiagnostic {
        PermissionDiagnostic(
            id: "files-and-folders",
            title: "Files and Folders",
            state: .unknown,
            detail: "Files and Folders permissions are per-folder grants. Use System Settings to review the exact folders macOS has listed."
        )
    }

    private func notifications() -> PermissionDiagnostic {
        PermissionDiagnostic(
            id: "notifications",
            title: "Notifications",
            state: .unknown,
            detail: "Notification status is checked asynchronously by macOS. Open System Settings to review alert delivery."
        )
    }
}
