import SwiftUI
import UIKit

private struct EmbeddedFFPatch: Identifiable, Hashable {
    let id: String
    let displayName: String
    let fileName: String
    let badge: String
    let bundleID: String = "com.dts.freefireth"
    let password: String = "00"

    static let all: [EmbeddedFFPatch] = [
        EmbeddedFFPatch(id: "aim_magic", displayName: "AIM MAGIC VIP", fileName: "AIM MAGIC VIP.3105", badge: "FF"),
        EmbeddedFFPatch(id: "aim_drag", displayName: "AIM DRAG X ANTEN VIP", fileName: "AIM DRAG X ANTEN VIP.3105", badge: "FF"),
        EmbeddedFFPatch(id: "aim_chest", displayName: "AIM CHEST X ANTENA VIP", fileName: "AIM CHEST X ANTENA VIP.3105", badge: "FF"),
        EmbeddedFFPatch(id: "aim_lock", displayName: "AIM LOCK VIP", fileName: "AIM LOCK VIP.3105", badge: "FF"),
        EmbeddedFFPatch(id: "aim_neck", displayName: "AIM NECK X ANTENA VIP", fileName: "AIM NECK X ANTENA VIP.3105", badge: "FF"),
    ]
}

struct ContentView: View {
    @EnvironmentObject private var appState: AppState
    @AppStorage(AppLanguage.storageKey) private var languageCode = AppLanguage.vietnamese.rawValue

    @State private var selectedIDs: Set<String> = [EmbeddedFFPatch.all[0].id]
    @State private var appliedIDs: Set<String> = []
    @State private var cachedProjectIDs: [String: UUID] = [:]
    @State private var isWorking = false
    @State private var progressMessage = ""
    @State private var resultTitle = ""
    @State private var resultMessage = ""
    @State private var showResultAlert = false

    private let textMain = Color(red: 0.08, green: 0.09, blue: 0.12)
    private let textSub = Color(red: 0.36, green: 0.39, blue: 0.45)

    private var isVietnamese: Bool {
        languageCode == AppLanguage.vietnamese.rawValue
    }

    private var allSelected: Bool {
        selectedIDs.count == EmbeddedFFPatch.all.count
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.97, green: 0.97, blue: 0.96), Color(red: 0.94, green: 0.94, blue: 0.93)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    topBar
                    heroCard
                    targetsCard
                    actionButtons
                    infoCard
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 32)
            }

            if isWorking {
                Color.black.opacity(0.35).ignoresSafeArea()
                VStack(spacing: 12) {
                    ProgressView()
                        .scaleEffect(1.2)
                    Text(progressMessage)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(textMain)
                        .multilineTextAlignment(.center)
                }
                .padding(22)
                .background(Color.white.opacity(0.95), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .shadow(color: .black.opacity(0.15), radius: 18, y: 8)
            }
        }
        .preferredColorScheme(.light)
        .onAppear {
            refreshAppliedStates()
        }
        .alert(resultTitle, isPresented: $showResultAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(resultMessage)
        }
    }

    private var topBar: some View {
        HStack {
            HStack(spacing: 6) {
                Image(systemName: "shield.lefthalf.filled.badge.checkmark")
                    .font(.system(size: 13, weight: .semibold))
                Text("v2.0")
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
            }
            .foregroundColor(textMain)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(Color.white.opacity(0.92), in: Capsule())
            .overlay(Capsule().stroke(Color.black.opacity(0.10), lineWidth: 1))

            Spacer()

            Text("Hiếu Gamer")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(textMain)

            Spacer()

            Button {
                languageCode = isVietnamese ? AppLanguage.english.rawValue : AppLanguage.vietnamese.rawValue
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "globe")
                        .font(.system(size: 13, weight: .semibold))
                    Text(isVietnamese ? "Tiếng Việt" : "English")
                        .font(.system(size: 13, weight: .semibold))
                }
                .foregroundColor(textMain)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Color.white.opacity(0.92), in: Capsule())
                .overlay(Capsule().stroke(Color.black.opacity(0.10), lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
    }

    private var heroCard: some View {
        VStack(spacing: 14) {
            HStack(spacing: 14) {
                if let logoPath = Bundle.main.path(forResource: "MenuLogo", ofType: "jpg"),
                   let uiImg = UIImage(contentsOfFile: logoPath) {
                    Image(uiImage: uiImg)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 68, height: 68)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Color.black.opacity(0.08), lineWidth: 1)
                        )
                        .shadow(color: .black.opacity(0.12), radius: 6, y: 3)
                } else {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.indigo.opacity(0.15))
                        .frame(width: 68, height: 68)
                        .overlay(
                            Image(systemName: "bolt.shield.fill")
                                .font(.system(size: 28))
                                .foregroundColor(.indigo)
                        )
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Hiếu Gamer")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(textMain)
                    Text(isVietnamese ? "Ứng dụng được phát triển bởi Hiếu Gamer" : "Developed by Hiếu Gamer")
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundColor(textSub)
                        .lineLimit(2)
                    Text("com.dts.freefireth")
                        .font(.system(size: 11.5, design: .monospaced))
                        .foregroundColor(textSub)
                }

                Spacer(minLength: 4)

                HStack(spacing: 5) {
                    Circle()
                        .fill(appState.exploitStatus.isFailed ? Color.red : Color(red: 0.14, green: 0.68, blue: 0.38))
                        .frame(width: 7, height: 7)
                    Text(statusBadgeText)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(appState.exploitStatus.isFailed ? .red : Color(red: 0.08, green: 0.55, blue: 0.30))
                }
                .padding(.horizontal, 11)
                .padding(.vertical, 6)
                .background(
                    (appState.exploitStatus.isFailed ? Color.red : Color.green).opacity(0.14),
                    in: Capsule()
                )
            }

            Divider()

            HStack(spacing: 12) {
                Label("iOS \(AppInfo.osVersion)", systemImage: "iphone")
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundColor(textSub)

                Label(AppInfo.machineName, systemImage: "cpu")
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundColor(textSub)
                    .lineLimit(1)

                Spacer()

                if !appliedIDs.isEmpty {
                    Label(
                        isVietnamese ? "Đã inject" : "Injected",
                        systemImage: "checkmark.seal.fill"
                    )
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color(red: 0.08, green: 0.55, blue: 0.30))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.green.opacity(0.13), in: Capsule())
                }
            }
        }
        .padding(16)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: .black.opacity(0.06), radius: 14, y: 5)
    }

    private var targetsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(isVietnamese ? "Mục tiêu" : "Targets")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(textMain)
                    Text(isVietnamese ? "Đã chọn \(selectedIDs.count) / \(EmbeddedFFPatch.all.count)" : "Selected \(selectedIDs.count) / \(EmbeddedFFPatch.all.count)")
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundColor(textSub)
                }

                Spacer()

                Button {
                    if allSelected {
                        selectedIDs.removeAll()
                    } else {
                        selectedIDs = Set(EmbeddedFFPatch.all.map(\.id))
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: allSelected ? "xmark.circle" : "checkmark.circle")
                            .font(.system(size: 12.5, weight: .semibold))
                        Text(allSelected
                             ? (isVietnamese ? "Bỏ chọn tất cả" : "Deselect All")
                             : (isVietnamese ? "Chọn tất cả" : "Select All"))
                            .font(.system(size: 12.5, weight: .semibold))
                    }
                    .foregroundColor(textMain)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(Color.black.opacity(0.06), in: Capsule())
                    .overlay(Capsule().stroke(Color.black.opacity(0.10), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }

            VStack(spacing: 10) {
                ForEach(EmbeddedFFPatch.all) { item in
                    let isSelected = selectedIDs.contains(item.id)
                    let isApplied = appliedIDs.contains(item.id)

                    Button {
                        if isSelected {
                            selectedIDs.remove(item.id)
                        } else {
                            selectedIDs.insert(item.id)
                        }
                    } label: {
                        HStack(spacing: 12) {
                            Text(item.badge)
                                .font(.system(size: 13, weight: .bold, design: .monospaced))
                                .foregroundColor(textMain)
                                .frame(width: 42, height: 42)
                                .background(Color.black.opacity(0.06), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(Color.black.opacity(0.18), lineWidth: 1)
                                )

                            VStack(alignment: .leading, spacing: 3) {
                                HStack(spacing: 6) {
                                    Text(item.displayName)
                                        .font(.system(size: 14.5, weight: .bold))
                                        .foregroundColor(textMain)
                                        .lineLimit(1)
                                    if isApplied {
                                        Text(isVietnamese ? "Đã inject" : "Active")
                                            .font(.system(size: 10.5, weight: .bold))
                                            .foregroundColor(Color(red: 0.08, green: 0.55, blue: 0.30))
                                            .padding(.horizontal, 7)
                                            .padding(.vertical, 2)
                                            .background(Color.green.opacity(0.15), in: Capsule())
                                    }
                                }
                                Text(item.bundleID)
                                    .font(.system(size: 12, design: .monospaced))
                                    .foregroundColor(textSub)
                            }

                            Spacer()

                            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 22))
                                .foregroundColor(isSelected ? Color(red: 0.13, green: 0.16, blue: 0.45) : Color.black.opacity(0.22))
                        }
                        .padding(12)
                        .background(
                            Color.white,
                            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(isSelected ? Color.black.opacity(0.32) : Color.black.opacity(0.10), lineWidth: 1.1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(16)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: .black.opacity(0.06), radius: 14, y: 5)
    }

    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button {
                runInject()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "bolt.shield.fill")
                    Text("Inject (\(selectedIDs.count))")
                        .font(.system(size: 16, weight: .bold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(
                    LinearGradient(
                        colors: [Color(red: 0.12, green: 0.15, blue: 0.52), Color(red: 0.12, green: 0.13, blue: 0.22)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    in: Capsule()
                )
                .shadow(color: Color(red: 0.10, green: 0.13, blue: 0.40).opacity(0.25), radius: 10, y: 5)
            }
            .buttonStyle(.plain)
            .disabled(isWorking || selectedIDs.isEmpty)
            .opacity(selectedIDs.isEmpty ? 0.55 : 1)

            Button {
                runUnpatch()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.uturn.backward.circle.fill")
                    Text(isVietnamese ? "Hoàn tác (\(selectedIDs.count))" : "Restore (\(selectedIDs.count))")
                        .font(.system(size: 16, weight: .bold))
                }
                .foregroundColor(Color(red: 0.78, green: 0.20, blue: 0.20))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(Color(red: 0.96, green: 0.88, blue: 0.87), in: Capsule())
            }
            .buttonStyle(.plain)
            .disabled(isWorking || selectedIDs.isEmpty)
            .opacity(selectedIDs.isEmpty ? 0.55 : 1)
        }
    }

    private var infoCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(isVietnamese ? "Thông tin" : "Information")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(textMain)

            infoRow(step: "01", text: "KÊNH THÔNG BÁO: @invincibles_02")
            infoRow(step: "02", text: "NHÓM CHAT: @invincibles_01")
            infoRow(step: "03", text: "ADMIN: @hieugamer")
        }
        .padding(16)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: .black.opacity(0.06), radius: 14, y: 5)
    }

    private func infoRow(step: String, text: String) -> some View {
        HStack(spacing: 12) {
            Text(step)
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundColor(textMain)
                .frame(width: 30, height: 30)
                .background(Color.black.opacity(0.06), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Color.black.opacity(0.10), lineWidth: 1))
            Text(text)
                .font(.system(size: 13.5, weight: .medium))
                .foregroundColor(textSub)
            Spacer()
        }
    }

    private var statusBadgeText: String {
        if appState.kernelExploitRunning {
            return isVietnamese ? "Đang tải..." : "Loading..."
        }
        if appState.exploitStatus.isFailed {
            return isVietnamese ? "Lỗi" : "Failed"
        }
        return isVietnamese ? "Sẵn sàng" : "Ready"
    }

    private func loadProject(for item: EmbeddedFFPatch) throws -> PatchProject {
        let baseName = (item.fileName as NSString).deletingPathExtension
        guard let url = Bundle.main.url(forResource: baseName, withExtension: "3105")
                ?? Bundle.main.url(forResource: baseName, withExtension: "3105", subdirectory: "EmbeddedPatches") else {
            throw PatchPackageError.unsupportedFormat
        }
        let data = try Data(contentsOf: url)
        let decoded = try PatchPackageCodec.decode(data, password: item.password)
        var project = decoded.project
        project.bundleIdentifiers = [item.bundleID]
        project.rules = project.rules.map { rule in
            var copy = rule
            copy.bundleID = item.bundleID
            return copy
        }
        project.directories = project.directories.map { dir in
            var copy = dir
            copy.bundleID = item.bundleID
            return copy
        }
        return project
    }

    private func refreshAppliedStates() {
        DispatchQueue.global(qos: .userInitiated).async {
            var active: Set<String> = []
            var idMap: [String: UUID] = [:]
            for item in EmbeddedFFPatch.all {
                if let project = try? loadProject(for: item) {
                    idMap[item.id] = project.id
                    if DevicePatchService.latestReceipt(projectID: project.id) != nil {
                        active.insert(item.id)
                    }
                }
            }
            DispatchQueue.main.async {
                self.cachedProjectIDs = idMap
                self.appliedIDs = active
            }
        }
    }

    private func runInject() {
        let chosen = EmbeddedFFPatch.all.filter { selectedIDs.contains($0.id) }
        guard !chosen.isEmpty else { return }

        isWorking = true
        progressMessage = isVietnamese ? "Đang giải mã & inject..." : "Decoding & injecting..."

        DispatchQueue.global(qos: .userInitiated).async {
            var succeeded: [String] = []
            var failed: [String] = []

            for item in chosen {
                do {
                    let project = try loadProject(for: item)
                    if let existing = DevicePatchService.latestReceipt(projectID: project.id) {
                        try DevicePatchService.restore(receipt: existing, allowChangedTargets: true)
                    }
                    _ = try DevicePatchService.apply(project: project)
                    succeeded.append(item.displayName)
                } catch {
                    failed.append("\(item.displayName): \(error)")
                }
            }

            DispatchQueue.main.async {
                self.isWorking = false
                self.refreshAppliedStates()
                self.resultTitle = self.isVietnamese ? "Inject hoàn tất" : "Inject Complete"
                var lines: [String] = []
                if !succeeded.isEmpty {
                    lines.append((self.isVietnamese ? "Thành công: " : "Success: ") + succeeded.joined(separator: ", "))
                }
                if !failed.isEmpty {
                    lines.append((self.isVietnamese ? "Thất bại: " : "Failed: ") + failed.joined(separator: "\n"))
                }
                self.resultMessage = lines.joined(separator: "\n\n")
                self.showResultAlert = true
            }
        }
    }

    private func runUnpatch() {
        let chosen = EmbeddedFFPatch.all.filter { selectedIDs.contains($0.id) }
        guard !chosen.isEmpty else { return }

        isWorking = true
        progressMessage = isVietnamese ? "Đang hoàn tác file gốc..." : "Restoring original files..."

        DispatchQueue.global(qos: .userInitiated).async {
            var restored: [String] = []
            var skipped: [String] = []

            for item in chosen {
                do {
                    let projectID: UUID
                    if let cached = cachedProjectIDs[item.id] {
                        projectID = cached
                    } else {
                        projectID = try loadProject(for: item).id
                    }
                    if let receipt = DevicePatchService.latestReceipt(projectID: projectID) {
                        try DevicePatchService.restore(receipt: receipt, allowChangedTargets: true)
                        restored.append(item.displayName)
                    } else {
                        skipped.append(item.displayName)
                    }
                } catch {
                    skipped.append("\(item.displayName) (\(error))")
                }
            }

            DispatchQueue.main.async {
                self.isWorking = false
                self.refreshAppliedStates()
                self.resultTitle = self.isVietnamese ? "Hoàn tác hoàn tất" : "Restore Complete"
                var lines: [String] = []
                if !restored.isEmpty {
                    lines.append((self.isVietnamese ? "Đã gỡ: " : "Restored: ") + restored.joined(separator: ", "))
                }
                if !skipped.isEmpty {
                    lines.append((self.isVietnamese ? "Chưa inject / bỏ qua: " : "Not active: ") + skipped.joined(separator: ", "))
                }
                self.resultMessage = lines.joined(separator: "\n\n")
                self.showResultAlert = true
            }
        }
    }
}
