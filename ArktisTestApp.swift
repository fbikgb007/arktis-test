import SwiftUI
import JL_BLEKit

@main
struct ArktisTestApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

final class BLEManager: ObservableObject {
    @Published var log: [String] = []
    @Published var devices: [JL_EntityM] = []
    @Published var connected: JL_EntityM?

    private let ble = JL_BLEMultiple()

    init() {
        ble.authEnable = true
        ble.authKey = nil          // 預設 key；鑑權測試的關鍵就是這裡
        ble.filterKey = nil
        ble.BLE_FILTER_ENABLE = false
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name(kJL_BLE_M_FOUND), object: nil, queue: .main
        ) { [weak self] _ in
            guard let self else { return }
            self.devices = self.ble.blePeripheralArr as? [JL_EntityM] ?? []
        }
        addLog("SDK 版本: \(JL_BLEMultiple.versionOfSDK())")
    }

    func addLog(_ s: String) {
        log.append(s)
        if log.count > 200 { log.removeFirst(log.count - 200) }
    }

    func scan() {
        addLog("開始掃描…（請先關閉《原聲》App，耳機戴上或開倉）")
        ble.scanStart()
    }

    func connect(_ entity: JL_EntityM) {
        addLog("連線中: \(entity.mItem)")
        ble.connectEntity(entity) { [weak self] status in
            guard let self else { return }
            self.addLog("連線狀態: \(status.rawValue) \(Self.describe(status))")
            if status == .paired {
                self.connected = entity
                self.addLog("鑑權通過 (mIsAuth=\(entity.mIsAuth))")
                if let cur = entity.mCmdManager.mTwsManager.mAncModeCurrent {
                    self.addLog("目前 ANC 模式: \(cur.mAncMode.rawValue)（0=一般 1=降噪 2=通透）")
                } else {
                    self.addLog("讀不到目前 ANC 模式（可能需等裝置資訊回傳）")
                }
            }
        }
    }

    func setMode(_ mode: JL_AncMode, label: String) {
        guard let entity = connected else { addLog("尚未連線"); return }
        let model = JLModel_ANC()
        model.mAncMode = mode
        entity.mCmdManager.mTwsManager.cmdSetANC(model)
        addLog("已送出切換: \(label)")
    }

    static func describe(_ s: JL_EntityM_Status) -> String {
        switch s {
        case .bleOFF: return "藍牙未開啟"
        case .connectFail: return "連線失敗"
        case .connecting: return "連線中"
        case .connectRepeat: return "重複連線"
        case .connectTimeout: return "連線逾時"
        case .connectRefuse: return "被拒絕"
        case .pairFail: return "配對/鑑權失敗"
        case .pairTimeout: return "配對逾時"
        case .paired: return "已配對（鑑權通過）"
        case .masterChanging: return "主從切換中"
        case .disconnectOk: return "已斷開"
        case .null: return "Entity 為空"
        @unknown default: return "未知狀態"
        }
    }
}

struct ContentView: View {
    @StateObject private var mgr = BLEManager()

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Arktis 鑑權測試").font(.title2).bold()
            Button("掃描耳機") { mgr.scan() }
                .buttonStyle(.borderedProminent)

            ForEach(mgr.devices, id: \.mUUID) { d in
                Button("連線：\(d.mItem)  RSSI \(d.mRSSI ?? 0)") { mgr.connect(d) }
                    .buttonStyle(.bordered)
            }

            HStack {
                Button("切通透") { mgr.setMode(.transparent, label: "通透") }
                    .buttonStyle(.borderedProminent)
                Button("切降噪") { mgr.setMode(.noiseReduction, label: "降噪") }
                    .buttonStyle(.borderedProminent)
                Button("一般") { mgr.setMode(.normal, label: "一般") }
                    .buttonStyle(.bordered)
            }
            .disabled(mgr.connected == nil)

            ScrollView {
                VStack(alignment: .leading) {
                    ForEach(Array(mgr.log.enumerated()), id: \.offset) { _, line in
                        Text(line).font(.footnote).textSelection(.enabled)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding()
    }
}
