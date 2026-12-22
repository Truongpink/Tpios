import UIKit
import WebKit

final class TPIOSCaoXu: UIView, UIGestureRecognizerDelegate {

    var onBack: (() -> Void)?
    var onClose: (() -> Void)?

    private let headerHeight: CGFloat = 50
    private let minWidth: CGFloat = 220
    private let minHeight: CGFloat = 300

    private let headerView = UIView()
    private let backButton = UIButton(type: .system)
    private let closeButton = UIButton(type: .system)
    private let titleLabel = UILabel()
    private let statusLabel = UILabel()
    private let progressLabel = UILabel()
    private let progressView = UIProgressView(progressViewStyle: .default)
    private let processTitleLabel = UILabel()
    private let processLabel = UILabel()
    private let startButton = UIButton(type: .system)
    private let stopButton = UIButton(type: .system)
    private let startCaption = UILabel()
    private let stopCaption = UILabel()
    private let logTitleLabel = UILabel()
    private let logView = UITextView()
    private let tuckHandle = UIButton(type: .system)
    private let copyButton = UIButton(type: .system)
    private let clearButton = UIButton(type: .system)
    private let resizeHandle = UILabel()
    private let domModeButton = UIButton(type: .system)
    private let domScopeLabel = UILabel()
    private let domCaptureButton = UIButton(type: .system)

    private var taskNames: [String] = []
    private var completedTasks: [Bool] = []
    private var taskDetails: [String] = []
    private var taskURLs: [String] = []
    private var observedPageURLs: [String] = []
    private var checkInPageURL: String?
    private var missionsPageURL: String?
    private var missionsPageNavigationURL: String?
    private var lastMissionEntryPromptURL: String?
    private var lastMissionEntryTapURL: String?
    private var missionEntryTapStartedAt: Date?
    private var missionEntryTapAttempts = 0
    private var missionEntryTapFailureLogged = false
    private var missionEntryNotBefore: Date?
    private var lastCheckInTapURL: String?
    private var checkInTapStartedAt: Date?
    private var sessionActive = false
    private var lastObservedPageURL: String?
    private var lastObservedScreenSignature: String?
    private var lastDOMDiagnosticSignature: String?
    private var loggedTaskPageDiagnosticKeys = Set<String>()
    private var lastNativeDiagnosticSignature: String?

    private var logs: [String] = []
    private var domCaptureModeEnabled = false
    private var domCaptureRecords: [[String: Any]] = []
    private var domCaptureSequence = 0
    private var domCaptureSessionID = ""
    private var resizeStartFrame = CGRect.zero
    private var resizeStartPoint = CGPoint.zero
    private var moveStartFrame = CGRect.zero
    private var moveStartedTucked = false
    private var isTuckedToEdge = false
    private var tuckedToLeft = false
    private var expandedFrame = CGRect.zero
    private var observerTimer: DispatchSourceTimer?
    private var didLogObserverDiagnostics = false
    private var automationEnabled = false
    private enum AutomationPhase { case selecting, waitingForPage, scrolling, returning }
    private var automationPhase: AutomationPhase = .selecting
    private var automationTaskIndex: Int?
    private var automationStartedAt: Date?
    private var automationEnteredTaskPage = false
    private var automationDuration: TimeInterval = 15
    private var attemptedTaskIndices = Set<Int>()
    private var automationScanCursor = 0
    private var lastAutomationLogIndex: Int?
    private var lastClaimScanSignature: String?
    private var claimRetryBlockedTitles = Set<String>()
    private var taskLookupFailures = [String: Int]()
    private var lastBottomScanSignature: String?
    private var bottomScanCount = 0
    private var visibleWebMissionTitles: [String] = []
    private var collectedMissionNames: [String] = []
    private var hasCurrentMissionSnapshot = false
    private var missionDayKey = ""
    private var lastMissionScrollSignature: String?
    private var lastVoucherPopupAttemptAt: Date?
    private var lastVoucherPopupLogSignature: String?
    private var recoveryNavigationAttempts = 0

    private let stateKey = "TPIOSCaoXuObservedState"
    private let logKey = "TPIOSCaoXuLogs"

    override init(frame: CGRect) {
        super.init(frame: frame)
        loadState()
        setup()
        refresh()
        NotificationCenter.default.addObserver(
            self, selector: #selector(appWillResignActive),
            name: UIApplication.willResignActiveNotification, object: nil
        )
        NotificationCenter.default.addObserver(
            self, selector: #selector(appDidBecomeActive),
            name: UIApplication.didBecomeActiveNotification, object: nil
        )
        sessionActive = true
        startObserver()
        appendLog("Đang quan sát Lazada; chờ anh bấm Bắt đầu để chạy nhiệm vụ")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        stopObserver()
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func appWillResignActive() {
        guard sessionActive else { return }
        sessionActive = false
        automationEnabled = false
        stopObserver()
        resetAutomationPosition()
        refresh()
        if !domCaptureModeEnabled {
            appendLog("Ứng dụng TPIOS rời trạng thái active; đã tạm dừng và giữ tiến độ")
        }
    }

    @objc private func appDidBecomeActive() {
        guard observerTimer == nil else { return }
        sessionActive = true
        if domCaptureModeEnabled { return }
        appendLog("Ứng dụng hoạt động trở lại; tiếp tục quan sát. Automation vẫn tạm dừng để tránh lặp nhiệm vụ đang dở.")
        startObserver()
        refresh()
    }

    private func setup() {
        TPIOSPanelStyle.applyGlassBackground(to: self, cornerRadius: 24)

        headerView.backgroundColor = UIColor(red: 0.075, green: 0.085, blue: 0.105, alpha: 1)
        headerView.layer.cornerRadius = 24
        headerView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        addSubview(headerView)

        styleHeaderButton(backButton, title: "‹", size: 30, action: #selector(backTapped))
        styleHeaderButton(closeButton, title: "×", size: 27, action: #selector(closeTapped))
        headerView.addSubview(backButton)
        headerView.addSubview(closeButton)

        titleLabel.text = "CÀO XU LAZADA"
        titleLabel.textColor = .white
        titleLabel.font = .systemFont(ofSize: 15, weight: .bold)
        titleLabel.textAlignment = .center
        headerView.addSubview(titleLabel)

        statusLabel.textColor = UIColor.white.withAlphaComponent(0.9)
        statusLabel.font = .systemFont(ofSize: 12, weight: .medium)
        statusLabel.numberOfLines = 2
        statusLabel.textAlignment = .center
        addSubview(statusLabel)

        progressLabel.textColor = UIColor.white.withAlphaComponent(0.7)
        progressLabel.font = .monospacedSystemFont(ofSize: 11, weight: .medium)
        progressLabel.textAlignment = .center
        addSubview(progressLabel)

        progressView.progressTintColor = UIColor(red: 0.25, green: 0.82, blue: 0.55, alpha: 1)
        progressView.trackTintColor = UIColor.white.withAlphaComponent(0.12)
        addSubview(progressView)

        processTitleLabel.text = "TIẾN TRÌNH TOOL"
        processTitleLabel.textColor = UIColor.white.withAlphaComponent(0.72)
        processTitleLabel.font = .systemFont(ofSize: 10, weight: .bold)
        addSubview(processTitleLabel)

        processLabel.text = "Chờ bắt đầu xử lý nhiệm vụ"
        processLabel.textColor = UIColor.white.withAlphaComponent(0.9)
        processLabel.font = .systemFont(ofSize: 11, weight: .medium)
        processLabel.numberOfLines = 2
        processLabel.lineBreakMode = .byTruncatingTail
        processLabel.backgroundColor = UIColor.white.withAlphaComponent(0.06)
        processLabel.layer.cornerRadius = 7
        processLabel.clipsToBounds = true
        processLabel.textAlignment = .left
        addSubview(processLabel)

        configureRoundAction(startButton, icon: "play.fill",
                             colors: [UIColor(red: 0.36, green: 0.88, blue: 0.55, alpha: 1),
                                      UIColor(red: 0.06, green: 0.52, blue: 0.33, alpha: 1)],
                             action: #selector(startTapped))
        configureRoundAction(stopButton, icon: "pause.fill",
                             colors: [UIColor(red: 1.0, green: 0.48, blue: 0.38, alpha: 1),
                                      UIColor(red: 0.68, green: 0.16, blue: 0.16, alpha: 1)],
                             action: #selector(stopTapped))
        addSubview(startButton)
        addSubview(stopButton)

        startCaption.text = "Bắt đầu"
        stopCaption.text = "Tạm dừng"
        for label in [startCaption, stopCaption] {
            label.textColor = UIColor.white.withAlphaComponent(0.86)
            label.font = .systemFont(ofSize: 10, weight: .semibold)
            label.textAlignment = .center
            addSubview(label)
        }

        logTitleLabel.text = "LOG CHẠM ĐIỂM DANH / NHẬN XU"
        logTitleLabel.textColor = UIColor.white.withAlphaComponent(0.82)
        logTitleLabel.font = .systemFont(ofSize: 11, weight: .bold)
        addSubview(logTitleLabel)

        logView.backgroundColor = UIColor(red: 0.055, green: 0.065, blue: 0.08, alpha: 1)
        logView.textColor = UIColor.white.withAlphaComponent(0.88)
        logView.font = .monospacedSystemFont(ofSize: 10, weight: .regular)
        logView.layer.cornerRadius = 10
        logView.isEditable = false
        logView.alwaysBounceVertical = true
        logView.textContainerInset = UIEdgeInsets(top: 7, left: 7, bottom: 7, right: 7)
        addSubview(logView)

        configureSmallButton(copyButton, title: "Sao chép log", action: #selector(copyTapped))
        configureSmallButton(clearButton, title: "Xóa log", action: #selector(clearTapped))
        addSubview(copyButton)
        addSubview(clearButton)

        configureSmallButton(domModeButton, title: "Ghi DOM thủ công", action: #selector(domModeTapped))
        addSubview(domModeButton)
        domScopeLabel.text = "Tự nhận diện màn hình · chỉ ghi phần liên quan"
        domScopeLabel.textColor = UIColor.white.withAlphaComponent(0.72)
        domScopeLabel.font = .systemFont(ofSize: 10, weight: .medium)
        domScopeLabel.textAlignment = .center
        domScopeLabel.adjustsFontSizeToFitWidth = true
        addSubview(domScopeLabel)
        configureSmallButton(domCaptureButton, title: "Ghi DOM nhiệm vụ này", action: #selector(captureDOMTapped))
        addSubview(domCaptureButton)
        domScopeLabel.isHidden = true
        domCaptureButton.isHidden = true

        resizeHandle.text = "↘"
        resizeHandle.textColor = UIColor.white.withAlphaComponent(0.58)
        resizeHandle.font = .systemFont(ofSize: 18, weight: .medium)
        resizeHandle.textAlignment = .center
        resizeHandle.isUserInteractionEnabled = true
        addSubview(resizeHandle)

        tuckHandle.setTitle("↔", for: .normal)
        tuckHandle.setTitleColor(.white, for: .normal)
        tuckHandle.titleLabel?.font = .systemFont(ofSize: 25, weight: .semibold)
        tuckHandle.backgroundColor = UIColor(red: 0.075, green: 0.085, blue: 0.105, alpha: 1)
        tuckHandle.layer.cornerRadius = 18
        tuckHandle.isHidden = true
        addSubview(tuckHandle)

        let move = UIPanGestureRecognizer(target: self, action: #selector(movePanned(_:)))
        move.delegate = self
        move.cancelsTouchesInView = false
        headerView.addGestureRecognizer(move)

        let tuckedMove = UIPanGestureRecognizer(target: self, action: #selector(movePanned(_:)))
        tuckedMove.delegate = self
        tuckedMove.cancelsTouchesInView = false
        tuckHandle.addGestureRecognizer(tuckedMove)

        let resize = UIPanGestureRecognizer(target: self, action: #selector(resizePanned(_:)))
        resize.cancelsTouchesInView = false
        resizeHandle.addGestureRecognizer(resize)
    }

    private func styleHeaderButton(_ button: UIButton, title: String, size: CGFloat, action: Selector) {
        button.setTitle(title, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: size, weight: .regular)
        button.addTarget(self, action: action, for: .touchUpInside)
    }

    private func configureRoundAction(_ button: UIButton, icon: String, colors: [UIColor], action: Selector) {
        button.setImage(UIImage(systemName: icon), for: .normal)
        button.tintColor = .white
        button.imageView?.contentMode = .scaleAspectFit
        button.addTarget(self, action: action, for: .touchUpInside)
        TPIOSPanelStyle.applyGradientFill(to: button, colors: colors, cornerRadius: 24)
    }

    private func configureSmallButton(_ button: UIButton, title: String, action: Selector) {
        button.setTitle(title, for: .normal)
        button.setTitleColor(UIColor.white.withAlphaComponent(0.88), for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 10, weight: .semibold)
        button.backgroundColor = UIColor.white.withAlphaComponent(0.09)
        button.layer.cornerRadius = 8
        button.addTarget(self, action: action, for: .touchUpInside)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let scale = min(bounds.width / 240, bounds.height / 350)
        let header = 50 * scale
        let inset = 12 * scale
        let width = max(0, bounds.width - inset * 2)

        headerView.frame = CGRect(x: 0, y: 0, width: bounds.width, height: header)
        backButton.frame = CGRect(x: 3 * scale, y: 2 * scale, width: 40 * scale, height: 44 * scale)
        closeButton.frame = CGRect(x: bounds.width - 43 * scale, y: 2 * scale, width: 40 * scale, height: 44 * scale)
        titleLabel.frame = CGRect(x: 44 * scale, y: 0, width: max(0, bounds.width - 88 * scale), height: header)

        statusLabel.frame = CGRect(x: inset, y: header + 7 * scale, width: width, height: 32 * scale)
        progressLabel.frame = CGRect(x: inset, y: header + 40 * scale, width: width, height: 17 * scale)
        progressView.frame = CGRect(x: inset, y: header + 60 * scale, width: width, height: 4 * scale)

        let buttonSize = min(46 * scale, max(34, width * 0.23))
        processTitleLabel.frame = CGRect(x: inset, y: header + 68 * scale, width: width, height: 13 * scale)
        processLabel.frame = CGRect(x: inset, y: header + 82 * scale, width: width, height: 30 * scale)

        let buttonY = header + 118 * scale
        let leftX = bounds.midX - buttonSize - 12 * scale
        let rightX = bounds.midX + 12 * scale
        startButton.frame = CGRect(x: leftX, y: buttonY, width: buttonSize, height: buttonSize)
        stopButton.frame = CGRect(x: rightX, y: buttonY, width: buttonSize, height: buttonSize)
        startButton.layer.cornerRadius = buttonSize / 2
        stopButton.layer.cornerRadius = buttonSize / 2
        TPIOSPanelStyle.syncFrames(in: startButton)
        TPIOSPanelStyle.syncFrames(in: stopButton)
        startCaption.frame = CGRect(x: leftX - 5, y: buttonY + buttonSize + 2 * scale, width: buttonSize + 10, height: 14 * scale)
        stopCaption.frame = CGRect(x: rightX - 5, y: buttonY + buttonSize + 2 * scale, width: buttonSize + 10, height: 14 * scale)

        let footerY = bounds.height - 40 * scale
        copyButton.frame = CGRect(x: inset, y: footerY, width: (width - 6 * scale) / 2, height: 30 * scale)
        clearButton.frame = CGRect(x: inset + (width + 6 * scale) / 2, y: footerY, width: (width - 6 * scale) / 2, height: 30 * scale)
        if domCaptureModeEnabled {
            domModeButton.frame = CGRect(x: inset, y: header + 6 * scale, width: width, height: 28 * scale)
            domScopeLabel.frame = CGRect(x: inset, y: header + 40 * scale, width: width, height: 28 * scale)
            domCaptureButton.frame = CGRect(x: inset, y: header + 70 * scale, width: width, height: 36 * scale)
            logTitleLabel.frame = CGRect(x: inset, y: header + 110 * scale, width: width, height: 16 * scale)
            logView.frame = CGRect(x: inset, y: header + 128 * scale, width: width,
                                   height: max(20, footerY - header - 134 * scale))
        } else {
            domModeButton.frame = CGRect(x: inset, y: buttonY + buttonSize + 18 * scale, width: width, height: 26 * scale)
            let logY = buttonY + buttonSize + 48 * scale
            logTitleLabel.frame = CGRect(x: inset, y: logY, width: width, height: 16 * scale)
            logView.frame = CGRect(x: inset, y: logY + 18 * scale, width: width,
                                   height: max(20, footerY - logY - 22 * scale))
        }
        resizeHandle.frame = CGRect(x: bounds.width - 36 * scale, y: bounds.height - 36 * scale,
                                    width: 34 * scale, height: 34 * scale)
        resizeHandle.font = .systemFont(ofSize: 18 * scale, weight: .medium)
        tuckHandle.frame = bounds
    }

    private func loadState() {
        let defaults = UserDefaults.standard
        if let data = defaults.data(forKey: stateKey),
           let state = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            taskNames = state["tasks"] as? [String] ?? []
            completedTasks = state["completed"] as? [Bool] ?? []
            taskDetails = state["details"] as? [String] ?? []
            taskURLs = state["urls"] as? [String] ?? []
            observedPageURLs = state["pageURLs"] as? [String] ?? []
            checkInPageURL = state["checkInPageURL"] as? String
            missionsPageURL = state["missionsPageURL"] as? String
            missionsPageNavigationURL = state["missionsPageNavigationURL"] as? String
        }
        if completedTasks.count < taskNames.count {
            completedTasks.append(contentsOf: repeatElement(false, count: taskNames.count - completedTasks.count))
        } else if completedTasks.count > taskNames.count {
            completedTasks = Array(completedTasks.prefix(taskNames.count))
        }
        // Remove known UI headings/CTA labels and product metadata left by earlier observer versions.
        let validIndices = taskNames.indices.filter { isLikelyTaskName(taskNames[$0]) }
        if validIndices.count != taskNames.count {
            let oldDetails = taskDetails
            let oldURLs = taskURLs
            taskNames = validIndices.map { taskNames[$0] }
            completedTasks = validIndices.map { completedTasks[$0] }
            taskDetails = validIndices.map { $0 < oldDetails.count ? oldDetails[$0] : "" }
            taskURLs = validIndices.map { $0 < oldURLs.count ? oldURLs[$0] : "" }
        }
        if taskDetails.count < taskNames.count {
            taskDetails.append(contentsOf: repeatElement("", count: taskNames.count - taskDetails.count))
        } else if taskDetails.count > taskNames.count {
            taskDetails = Array(taskDetails.prefix(taskNames.count))
        }
        if taskURLs.count < taskNames.count {
            taskURLs.append(contentsOf: repeatElement("", count: taskNames.count - taskURLs.count))
        } else if taskURLs.count > taskNames.count {
            taskURLs = Array(taskURLs.prefix(taskNames.count))
        }
        logs = defaults.stringArray(forKey: logKey) ?? []
        missionDayKey = stateDayKey()
        if let savedData = defaults.data(forKey: stateKey),
           let savedState = try? JSONSerialization.jsonObject(with: savedData) as? [String: Any] {
            let savedDay = savedState["missionDayKey"] as? String ?? ""
            if savedDay != missionDayKey {
                taskNames.removeAll()
                completedTasks.removeAll()
                taskDetails.removeAll()
                taskURLs.removeAll()
                collectedMissionNames.removeAll()
                attemptedTaskIndices.removeAll()
                missionsPageURL = nil
                missionsPageNavigationURL = nil
                lastMissionEntryTapURL = nil
                missionEntryTapStartedAt = nil
                missionEntryTapAttempts = 0
                missionEntryTapFailureLogged = false
                hasCurrentMissionSnapshot = false
            }
        }
        sessionActive = false
    }

    private func stateDayKey() -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar.current
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone.current
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }

    private func saveState() {
        let state: [String: Any] = [
            "tasks": taskNames, "completed": completedTasks,
            "details": taskDetails, "urls": taskURLs,
            "pageURLs": observedPageURLs,
            "checkInPageURL": checkInPageURL ?? "",
            "missionsPageURL": missionsPageURL ?? "",
            "missionsPageNavigationURL": missionsPageNavigationURL ?? "",
            "missionDayKey": missionDayKey.isEmpty ? stateDayKey() : missionDayKey
        ]
        if let data = try? JSONSerialization.data(withJSONObject: state) {
            UserDefaults.standard.set(data, forKey: stateKey)
        }
        UserDefaults.standard.set(logs, forKey: logKey)
    }

    private func appendLog(_ message: String) {
        guard !domCaptureModeEnabled else { return }
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        let timestamp = formatter.string(from: Date())
        processLabel.text = "  [\(timestamp)] \(message)"

        guard isImportantLogMessage(message) else { return }
        logs.append("[\(timestamp)] \(message)")
        if logs.count > 250 { logs.removeFirst(logs.count - 250) }
        saveState()
        refreshLog()
    }

    private func isImportantLogMessage(_ message: String) -> Bool {
        let value = message.lowercased()
        let importantPrefixes = [
            "điểm danh:", "nhận xu", "nút nhận", "đã chạm hid nút nhận",
            "quét nút nhận", "giao diện báo hoàn thành", "lazada hiển thị trạng thái hoàn thành"
        ]
        if importantPrefixes.contains(where: { value.hasPrefix($0) }) { return true }

        let errorMarkers = [
            "lỗi", "không tìm thấy", "không xác nhận", "không thể", "không có back",
            "chưa hỗ trợ", "không thực hiện", "tạm dừng an toàn", "dừng tự động",
            "popup", "timeout", "mất trạng thái foreground", "không mở trang",
            "không gửi được", "nằm ngoài", "bỏ qua an toàn", "chặn điều hướng"
        ]
        return errorMarkers.contains(where: { value.contains($0) })
    }

    private func refresh() {
        let total = taskNames.count
        let completed = completedTasks.filter { $0 }.count
        progressLabel.text = hasCurrentMissionSnapshot
            ? "\(completed)/\(total) hoàn thành · còn \(max(0, total - completed))"
            : "Chờ đồng bộ danh sách nhiệm vụ Lazada"
        startCaption.text = automationEnabled ? "Đang chạy" : (sessionActive ? "Bắt đầu" : "Tiếp tục")
        progressView.progress = !hasCurrentMissionSnapshot || total == 0 ? 0 : Float(completed) / Float(total)
        if !sessionActive {
            statusLabel.text = "Đã tạm dừng · tiến độ đã lưu"
        } else if automationEnabled {
            statusLabel.text = hasCurrentMissionSnapshot && total > 0
                ? "Đang tự động · \(total - completed) nhiệm vụ còn lại"
                : "Đang chạy · chờ danh sách nhiệm vụ Lazada"
        } else {
            statusLabel.text = "Đang quan sát Lazada · chờ bấm Bắt đầu"
        }
        refreshLog()
    }

    private func refreshLog() {
        if domCaptureModeEnabled {
            logView.text = domCaptureRecords.map { record in
                let data = (try? JSONSerialization.data(withJSONObject: record, options: [.prettyPrinted, .sortedKeys])) ?? Data()
                return String(data: data, encoding: .utf8) ?? "{\"event\":\"serialization_error\"}"
            }.joined(separator: "\n\n")
        } else {
            logView.text = logs.joined(separator: "\n")
        }
        if !logView.text.isEmpty {
            logView.scrollRangeToVisible(NSRange(location: max(0, logView.text.count - 1), length: 1))
        }
    }

    private func saveObservedTasks() {
        saveState()
        refresh()
    }

    @objc private func startTapped() {
        guard !domCaptureModeEnabled, !automationEnabled else { return }
        sessionActive = true
        automationEnabled = true
        attemptedTaskIndices.removeAll()
        claimRetryBlockedTitles.removeAll()
        taskLookupFailures.removeAll()
        lastClaimScanSignature = nil
        lastBottomScanSignature = nil
        bottomScanCount = 0
        lastMissionScrollSignature = nil
        automationScanCursor = 0
        resetAutomationPosition()
        missionEntryNotBefore = Date().addingTimeInterval(2)
        lastCheckInTapURL = nil
        checkInTapStartedAt = nil
        lastAutomationLogIndex = nil
        didLogObserverDiagnostics = false
        appendLog("BẮT ĐẦU · Tự động xử lý nhiệm vụ Lazada")
        startObserver()
        refresh()
    }

    @objc private func stopTapped() {
        sessionActive = false
        automationEnabled = false
        stopObserver()
        resetAutomationPosition()
        appendLog("Đã tạm dừng tự động; tiến độ đã xác nhận được giữ lại")
        refresh()
    }

    private func resetAutomationPosition() {
        automationPhase = .selecting
        automationTaskIndex = nil
        automationStartedAt = nil
        nativeAutomationScrollView = nil
    }

    private func startObserver() {
        stopObserver()
        guard !domCaptureModeEnabled else { return }
        let timer = DispatchSource.makeTimerSource(queue: .main)
        timer.schedule(deadline: .now(), repeating: 2.0, leeway: .milliseconds(250))
        timer.setEventHandler { [weak self] in self?.observeVisibleTasks() }
        observerTimer = timer
        timer.resume()
    }

    private func stopObserver() {
        observerTimer?.setEventHandler {}
        observerTimer?.cancel()
        observerTimer = nil
    }

    private func observeVisibleTasks() {
        guard sessionActive, !domCaptureModeEnabled else { return }
        guard let root = visibleAppRoot() else {
            if !didLogObserverDiagnostics {
                didLogObserverDiagnostics = true
                appendLog("Chẩn đoán: không tìm thấy cửa sổ app đang hiển thị")
            }
            return
        }

        let bundleID = Bundle.main.bundleIdentifier ?? "unknown"
        let isLazadaProcess = bundleID.lowercased().contains("lazada")
        let webViews = findWebViews(in: root)
        let lazadaWebView = webViews.first {
            $0.window != nil && !$0.isHidden && $0.alpha > 0.01 &&
            ($0.url?.host?.lowercased().contains("lazada") == true)
        }
        let pageURL = lazadaWebView.flatMap { sanitizedPageURL($0.url) }
        let isLazadaTarget = isLazadaProcess || lazadaWebView != nil

        var lines: [String] = []
        if isLazadaProcess {
            let snapshot = nativeVisibleLines(in: root)
            lines = snapshot.lines
        }

        if !didLogObserverDiagnostics {
            didLogObserverDiagnostics = true
        }

        // Không đọc nội dung app khác: Cào xu chỉ hoạt động trong tiến trình Lazada
        // hoặc WebView đang mở host Lazada. Sale Shopee không bị quét ở đây.
        guard isLazadaTarget else { return }

        guard let webView = lazadaWebView else {
            processObservedLines(lines, pageURL: pageURL)
            if isLazadaProcess {
                // Không đưa dump giao diện native vào log người dùng.
                driveNativeAutomation(in: root)
            }
            return
        }

        let script = """
        (function() {
          const normTap = s => (s || '').replace(/\\s+/g, ' ').trim().normalize('NFC').toLocaleLowerCase();
          if (!window.__tpiManualTargetTapListener) {
            window.__tpiManualTargetTapListener = true;
            window.__tpiManualTargetTaps = [];
            document.addEventListener('click', event => {
              if (!event.isTrusted || Date.now() < (window.__tpiAutoTouchUntil || 0)) return;
              const path = event.composedPath ? event.composedPath() : [event.target];
              const elements = path.filter(node => node instanceof Element);
              const matches = [];
              for (const element of elements) {
                const label = normTap(element.innerText || element.textContent ||
                  element.getAttribute('aria-label') || element.getAttribute('title'));
                const kind = /^điểm danh(?:\\s+ngay)?$/.test(label) ? 'Điểm danh' :
                  /^nhận(?:\\s+xu)?$/.test(label) ? 'Nhận xu' : '';
                if (kind) matches.push({element, label, kind});
              }
              if (!matches.length) return;
              matches.sort((a, b) => a.label.length - b.label.length);
              const {element, label, kind} = matches[0];
              const describe = node => {
                const cls = typeof node.className === 'string' ? node.className.trim().replace(/\\s+/g, '.').slice(0, 140) : '';
                return node.tagName.toLowerCase() + (node.id ? '#' + node.id : '') + (cls ? '.' + cls : '');
              };
              const chain = [];
              for (let node = element, depth = 0; node && depth < 5; node = node.parentElement, depth++) {
                chain.push(describe(node));
              }
              window.__tpiManualTargetTaps.push({
                kind, label, tag: element.tagName.toLowerCase(),
                className: typeof element.className === 'string' ? element.className.slice(0, 180) : '',
                id: element.id || '', href: element.getAttribute('href') || '',
                chain: chain.join(' > '),
                html: (element.outerHTML || '').replace(/\\s+/g, ' ').slice(0, 500)
              });
              if (window.__tpiManualTargetTaps.length > 8) window.__tpiManualTargetTaps.shift();
            }, true);
          }
          const manualTargetTaps = (window.__tpiManualTargetTaps || []).splice(0, 8);
          const visible = e => {
            const r = e.getBoundingClientRect(), s = getComputedStyle(e);
            return r.width > 0 && r.height > 0 &&
              r.bottom > 0 && r.right > 0 &&
              r.top < window.innerHeight && r.left < window.innerWidth &&
              s.display !== 'none' && s.visibility !== 'hidden';
          };
          const missionCards = Array.from(document.querySelectorAll('.mission-item-center'))
            .filter(e => {
              const r = e.getBoundingClientRect(), s = getComputedStyle(e);
              return r.width > 0 && r.height > 0 && s.display !== 'none' &&
                s.visibility !== 'hidden' && !e.parentElement?.closest('.mission-item-center');
            });
          const missionTitle = card => {
            const raw = (card.innerText || card.textContent || '').replace(/\\s+/g, ' ').trim();
            return raw.replace(/\\b\\d+\\s*\\/\\s*\\d+\\b[\\s\\S]*$/, '')
              .replace(/\\b(làm ngay|thực hiện|đi ngay|xem ngay|bắt đầu|tham gia|tìm kiếm)\\b/gi, ' ')
              .replace(/\\s+/g, ' ').trim();
          };
          const missionTitles = missionCards.map(missionTitle)
            .filter(t => t.length >= 12 && t.length <= 140);
          const visibleMissionTitles = missionCards.filter(visible).map(missionTitle)
            .filter(t => t.length >= 12 && t.length <= 140);
          const compact = s => (s || '').replace(/\\s+/g, ' ').trim().slice(0, 100);
          const missionActions = missionCards.map(card => {
            const title = missionTitle(card);
            if (!title) return null;
            let container = card;
            for (let depth = 0; depth < 4 && container.parentElement; depth++) {
              const parent = container.parentElement;
              if (parent.querySelectorAll('.mission-item-center').length > 1) break;
              container = parent;
            }
            const controls = Array.from(container.querySelectorAll('.mission-item-btn-claim,.mission-item-btn-go,.mission-item-btn,a,button,[role="button"],[tabindex],[onclick]'))
              .filter(e => visible(e) && !e.contains(card) && !card.contains(e))
              .map(e => {
                const tag = e.tagName.toLowerCase();
                const cls = typeof e.className === 'string' ? e.className.split(/\\s+/).slice(0, 3).join('.') : '';
                const text = compact(e.innerText || e.textContent || e.getAttribute('aria-label') || e.getAttribute('title'));
                const href = e.getAttribute('href') || e.closest('a')?.getAttribute('href') || '';
                return [tag, cls, text, href ? 'href=' + href.slice(0, 100) : ''].filter(Boolean).join(':');
              }).filter(Boolean).slice(0, 5);
            return {title:title, controls:controls};
          }).filter(Boolean);
          const missionScroll = (() => {
            const first = missionCards[0];
            if (!first) return {found:false,top:0,max:0,reason:'no_cards'};
            const candidates = [];
            for (let node=first.parentElement; node && node!==document.body; node=node.parentElement) {
              const count=missionCards.filter(card=>node.contains(card)).length;
              const style=getComputedStyle(node), max=Math.max(0,node.scrollHeight-node.clientHeight);
              if(count>=2&&max>40&&/(auto|scroll|overlay)/.test(style.overflowY)) candidates.push({node,count,max});
            }
            const target=candidates[0];
            if(target)return {found:true,top:Math.round(target.node.scrollTop),max:Math.round(target.max),
              clientHeight:Math.round(target.node.clientHeight),scrollHeight:Math.round(target.node.scrollHeight),
              cardCount:target.count,target:target.node.tagName.toLowerCase()+(target.node.id?'#'+target.node.id:'')};
            const root=document.scrollingElement||document.documentElement, checkIn=document.querySelector('#lazcoins-check-in-button');
            const checkInVisible=!!(checkIn&&visible(checkIn)), rootMax=Math.max(0,root.scrollHeight-root.clientHeight);
            if(!checkInVisible&&rootMax>40)return {found:true,top:Math.round(root.scrollTop),max:Math.round(rootMax),
              clientHeight:Math.round(root.clientHeight),scrollHeight:Math.round(root.scrollHeight),cardCount:missionCards.length,target:'document'};
            return {found:false,top:Math.round(root.scrollTop),max:Math.round(rootMax),
              checkInVisible:checkInVisible,reason:'no_nested_mission_scroller'};
          })();
          const bodyLines = (document.body ? document.body.innerText : '').split(/\\n+/);
          const leafLines = Array.from(document.querySelectorAll('body *'))
            .filter(e => e.children.length === 0 && visible(e))
            .map(e => (e.innerText || e.textContent || '').trim());
          const interactive = Array.from(document.querySelectorAll('input,textarea,button,a,[role="button"],[contenteditable="true"]'))
            .filter(visible).slice(0, 45).map(e => {
              const tag = e.tagName.toLowerCase();
              const cls = typeof e.className === 'string' ? e.className.split(/\\s+/).slice(0, 3).join('.') : '';
              const text = compact(e.innerText || e.textContent);
              const label = compact(e.getAttribute('aria-label') || e.getAttribute('title'));
              const placeholder = compact(e.getAttribute('placeholder'));
              return [tag, cls, text, label, placeholder].filter(Boolean).join(' | ');
            }).filter(Boolean);
          const productCards = Array.from(document.querySelectorAll('[class*="product"],[class*="goods"],[class*="item-card"]'))
            .filter(e => visible(e) && !e.parentElement?.closest('[class*="product"],[class*="goods"],[class*="item-card"]'))
            .map(e => compact(e.innerText || e.textContent))
            .filter(t => t.length >= 8 && t.length <= 180).slice(0, 12);
          const imageLinks = Array.from(document.querySelectorAll('a[href]'))
            .filter(e => visible(e) && !!e.querySelector('img'))
            .map(e => {
              const r = e.getBoundingClientRect();
              return {text:compact(e.innerText || e.textContent).slice(0,100),href:(e.href || '').slice(0,180),
                className:typeof e.className === 'string' ? e.className.slice(0,100) : '',
                images:e.querySelectorAll('img').length,width:Math.round(r.width),height:Math.round(r.height)};
            })
            .filter(e => e.text.length >= 8 && e.href && e.width > 40 && e.height > 40)
            .slice(0,12);
          const productCandidates = imageLinks.filter(e => /(?:₫|đã bán|\\d+[.,]?\\d*\\s*đ)/i.test(e.text)).slice(0,10);
          const headings = Array.from(document.querySelectorAll('h1,h2,h3,[role="heading"]'))
            .filter(visible).map(e => compact(e.innerText || e.textContent)).filter(Boolean).slice(0, 8);
          const missionEntryPoint = (() => {
            const labels = Array.from(document.querySelectorAll('body *')).filter(e => {
              if (!visible(e)) return false;
              const label = normTap(e.innerText || e.textContent ||
                e.getAttribute('aria-label') || e.getAttribute('title'));
              return label === 'kiếm thêm' || label === 'kiếm thêm xu';
            });
            const targets = [];
            for (const node of labels) {
              let target = null;
              for (let current = node, depth = 0; current && depth < 7; current = current.parentElement, depth++) {
                if (current.matches('a[href],button,[role="button"],[onclick],[tabindex],[class*="button"],[class*="-btn"]')) {
                  target = current;
                  break;
                }
              }
              if (target && !targets.includes(target)) targets.push(target);
            }
            if (targets.length !== 1) return {count: targets.length, labels: labels.length};
            const target = targets[0];
            const link = target.matches('a[href]') ? target : target.closest('a[href]');
            return {
              count: 1,
              label: normTap(target.innerText || target.textContent).slice(0, 50),
              tag: target.tagName.toLowerCase(),
              className: typeof target.className === 'string' ? target.className.slice(0, 140) : '',
              href: link ? link.href : ''
            };
          })();
          return {
            manualTargetTaps: manualTargetTaps,
            pageTitle: compact(document.title),
            headings: headings,
            interactive: interactive,
            missionActions: missionActions,
            productCards: productCards,
            imageLinks: imageLinks,
            productCandidates: productCandidates,
            lines: bodyLines.concat(leafLines)
              .map(t => t.trim())
              .filter(t => t.length > 1 && t.length < 180)
              .slice(0, 700),
            missionTitles: missionTitles,
            visibleMissionTitles: visibleMissionTitles,
            missionCardCount: missionCards.length,
            missionScroll: missionScroll,
            checkInEntryPoint: (() => {
              const all = Array.from(document.querySelectorAll('#lazcoins-check-in-button'));
              const matches = all.filter(visible);
              if (matches.length !== 1) return {
                count: matches.length,
                totalCount: all.length,
                reason: matches.length > 1 ? 'multiple_visible' : (all.length ? 'present_but_hidden' : 'selector_absent')
              };
              const button = matches[0], r = button.getBoundingClientRect();
              const x = r.left + r.width / 2, y = r.top + r.height / 2;
              const hit = document.elementFromPoint(x, y);
              return {count: 1, totalCount: all.length, x: x, y: y,
                tag: button.tagName.toLowerCase(), hitTag: hit ? hit.tagName.toLowerCase() : ''};
            })(),
            hasCheckInCard: (() => {
              const bodyText = document.body ? document.body.innerText : '';
              return (document.querySelector('#lazcoins-check-in-button') && visible(document.querySelector('#lazcoins-check-in-button'))) || Array.from(document.querySelectorAll('.lazcoins-checkin-card')).some(visible) ||
                (/điểm danh/i.test(bodyText) && /nhận xu/i.test(bodyText));
            })(),
            voucherPopup: (() => {
              const heading = Array.from(document.querySelectorAll('body *'))
                .filter(visible)
                .filter(e => {
                  const t = normTap(e.innerText || e.textContent);
                  return t === 'exclusive voucher' || (t.includes('exclusive voucher') && t.length < 100);
                })
                .sort((a,b) => (a.innerText || a.textContent || '').length - (b.innerText || b.textContent || '').length)[0];
              if (!heading) return {status:'none'};
              let root = heading.parentElement || heading;
              for (let depth = 0; depth < 8 && root.parentElement; depth++) {
                const marker = (root.getAttribute('role') || '').toLowerCase() === 'dialog' ||
                  root.getAttribute('aria-modal') === 'true' ||
                  /modal|popup|voucher|overlay/i.test(String(root.className || '') + ' ' + (root.id || ''));
                if (marker) break;
                root = root.parentElement;
              }
              const controls = Array.from(root.querySelectorAll(
                'button,[role="button"],[aria-label],[title],[onclick],a,[class*="close"],[class*="dismiss"],[id*="close"],[id*="dismiss"]'
              )).filter(visible);
              const closes = controls.filter(e => {
                const label = normTap(e.innerText || e.textContent || e.getAttribute('aria-label') || e.getAttribute('title'));
                const marker = String(e.className || '') + ' ' + (e.id || '');
                return /^(x|×|✕|✖|close|dismiss|đóng|đóng lại)$/.test(label) ||
                  /close|dismiss/i.test(marker);
              }).map(e => {
                const r = e.getBoundingClientRect();
                return {x:r.left+r.width/2,y:r.top+r.height/2,area:r.width*r.height};
              }).filter(p => p.x >= 0 && p.y >= 0 && p.x <= innerWidth && p.y <= innerHeight)
                .sort((a,b) => a.area - b.area);
              const unique = [];
              for (const point of closes) {
                if (!unique.some(p => Math.abs(p.x-point.x) < 4 && Math.abs(p.y-point.y) < 4)) unique.push(point);
              }
              if (unique.length !== 1) return {status:unique.length ? 'ambiguous_close' : 'close_not_found'};
              return {status:'ready',x:unique[0].x,y:unique[0].y,signature:'exclusive-voucher'};
            })(),
            hasMissionsPage: Array.from(document.querySelectorAll('.mission-item-center')).some(visible),
            hasOpenMissionsControl: missionEntryPoint.count === 1,
            missionEntryPoint: missionEntryPoint,
          };
        })();
        """
        webView.evaluateJavaScript(script) { [weak self] result, _ in
            guard let self, self.sessionActive else { return }
            var hasMissionsPage = false
            if let payload = result as? [String: Any] {
                if self.handleVoucherPopupIfNeeded(in: webView, payload: payload) { return }
                let manualTaps = payload["manualTargetTaps"] as? [[String: Any]] ?? []
                for tap in manualTaps {
                    let kind = tap["kind"] as? String ?? "Nút mục tiêu"
                    let label = tap["label"] as? String ?? ""
                    self.appendLog("THAO TÁC THỦ CÔNG · \(kind)\(label.isEmpty ? "" : ": " + label)")
                }
                if let webLines = payload["lines"] as? [String] {
                    lines.append(contentsOf: webLines)
                }
                self.visibleWebMissionTitles = payload["visibleMissionTitles"] as? [String] ?? []
                let hasCheckInCard = payload["hasCheckInCard"] as? Bool ?? false
                hasMissionsPage = payload["hasMissionsPage"] as? Bool ?? false
                if hasMissionsPage, let scroll = payload["missionScroll"] as? [String: Any] {
                    let found = scroll["found"] as? Bool ?? false
                    let top = scroll["top"] as? Int ?? 0
                    let max = scroll["max"] as? Int ?? 0
                    let target = scroll["target"] as? String ?? "chưa xác định"
                    let signature = "\(found)|\(top)|\(max)|\(target)"
                    if signature != self.lastMissionScrollSignature {
                        self.lastMissionScrollSignature = signature
                    }
                }
                let hasOpenMissionsControl = payload["hasOpenMissionsControl"] as? Bool ?? false
                let activeTaskName = self.automationTaskIndex.flatMap { self.taskNames.indices.contains($0) ? self.taskNames[$0] : nil }
                let activeTaskKind = self.automationTaskIndex.flatMap { self.taskNames.indices.contains($0) ? self.missionKind(for: self.taskNames[$0]) : nil }
                let diagnosticParts: [String]
                if hasMissionsPage {
                    diagnosticParts = [
                        "Danh sách nhiệm vụ: \(payload["missionCardCount"] as? Int ?? 0) thẻ · \((payload["missionTitles"] as? [String] ?? []).count) nhiệm vụ"
                    ]
                } else if activeTaskName != nil {
                    let relevantPageLines = (payload["lines"] as? [String] ?? []).filter { line in
                        let value = line.lowercased()
                        return value.contains("tìm") || value.contains("search") || value.contains("sản phẩm") ||
                            value.contains("xem") || value.contains("video") || value.contains("giây") ||
                            value.contains("nhận xu") || value.contains("làm ngay") || value.contains("tiếp tục")
                    }.prefix(18).joined(separator: " | ")
                    diagnosticParts = [
                        "activeTask=\(activeTaskName ?? "none") kind=\(activeTaskKind ?? "none")",
                        "page=\(payload["pageTitle"] as? String ?? "")",
                        "headings=\((payload["headings"] as? [String] ?? []).joined(separator: " | "))",
                        "controls=\((payload["interactive"] as? [String] ?? []).prefix(18).joined(separator: " || "))",
                        "missionActions=\(String(describing: (payload["missionActions"] as? [[String: Any]] ?? []).prefix(6)))",
                        "productCandidates=\(String(describing: (payload["productCandidates"] as? [[String: Any]] ?? []).prefix(8)))",
                        "imageLinks=\(String(describing: (payload["imageLinks"] as? [[String: Any]] ?? []).prefix(8)))",
                        "pageText=\(relevantPageLines)"
                    ]
                } else {
                    diagnosticParts = []
                }
                let diagnostic = diagnosticParts.joined(separator: " ## ")
                let diagnosticSignature = String(diagnostic.hashValue)
                if !diagnostic.isEmpty {
                    self.lastDOMDiagnosticSignature = diagnosticSignature
                    if let activeTaskName, !hasMissionsPage,
                       (!((payload["imageLinks"] as? [[String: Any]]) ?? []).isEmpty ||
                        !((payload["productCandidates"] as? [[String: Any]]) ?? []).isEmpty) {
                        let diagnosticKey = activeTaskName + "|" + (pageURL ?? "")
                        if self.loggedTaskPageDiagnosticKeys.insert(diagnosticKey).inserted {
                            self.appendLog("DOM NHIỆM VỤ · " + String(diagnostic.prefix(1300)))
                        }
                    }
                }
                self.captureLazadaPageURLs(
                    pageURL: pageURL,
                    navigationURL: webView.url?.absoluteString,
                    hasCheckInCard: hasCheckInCard,
                    hasMissionsPage: hasMissionsPage,
                    hasOpenMissionsControl: hasOpenMissionsControl
                )
                if hasMissionsPage {
                    self.syncMissionTasks(payload["missionTitles"] as? [String] ?? [])
                }
                self.tapCheckInIfNeeded(
                    in: webView,
                    pageURL: pageURL,
                    hasCheckInCard: hasCheckInCard,
                    entryPoint: payload["checkInEntryPoint"] as? [String: Any]
                )
                self.tapMissionEntryIfNeeded(
                    in: webView,
                    pageURL: pageURL,
                    hasMissionsPage: hasMissionsPage,
                    hasCheckInCard: hasCheckInCard,
                    hasOpenMissionsControl: hasOpenMissionsControl,
                    entryPoint: payload["missionEntryPoint"] as? [String: Any]
                )
            } else if let webLines = result as? [String] {
                lines.append(contentsOf: webLines)
                self.visibleWebMissionTitles = []
            }
            self.processObservedLines(
                lines,
                pageURL: pageURL,
                authoritativeMissionTitles: hasMissionsPage ? self.visibleWebMissionTitles : nil
            )
            self.driveAutomation(in: webView)
        }
    }

    private func abandonCurrentTaskAndContinue(_ reason: String) {
        guard let index = automationTaskIndex, taskNames.indices.contains(index) else {
            automationPhase = .selecting
            automationStartedAt = nil
            automationTaskIndex = nil
            lastAutomationLogIndex = nil
            appendLog(reason + " · tiếp tục quét danh sách")
            return
        }
        let name = taskNames[index]
        attemptedTaskIndices.insert(index)
        automationScanCursor = (index + 1) % max(1, taskNames.count)
        automationTaskIndex = nil
        automationStartedAt = nil
        automationEnteredTaskPage = false
        automationPhase = .selecting
        lastAutomationLogIndex = nil
        lastClaimScanSignature = nil
        recoveryNavigationAttempts = 0
        appendLog(reason + " · bỏ qua an toàn, không đánh dấu hoàn thành: " + name)
    }

    private func beginTaskRecovery(_ reason: String, in webView: WKWebView) {
        guard let pageURL = sanitizedPageURL(webView.url) else {
            abandonCurrentTaskAndContinue(reason + " · URL trang không hợp lệ")
            return
        }
        if pageURL == missionsPageURL {
            if recoveryNavigationAttempts == 0 {
                recoveryNavigationAttempts = 1
                automationStartedAt = Date()
                webView.reload()
                appendLog(reason + " · đang ở danh sách nhưng popup che nội dung; tải lại danh sách một lần")
            } else if let index = automationTaskIndex, taskNames.indices.contains(index) {
                abandonCurrentTaskAndContinue(reason + " · popup vẫn chặn tại danh sách")
            } else {
                appendLog(reason + " · popup vẫn chặn danh sách sau lần tải lại; không chạm ngẫu nhiên")
            }
            return
        }
        if automationTaskIndex == nil {
            recoveryNavigationAttempts = 0
            if webView.canGoBack {
                webView.goBack()
                appendLog(reason + " · không có nhiệm vụ đang chạy; gọi Back về danh sách")
            } else if let listURL = missionsPageURL.flatMap(URL.init(string:)),
                      sanitizedPageURL(listURL) != nil {
                webView.load(URLRequest(url: listURL))
                appendLog(reason + " · không có Back; tải URL danh sách đã xác nhận")
            } else {
                appendLog(reason + " · thiếu Back và URL danh sách; không thể điều hướng tự động")
            }
            return
        }
        if let index = automationTaskIndex { attemptedTaskIndices.insert(index) }
        automationPhase = .returning
        automationStartedAt = Date()
        automationEnteredTaskPage = true
        lastAutomationLogIndex = -10
        recoveryNavigationAttempts = 0
        appendLog(reason + " · tự quay về danh sách nhiệm vụ")
    }

    private func handleVoucherPopupIfNeeded(in webView: WKWebView, payload: [String: Any]) -> Bool {
        guard let popup = payload["voucherPopup"] as? [String: Any],
              let status = popup["status"] as? String else { return false }
        if status == "none" {
            lastVoucherPopupAttemptAt = nil
            lastVoucherPopupLogSignature = nil
            return false
        }
        guard automationEnabled else { return true }
        let signature = "exclusive-voucher-\(status)"
        if status != "ready" {
            if lastVoucherPopupLogSignature != signature {
                lastVoucherPopupLogSignature = signature
                appendLog(status == "ambiguous_close"
                    ? "Popup: không xác định duy nhất nút X"
                    : "Popup: không tìm thấy nút X")
            }
            beginTaskRecovery("Popup không thể đóng an toàn", in: webView)
            return true
        }
        if let last = lastVoucherPopupAttemptAt, Date().timeIntervalSince(last) < 2.5 { return true }
        guard let x = popup["x"] as? Double, let y = popup["y"] as? Double,
              let window = webView.window,
              let hidWindow = TPIOSAutoClickEngine.appWindow(),
              hidWindow === window,
              TPIOSAutoClickEngine.backendAvailable() else {
            if lastVoucherPopupLogSignature != signature + "-hid" {
                lastVoucherPopupLogSignature = signature + "-hid"
                appendLog("Popup Exclusive Voucher: HID/WebView chưa sẵn sàng; chưa chạm nút X")
            }
            return true
        }
        let webPoint = CGPoint(x: x, y: y)
        guard webView.bounds.insetBy(dx: 1, dy: 1).contains(webPoint) else {
            appendLog("Popup Exclusive Voucher: nút X nằm ngoài WebView; chưa chạm")
            return true
        }
        let windowPoint = webView.convert(webPoint, to: window)
        guard window.bounds.insetBy(dx: 1, dy: 1).contains(windowPoint) else { return true }
        lastVoucherPopupAttemptAt = Date()
        webView.evaluateJavaScript("window.__tpiAutoTouchUntil = Date.now() + 1500")
        guard TPIOSAutoClickEngine.shared.dispatchTouch(at: windowPoint, down: true) else {
            appendLog("Popup Exclusive Voucher: HID DOWN lỗi; chưa đóng được")
            return true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { [weak self] in
            let released = TPIOSAutoClickEngine.shared.dispatchTouch(at: windowPoint, down: false)
            guard let self else { return }
            guard released else {
                self.appendLog("Popup Exclusive Voucher: HID UP lỗi; tạm dừng automation")
                self.automationEnabled = false
                self.refresh()
                return
            }
            self.appendLog("Popup Exclusive Voucher: đã chạm vị trí X; đang chờ xác nhận popup biến mất")
        }
        return true
    }

    private func supportsTimedVisitHandler(for taskName: String) -> Bool {
        let kind = missionKind(for: taskName)
        // Product missions require distinct product-detail visits; never route them
        // through the generic timed-scroll handler without verified page evidence.
        return kind == "scroll" || kind == "video"
    }

    private func captureLazadaPageURLs(pageURL: String?, navigationURL: String?, hasCheckInCard: Bool,
                                        hasMissionsPage: Bool, hasOpenMissionsControl: Bool) {
        guard let pageURL else { return }
        var changed = false

        if hasCheckInCard, checkInPageURL != pageURL {
            checkInPageURL = pageURL
            lastCheckInTapURL = nil
            checkInTapStartedAt = nil
            lastMissionEntryTapURL = nil
            missionEntryTapStartedAt = nil
            missionEntryTapAttempts = 0
            missionEntryTapFailureLogged = false
            changed = true
            // URL được lưu nội bộ.
        }

        if hasMissionsPage {
            if missionsPageURL != pageURL {
                missionsPageURL = pageURL
                changed = true
                lastMissionEntryPromptURL = nil
            }
            if let navigation = validatedLazadaNavigationURL(navigationURL)?.absoluteString,
               missionsPageNavigationURL != navigation {
                missionsPageNavigationURL = navigation
                changed = true
            }
            // Chỉ lưu URL đầy đủ khi DOM đã xác nhận có thẻ nhiệm vụ.
        } else if hasOpenMissionsControl, missionsPageURL == nil,
                  lastMissionEntryPromptURL != pageURL {
            lastMissionEntryPromptURL = pageURL
            // Chờ danh sách tải, không ghi trạng thái lặp.
        }

        if hasMissionsPage {
            lastMissionEntryTapURL = nil
            missionEntryTapStartedAt = nil
            missionEntryTapAttempts = 0
            missionEntryTapFailureLogged = false
        }
        if changed { saveState() }
    }

    private func tapCheckInIfNeeded(in webView: WKWebView, pageURL: String?,
                                    hasCheckInCard: Bool, entryPoint: [String: Any]?) {
        guard sessionActive, automationEnabled, hasCheckInCard,
              let pageURL, pageURL == checkInPageURL,
              lastCheckInTapURL != pageURL else { return }
        guard let entryPoint else {
            if lastMissionEntryPromptURL != pageURL {
                lastMissionEntryPromptURL = pageURL
                appendLog("Điểm danh: không nhận được dữ liệu DOM của selector; chưa tự chạm")
            }
            return
        }
        guard (entryPoint["count"] as? Int) == 1,
              let x = entryPoint["x"] as? Double,
              let y = entryPoint["y"] as? Double else {
            if lastMissionEntryPromptURL != pageURL {
                lastMissionEntryPromptURL = pageURL
                let reason = entryPoint["reason"] as? String ?? "unknown"
                let total = entryPoint["totalCount"] as? Int ?? 0
                let visibleCount = entryPoint["count"] as? Int ?? 0
                if reason == "multiple_visible" {
                    appendLog("Điểm danh: selector có \(visibleCount) nút đang hiển thị; chưa tự chạm")
                } else if reason == "present_but_hidden" {
                    appendLog("Điểm danh: selector có \(total) phần tử nhưng đều đang ẩn; chưa tự chạm")
                } else {
                    appendLog("Điểm danh: không có phần tử #lazcoins-check-in-button trong DOM hiện tại; chưa tự chạm")
                }
            }
            return
        }
        guard let window = webView.window,
              let hidWindow = TPIOSAutoClickEngine.appWindow(),
              hidWindow === window,
              TPIOSAutoClickEngine.backendAvailable() else {
            appendLog("Điểm danh: WebView/HID chưa sẵn sàng hoặc không cùng cửa sổ; chưa chạm")
            return
        }
        let webPoint = CGPoint(x: x, y: y)
        guard webView.bounds.insetBy(dx: 1, dy: 1).contains(webPoint) else {
            appendLog("Điểm danh: tọa độ #lazcoins-check-in-button nằm ngoài WebView")
            return
        }
        let windowPoint = webView.convert(webPoint, to: window)
        guard window.bounds.insetBy(dx: 1, dy: 1).contains(windowPoint) else {
            appendLog("Điểm danh: tọa độ sau convert nằm ngoài cửa sổ; chưa chạm")
            return
        }
        lastCheckInTapURL = pageURL
        checkInTapStartedAt = Date()
        webView.evaluateJavaScript("window.__tpiAutoTouchUntil = Date.now() + 1500")
        guard TPIOSAutoClickEngine.shared.dispatchTouch(at: windowPoint, down: true) else {
            lastCheckInTapURL = nil
            checkInTapStartedAt = nil
            appendLog("Điểm danh: HID DOWN lỗi · " + TPIOSAutoClickEngine.lastDiagnostic())
            return
        }
        appendLog("Điểm danh: đã chạm HID #lazcoins-check-in-button")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { [weak self] in
            let released = TPIOSAutoClickEngine.shared.dispatchTouch(at: windowPoint, down: false)
            guard let self else { return }
            guard released else {
                self.lastCheckInTapURL = nil
                self.checkInTapStartedAt = nil
                self.appendLog("Điểm danh: HID UP lỗi · " + TPIOSAutoClickEngine.lastDiagnostic() + "; tạm dừng tự động")
                self.automationEnabled = false
                self.automationPhase = .selecting
                return
            }
            self.appendLog("Điểm danh: đã gửi HID UP; chờ Lazada cập nhật")
        }
    }

    private func tapMissionEntryIfNeeded(in webView: WKWebView, pageURL: String?,
                                         hasMissionsPage: Bool, hasCheckInCard: Bool,
                                         hasOpenMissionsControl: Bool, entryPoint: [String: Any]?) {
        guard sessionActive, automationEnabled, !hasMissionsPage,
              let pageURL, pageURL == checkInPageURL,
              hasCheckInCard else { return }

        if let notBefore = missionEntryNotBefore {
            guard Date() >= notBefore else { return }
            missionEntryNotBefore = nil
            appendLog("Kiếm thêm: đã chờ 2 giây; bắt đầu mở danh sách")
        }

        if lastMissionEntryTapURL == pageURL {
            let elapsed = missionEntryTapStartedAt.map { Date().timeIntervalSince($0) } ?? 0
            guard elapsed >= 20 else { return }
            guard missionEntryTapAttempts < 3 else {
                if !missionEntryTapFailureLogged {
                    missionEntryTapFailureLogged = true
                    appendLog("Kiếm thêm: chưa xác nhận được danh sách sau 3 lần mở; dừng thử")
                }
                return
            }
            appendLog("Kiếm thêm: lần mở trước chưa thành công; thử lại lần \(missionEntryTapAttempts + 1)/3")
        } else {
            missionEntryTapAttempts = 0
            missionEntryTapFailureLogged = false
        }

        // URL danh sách chỉ được thử một lần trong mỗi lần mở trang Điểm danh.
        // Nếu route cũ không tái tạo được DOM nhiệm vụ, chuyển sang control hiện tại
        // thay vì tải lặp cùng một URL SPA đã lỗi thời.
        let mayUseSavedMissionURL = missionEntryTapAttempts == 0
        if mayUseSavedMissionURL,
           let listURL = validatedLazadaNavigationURL(missionsPageNavigationURL),
           validatedLazadaNavigationURL(webView.url?.absoluteString)?.absoluteString != listURL.absoluteString {
            lastMissionEntryTapURL = pageURL
            missionEntryTapStartedAt = Date()
            missionEntryTapAttempts += 1
            appendLog("Kiếm thêm: thử URL danh sách đã xác nhận một lần")
            webView.load(URLRequest(url: listURL))
            return
        }

        if mayUseSavedMissionURL,
           let listURL = missionsPageURL.flatMap(URL.init(string:)),
           sanitizedPageURL(listURL) != nil, sanitizedPageURL(listURL) != pageURL {
            lastMissionEntryTapURL = pageURL
            missionEntryTapStartedAt = Date()
            missionEntryTapAttempts += 1
            appendLog("Kiếm thêm: thử URL danh sách cũ đã xác nhận một lần")
            webView.load(URLRequest(url: listURL))
            return
        }

        guard hasOpenMissionsControl, let entryPoint,
              (entryPoint["count"] as? Int) == 1 else {
            if lastMissionEntryPromptURL != pageURL {
                lastMissionEntryPromptURL = pageURL
                let count = entryPoint?["count"] as? Int ?? 0
                appendLog("Kiếm thêm: không tìm thấy duy nhất nút có nhãn Kiếm thêm (khớp=\(count)); không click div chung")
            }
            return
        }

        if let href = entryPoint["href"] as? String, !href.isEmpty,
           let baseURL = webView.url,
           let destination = URL(string: href, relativeTo: baseURL)?.absoluteURL,
           let safeDestination = validatedLazadaNavigationURL(destination.absoluteString) {
            lastMissionEntryTapURL = pageURL
            missionEntryTapStartedAt = Date()
            missionEntryTapAttempts += 1
            appendLog("Kiếm thêm: điều hướng theo liên kết nút đã xác minh")
            webView.load(URLRequest(url: safeDestination))
            return
        }

        let script = """
        (() => {
          const norm = s => (s || '').replace(/\\s+/g,' ').trim().normalize('NFC').toLocaleLowerCase();
          const visible = e => {
            const r=e.getBoundingClientRect(),s=getComputedStyle(e);
            return r.width>0&&r.height>0&&r.bottom>0&&r.right>0&&r.top<innerHeight&&r.left<innerWidth&&s.display!=='none'&&s.visibility!=='hidden';
          };
          const labels=Array.from(document.querySelectorAll('body *')).filter(e=>{
            if(!visible(e))return false;
            const t=norm(e.innerText||e.textContent||e.getAttribute('aria-label')||e.getAttribute('title'));
            return t==='kiếm thêm'||t==='kiếm thêm xu';
          });
          const targets=[];
          for(const node of labels){
            for(let e=node,depth=0;e&&depth<7;e=e.parentElement,depth++){
              if(e.matches('a[href],button,[role="button"],[onclick],[tabindex],[class*="button"],[class*="-btn"]')){
                if(!targets.includes(e))targets.push(e);
                break;
              }
            }
          }
          if(targets.length!==1)return {ready:false,count:targets.length};
          const target=targets[0], rect=target.getBoundingClientRect();
          const points=[0.90,0.82,0.72,0.62].map(f=>({x:rect.left+rect.width*f,y:rect.top+rect.height/2}));
          for(const point of points){
            if(point.x<0||point.y<0||point.x>=innerWidth||point.y>=innerHeight)continue;
            const hit=document.elementFromPoint(point.x,point.y);
            if(hit&&(hit===target||target.contains(hit))){
              return {ready:true,count:1,target:target.tagName.toLowerCase(),
                x:point.x,y:point.y,hit:hit.tagName.toLowerCase()};
            }
          }
          return {ready:false,count:1,reason:'no_hit_inside_target',target:target.tagName.toLowerCase()};
        })();
        """

        lastMissionEntryTapURL = pageURL
        missionEntryTapStartedAt = Date()
        missionEntryTapAttempts += 1
        webView.evaluateJavaScript(script) { [weak self] result, error in
            guard let self, self.sessionActive, self.automationEnabled else { return }
            let payload = result as? [String: Any] ?? [:]
            guard payload["ready"] as? Bool == true,
                  let x = payload["x"] as? Double,
                  let y = payload["y"] as? Double,
                  let window = webView.window,
                  let hidWindow = TPIOSAutoClickEngine.appWindow(),
                  hidWindow === window,
                  TPIOSAutoClickEngine.backendAvailable() else {
                let reason = payload["reason"] as? String
                    ?? error?.localizedDescription
                    ?? "không có điểm chạm hợp lệ hoặc HID chưa sẵn sàng"
                self.appendLog("Kiếm thêm: chưa thể gửi HID vào control thật (\(reason))")
                return
            }
            let webPoint = CGPoint(x: x, y: y)
            guard webView.bounds.insetBy(dx: 1, dy: 1).contains(webPoint) else {
                self.appendLog("Kiếm thêm: điểm chạm nằm ngoài WebView; chưa chạm")
                return
            }
            let windowPoint = webView.convert(webPoint, to: window)
            guard window.bounds.insetBy(dx: 1, dy: 1).contains(windowPoint) else {
                self.appendLog("Kiếm thêm: điểm chạm sau convert nằm ngoài cửa sổ; chưa chạm")
                return
            }
            webView.evaluateJavaScript("window.__tpiAutoTouchUntil = Date.now() + 1500")
            guard TPIOSAutoClickEngine.shared.dispatchTouch(at: windowPoint, down: true) else {
                self.appendLog("Kiếm thêm: HID DOWN lỗi · " + TPIOSAutoClickEngine.lastDiagnostic())
                return
            }
            let target = payload["target"] as? String ?? "control"
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { [weak self] in
                let released = TPIOSAutoClickEngine.shared.dispatchTouch(at: windowPoint, down: false)
                guard let self, self.sessionActive, self.automationEnabled, released else {
                    self?.automationEnabled = false
                    self?.appendLog("Kiếm thêm: HID UP lỗi; đã dừng để tránh kẹt touch")
                    return
                }
                self.appendLog("Kiếm thêm: đã gửi HID UP vào control (\(target)); chờ DOM xác nhận .mission-item-center")
            }
        }
    }

    private func missionKind(for raw: String) -> String {
        let text = raw.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current).lowercased()
        if text.contains("tim '") || text.contains("tim kiem") || text.contains("tim \"") { return "search" }
        if text.contains("choi ") || text.contains("vao game") || text.contains("tro choi") || text.contains("mini game") { return "game" }
        if text.contains("video") || text.contains("livestream") || text.contains("live stream") { return "video" }
        if text.contains("thong bao") { return "notification" }
        if text.contains("view any") || (text.contains("tim san pham") && text.contains("deals")) ||
           (text.contains("xem") && text.contains("san pham")) { return "product" }
        if text.contains("luot") || text.contains("ghe tham") || text.contains("visit") ||
           text.contains("xem trang") || text.contains("thu thach dang nhap") { return "scroll" }
        return "other"
    }

    private func syncMissionTasks(_ rawNames: [String]) {
        var names = collectedMissionNames
        var seen = Set(collectedMissionNames.map {
            normalizedTaskText($0).folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
        })
        for raw in rawNames {
            let name = normalizedTaskText(raw)
            guard isValidMissionCardTitle(name) else { continue }
            let key = name.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
            if seen.insert(key).inserted { names.append(name) }
        }

        let today = stateDayKey()
        if missionDayKey != today {
            missionDayKey = today
            names.removeAll()
            seen.removeAll()
            collectedMissionNames.removeAll()
            taskNames.removeAll()
            completedTasks.removeAll()
            taskDetails.removeAll()
            taskURLs.removeAll()
            attemptedTaskIndices.removeAll()
            claimRetryBlockedTitles.removeAll()
            taskLookupFailures.removeAll()
            missionsPageURL = nil
            missionsPageNavigationURL = nil
            lastMissionEntryTapURL = nil
            missionEntryTapStartedAt = nil
            missionEntryTapAttempts = 0
            missionEntryTapFailureLogged = false
            hasCurrentMissionSnapshot = false
            lastAutomationLogIndex = nil
            lastClaimScanSignature = nil
            lastBottomScanSignature = nil
            bottomScanCount = 0
            lastMissionScrollSignature = nil
            appendLog("Ngày mới: làm mới danh sách và trạng thái nhiệm vụ Lazada")
        }
        guard !names.isEmpty else { return }
        var old: [String: (Bool, String, String, Bool)] = [:]
        for (index, name) in taskNames.enumerated() {
            let key = normalizedTaskText(name).folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
            old[key] = (completedTasks.indices.contains(index) ? completedTasks[index] : false,
                        taskDetails.indices.contains(index) ? taskDetails[index] : "",
                        taskURLs.indices.contains(index) ? taskURLs[index] : "",
                        attemptedTaskIndices.contains(index))
        }
        let previousKeys = Set(taskNames.map {
            normalizedTaskText($0).folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
        })
        let changed = names != taskNames
        collectedMissionNames = names
        taskNames = names
        completedTasks = names.map { name in
            let key = normalizedTaskText(name).folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
            return old[key]?.0 ?? false
        }
        taskDetails = names.map { name in
            let key = normalizedTaskText(name).folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
            return old[key]?.1 ?? ""
        }
        taskURLs = names.map { name in
            let key = normalizedTaskText(name).folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
            return old[key]?.2 ?? ""
        }
        attemptedTaskIndices = Set(names.indices.filter { index in
            let key = normalizedTaskText(names[index]).folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
            return old[key]?.3 ?? false
        })
        hasCurrentMissionSnapshot = true
        if changed {
            automationScanCursor = 0
            lastAutomationLogIndex = nil
            lastClaimScanSignature = nil
            lastBottomScanSignature = nil
            bottomScanCount = 0
            lastMissionScrollSignature = nil
            resetAutomationPosition()
            let addedCount = names.filter {
                let key = normalizedTaskText($0).folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
                return !previousKeys.contains(key)
            }.count
            appendLog("ĐỒNG BỘ · \(names.count) nhiệm vụ · mới \(addedCount)")
            saveObservedTasks()
        } else {
            refresh()
        }
    }

    private func driveNativeAutomation(in root: UIView) {
        guard sessionActive, automationEnabled else { return }
        guard let window = root.window else { return }

        if automationTaskIndex == nil {
            let count = taskNames.count
            guard count > 0 else { return }
            let visibleText = normalizedTaskText(nativeText(in: root)).folding(
                options: [.caseInsensitive, .diacriticInsensitive], locale: .current
            )
            let next = taskNames.indices.first {
                let key = normalizedTaskText(taskNames[$0]).folding(
                    options: [.caseInsensitive, .diacriticInsensitive], locale: .current
                )
                return !completedTasks[$0] && !attemptedTaskIndices.contains($0) &&
                    key.count >= 12 && visibleText.contains(key)
            }
            guard let next else { return }
            automationTaskIndex = next
            let name = taskNames[next]
            automationDuration = min(180, max(5, secondsRequired(in: name + " " + taskDetails[next]) ?? 15))
            automationPhase = .selecting
        }

        guard let index = automationTaskIndex, taskNames.indices.contains(index) else {
            automationTaskIndex = nil
            automationPhase = .selecting
            return
        }
        let taskName = taskNames[index]

        switch automationPhase {
        case .selecting:
            let actionLabels = ["nhận xu", "nhận", "làm ngay", "thực hiện", "đi ngay", "xem ngay", "bắt đầu", "tham gia"]
            var matches: [(UIView, String)] = []
            func visit(_ view: UIView) {
                guard !view.isHidden, view.alpha > 0.01 else { return }
                let isActionControl = view is UIControl ||
                    view.accessibilityTraits.contains(.button) ||
                    !(view.gestureRecognizers ?? []).isEmpty
                if isActionControl {
                    let label = normalizedTaskText(nativeText(in: view))
                    if actionLabels.contains(where: { label.localizedCaseInsensitiveContains($0) }) {
                        var ancestor: UIView? = view
                        for _ in 0..<7 {
                            guard let card = ancestor else { break }
                            let cardText = nativeText(in: card)
                            if cardText.localizedCaseInsensitiveContains(taskName) {
                                if !matches.contains(where: { $0.0 === view }) {
                                    matches.append((view, cardText))
                                }
                                break
                            }
                            ancestor = card.superview
                        }
                    }
                }
                view.subviews.forEach(visit)
            }
            visit(root)

            guard matches.count == 1, let button = matches.first?.0,
                  button.window === window, button.bounds.width > 0, button.bounds.height > 0,
                  TPIOSAutoClickEngine.backendAvailable() else {
                if lastAutomationLogIndex != index {
                    lastAutomationLogIndex = index
                    appendLog("Native: chưa tìm thấy duy nhất nút hành động thuộc thẻ nhiệm vụ: \(taskName) · khớp=\(matches.count)")
                }
                return
            }

            let actionLabel = normalizedTaskText(nativeText(in: button)).lowercased()
            let isClaim = actionLabel == "nhận" || actionLabel == "nhận xu"
            guard isClaim || supportsTimedVisitHandler(for: taskName) else {
                attemptedTaskIndices.insert(index)
                automationScanCursor = (index + 1) % max(1, taskNames.count)
                automationTaskIndex = nil
                automationStartedAt = nil
                automationPhase = .selecting
                lastAutomationLogIndex = nil
                appendLog("Native: bỏ qua nhiệm vụ \(missionKind(for: taskName)) chưa có bộ xử lý riêng; tiếp tục tìm nhiệm vụ hỗ trợ")
                return
            }

            let point = button.convert(CGPoint(x: button.bounds.midX, y: button.bounds.midY), to: window)
            guard TPIOSAutoClickEngine.shared.dispatchTouch(at: point, down: true) else {
                appendLog("Native: HID không gửi được chạm DOWN: \(taskName)")
                return
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { [weak self] in
                guard let self else { _ = TPIOSAutoClickEngine.shared.dispatchTouch(at: point, down: false); return }
                let released = TPIOSAutoClickEngine.shared.dispatchTouch(at: point, down: false)
                guard released, self.sessionActive, self.automationEnabled else {
                    self.appendLog("Native: không xác nhận được chạm UP; dừng để tránh kẹt touch")
                    self.automationEnabled = false
                    self.automationPhase = .selecting
                    return
                }
                self.automationPhase = isClaim ? .returning : .waitingForPage
                self.automationStartedAt = Date()
                self.lastAutomationLogIndex = isClaim ? -2 : nil
                self.appendLog(isClaim
                    ? "Native: đã chạm HID Nhận xu trên danh sách; chờ Lazada cập nhật"
                    : "Native: đã chạm nút mở nhiệm vụ: \(taskName)")
            }

        case .waitingForPage:
            guard let started = automationStartedAt, Date().timeIntervalSince(started) >= 2 else { return }
            guard let scrollView = findScrollableView(in: root) else {
                if let started = automationStartedAt, Date().timeIntervalSince(started) >= 25 {
                    attemptedTaskIndices.insert(index)
                    automationPhase = .returning
                    automationStartedAt = Date()
                    lastAutomationLogIndex = -4
                    appendLog("Native: 25 giây không tìm thấy vùng cuộn; chuyển về danh sách")
                } else if lastAutomationLogIndex != index {
                    lastAutomationLogIndex = index
                    appendLog("Native: chưa tìm thấy vùng cuộn; chờ watchdog tối đa 25 giây")
                }
                return
            }
            nativeAutomationScrollView = scrollView
            automationPhase = .scrolling
            automationStartedAt = Date()
            appendLog("Native: bắt đầu cuộn nhiệm vụ trong \(Int(automationDuration)) giây: \(taskName)")

        case .scrolling:
            guard let started = automationStartedAt else { return }
            if Date().timeIntervalSince(started) >= automationDuration {
                automationPhase = .returning
                automationStartedAt = Date()
                appendLog("Native: đã đủ thời lượng cuộn; tìm nút quay lại danh sách nhiệm vụ")
            } else if let scrollView = nativeAutomationScrollView, scrollView.window === window {
                let maxY = max(0, scrollView.contentSize.height - scrollView.bounds.height)
                let nextY = min(maxY, scrollView.contentOffset.y + max(220, scrollView.bounds.height * 0.72))
                scrollView.setContentOffset(CGPoint(x: scrollView.contentOffset.x, y: nextY), animated: true)
            } else {
                attemptedTaskIndices.insert(index)
                automationPhase = .returning
                automationStartedAt = Date()
                lastAutomationLogIndex = -4
                nativeAutomationScrollView = nil
                appendLog("Native: vùng cuộn không còn hợp lệ; tự quay lại danh sách")
            }

        case .returning:
            if lastAutomationLogIndex == -2 {
                guard let started = automationStartedAt, Date().timeIntervalSince(started) >= 3 else { return }
                attemptedTaskIndices.insert(index)
                automationScanCursor = (index + 1) % max(1, taskNames.count)
                automationTaskIndex = nil
                automationStartedAt = nil
                nativeAutomationScrollView = nil
                automationPhase = .selecting
                lastAutomationLogIndex = nil
                appendLog("Native: đã chờ Lazada cập nhật sau khi nhận xu; tiếp tục xét nhiệm vụ")
                return
            }

            if lastAutomationLogIndex == -4 {
                let visibleText = normalizedTaskText(nativeText(in: root)).folding(
                    options: [.caseInsensitive, .diacriticInsensitive], locale: .current
                )
                let matchingTasks = taskNames.filter { name in
                    let key = normalizedTaskText(name).folding(
                        options: [.caseInsensitive, .diacriticInsensitive], locale: .current
                    )
                    return key.count >= 12 && visibleText.contains(key)
                }
                if matchingTasks.count >= 2 {
                    automationTaskIndex = nil
                    automationStartedAt = nil
                    nativeAutomationScrollView = nil
                    automationPhase = .selecting
                    lastAutomationLogIndex = nil
                    appendLog("Native: đã xác nhận danh sách nhiệm vụ trở lại; tiếp tục xử lý")
                } else if let started = automationStartedAt, Date().timeIntervalSince(started) >= 12,
                          lastAutomationLogIndex != -6 {
                    lastAutomationLogIndex = -6
                    appendLog("Native: đã điều hướng nhưng chưa xác nhận được danh sách nhiệm vụ; giữ tiến độ")
                }
                return
            }

            guard lastAutomationLogIndex != -5 else { return }
            let candidates = findWebViews(in: root).filter {
                $0.window === window && !$0.isHidden && $0.alpha > 0.01 &&
                $0.bounds.width > 0 && $0.bounds.height > 0
            }
            let lazadaCandidates = candidates.filter {
                $0.url?.host?.lowercased().contains("lazada") == true
            }
            let listMatches = lazadaCandidates.filter {
                sanitizedPageURL($0.url) == missionsPageURL
            }
            let backCandidates = lazadaCandidates.filter { $0.canGoBack }
            let missionWebView: WKWebView?
            if listMatches.count == 1 {
                missionWebView = listMatches[0]
            } else if backCandidates.count == 1 {
                missionWebView = backCandidates[0]
            } else if lazadaCandidates.count == 1 {
                missionWebView = lazadaCandidates[0]
            } else {
                missionWebView = nil
            }
            guard let missionWebView else {
                abandonCurrentTaskAndContinue(
                    "Native: không xác định duy nhất WebView Lazada để quay lại danh sách"
                )
                return
            }
            if missionWebView.canGoBack {
                missionWebView.goBack()
                appendLog("Native: gọi lịch sử WebView để trở về danh sách; chờ xác nhận")
            } else if let listURL = missionsPageURL.flatMap(URL.init(string:)) {
                missionWebView.load(URLRequest(url: listURL))
                appendLog("Native: mở lại URL danh sách nhiệm vụ đã xác nhận")
            } else {
                abandonCurrentTaskAndContinue("Native: thiếu lịch sử và URL danh sách")
                return
            }
            lastAutomationLogIndex = -4
            automationStartedAt = Date()
        }
    }

    private weak var nativeAutomationScrollView: UIScrollView?

    private func nativeText(in view: UIView) -> String {
        var values: [String] = []
        func collect(_ node: UIView) {
            guard !node.isHidden, node.alpha > 0.01 else { return }
            if let label = node as? UILabel, let text = label.text, !text.isEmpty { values.append(text) }
            if let button = node as? UIButton {
                if let title = button.currentTitle, !title.isEmpty { values.append(title) }
                if let label = button.accessibilityLabel, !label.isEmpty { values.append(label) }
            }
            if let text = node.accessibilityLabel, !text.isEmpty { values.append(text) }
            node.subviews.forEach(collect)
        }
        collect(view)
        return values.joined(separator: " ").replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
    }

    private func allButtons(in root: UIView) -> [UIButton] {
        var result: [UIButton] = []
        func visit(_ view: UIView) {
            guard !view.isHidden, view.alpha > 0.01 else { return }
            if let button = view as? UIButton, button.isEnabled, button.window != nil { result.append(button) }
            view.subviews.forEach(visit)
        }
        visit(root)
        return result
    }

    private func findScrollableView(in root: UIView) -> UIScrollView? {
        var candidates: [UIScrollView] = []
        func visit(_ view: UIView) {
            guard !view.isHidden, view.alpha > 0.01 else { return }
            if let scroll = view as? UIScrollView,
               scroll.contentSize.height > scroll.bounds.height + 30,
               scroll.bounds.width > 100, scroll.bounds.height > 100 {
                candidates.append(scroll)
            }
            view.subviews.forEach(visit)
        }
        visit(root)
        return candidates.max { ($0.bounds.width * $0.bounds.height) < ($1.bounds.width * $1.bounds.height) }
    }

    private func driveAutomation(in webView: WKWebView) {
        guard sessionActive, automationEnabled,
              let pageURL = sanitizedPageURL(webView.url) else { return }
        if missionsPageURL != pageURL && automationPhase != .returning && automationPhase != .waitingForPage && automationPhase != .scrolling { return }

        if automationPhase == .waitingForPage,
           let started = automationStartedAt, Date().timeIntervalSince(started) >= 25 {
            beginTaskRecovery("Trang nhiệm vụ chờ quá 25 giây", in: webView)
            return
        }

        if automationTaskIndex == nil && automationPhase == .selecting && lastClaimScanSignature == nil {
            let blocked = claimRetryBlockedTitles.sorted()
            guard let blockedData = try? JSONSerialization.data(withJSONObject: blocked),
                  let blockedJSON = String(data: blockedData, encoding: .utf8) else { return }
            let claimScanScript = """
            (function(){
              const norm=s=>(s||'').replace(/\\s+/g,' ').trim().normalize('NFC').toLowerCase();
              const visible=e=>{
                const r=e.getBoundingClientRect(),s=getComputedStyle(e);
                return r.width>0&&r.height>0&&r.bottom>0&&r.right>0&&r.top<innerHeight&&r.left<innerWidth&&s.display!=='none'&&s.visibility!=='hidden';
              };
              const titleOf=card=>norm(card.innerText||card.textContent)
                .replace(/\\b\\d+\\s*\\/\\s*\\d+\\b[\\s\\S]*$/,'')
                .replace(/\\b(làm ngay|thực hiện|đi ngay|xem ngay|bắt đầu|tham gia|tìm kiếm)\\b/gi,' ')
                .replace(/\\s+/g,' ').trim();
              const blocked=\(blockedJSON).map(norm);
              const cards=Array.from(document.querySelectorAll('.mission-item-center'))
                .filter(e=>!e.parentElement?.closest('.mission-item-center'));
              const visibleCards=cards.filter(visible);
              const controlLabels=[];
              const signature=visibleCards.map(c=>titleOf(c)).join('|')+'@'+
                (document.scrollingElement?.scrollTop||0);
              for(const card of visibleCards){
                const title=titleOf(card);
                if(!title||blocked.includes(title))continue;
                let container=card;
                for(let depth=0;depth<4&&container.parentElement;depth++){
                  const parent=container.parentElement;
                  if(parent.querySelectorAll('.mission-item-center').length>1)break;
                  container=parent;
                }
                const controls=Array.from(container.querySelectorAll('.mission-item-btn-claim,.mission-item-btn-go,.mission-item-btn,a,button,[role="button"],[tabindex],[onclick]'))
                  .filter(e=>!e.contains(card)&&!card.contains(e));
                for(const control of controls){
                  const label=norm(control.innerText||control.textContent||control.getAttribute('aria-label')||control.getAttribute('title'));
                  if(label)controlLabels.push(label.slice(0,50));
                  if(visible(control)&&(/^nhận(?: xu)?$/.test(label)||control.matches('.mission-item-btn-claim'))){
                    const r=control.getBoundingClientRect();
                    return {status:'claim',title:title,x:r.left+r.width/2,y:r.top+r.height/2,signature:signature};
                  }
                }
              }
              return {status:'none',signature:signature,cards:visibleCards.length,controls:Array.from(new Set(controlLabels)).slice(0,12)};
            })();
            """
            webView.evaluateJavaScript(claimScanScript) { [weak self] result, _ in
                guard let self, self.sessionActive, self.automationEnabled else { return }
                guard let payload = result as? [String: Any] else { return }
                let status = payload["status"] as? String ?? "unknown"
                let signature = payload["signature"] as? String ?? "empty"
                if status == "none" {
                    self.lastClaimScanSignature = signature
                    // Không có nút Nhận là bình thường, không ghi log mỗi vòng quét.
                    self.driveAutomation(in: webView)
                    return
                }
                guard status == "claim",
                      let title = payload["title"] as? String,
                      let x = payload["x"] as? Double,
                      let y = payload["y"] as? Double,
                      let index = self.taskNames.firstIndex(where: {
                          let task = self.normalizedTaskText($0)
                          let card = self.normalizedTaskText(title)
                          return task.compare(card, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame ||
                              task.localizedCaseInsensitiveContains(card) || card.localizedCaseInsensitiveContains(task)
                      }),
                      let window = webView.window,
                      TPIOSAutoClickEngine.backendAvailable() else {
                    self.lastClaimScanSignature = signature
                    self.appendLog("Quét nút Nhận: chưa ghép được thẻ với nhiệm vụ hoặc HID chưa sẵn sàng")
                    self.driveAutomation(in: webView)
                    return
                }
                let point = CGPoint(x: x, y: y)
                guard webView.bounds.insetBy(dx: 1, dy: 1).contains(point) else {
                    self.lastClaimScanSignature = signature
                    self.appendLog("Nút Nhận nằm ngoài vùng WebView; chưa chạm")
                    self.driveAutomation(in: webView)
                    return
                }
                let windowPoint = webView.convert(point, to: window)
                webView.evaluateJavaScript("window.__tpiAutoTouchUntil = Date.now() + 1500")
                guard TPIOSAutoClickEngine.shared.dispatchTouch(at: windowPoint, down: true) else {
                    self.lastClaimScanSignature = signature
                    self.appendLog("HID không gửi được DOWN cho nút Nhận: " + title)
                    self.driveAutomation(in: webView)
                    return
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { [weak self] in
                    let released = TPIOSAutoClickEngine.shared.dispatchTouch(at: windowPoint, down: false)
                    guard let self, self.sessionActive, self.automationEnabled, released else {
                        self?.automationEnabled = false
                        self?.appendLog("Không xác nhận được HID UP khi nhận xu; đã dừng tự động")
                        return
                    }
                    self.automationTaskIndex = index
                    self.automationPhase = .returning
                    self.automationStartedAt = Date()
                    self.lastAutomationLogIndex = -2
                    self.lastClaimScanSignature = nil
                    self.appendLog("Đã chạm HID nút Nhận trên danh sách: " + title + " · đang xác minh Lazada")
                }
            }
            return
        }

        if automationTaskIndex == nil {
            guard hasCurrentMissionSnapshot, !taskNames.isEmpty else { return }
            let next = taskNames.indices.first {
                !completedTasks[$0] && !attemptedTaskIndices.contains($0)
            }
            guard let next else {
                guard lastAutomationLogIndex != -7 else { return }
                let scanScript = """
                (function(){
                  const cards=Array.from(document.querySelectorAll('.mission-item-center'));
                  const card=cards.find(e=>{const r=e.getBoundingClientRect();return r.width>0&&r.height>0;});
                  if(!card)return {state:'no_mission_cards'};
                  const root=document.scrollingElement||document.documentElement;
                  const checkIn=document.querySelector('#lazcoins-check-in-button');
                  const checkInVisible=!!(checkIn&&(()=>{const r=checkIn.getBoundingClientRect(),s=getComputedStyle(checkIn);return r.width>0&&r.height>0&&r.bottom>0&&r.top<innerHeight&&s.display!=='none'&&s.visibility!=='hidden';})());
                  const candidates=[];
                  for(let p=card.parentElement;p&&p!==document.body;p=p.parentElement){
                    const st=getComputedStyle(p);
                    const cardCount=p.querySelectorAll('.mission-item-center').length;
                    if(cardCount>=2&&p.scrollHeight-p.clientHeight>40&&/(auto|scroll|overlay)/.test(st.overflowY))candidates.push(p);
                  }
                  // Only use document scrolling when the check-in control is no longer visible.
                  if(!candidates.length&&!checkInVisible&&root.scrollHeight-root.clientHeight>40)candidates.push(root);
                  const describe=e=>e===root?'document':e.tagName.toLowerCase()+(typeof e.className==='string'&&e.className.trim()?'.'+e.className.trim().split(/\\s+/).slice(0,2).join('.'): '');
                  for(const target of candidates){
                    const max=Math.max(0,target.scrollHeight-target.clientHeight),before=target.scrollTop;
                    if(before>=max-4)continue;
                    const after=Math.min(max,before+Math.max(240,innerHeight*0.72));
                    target.scrollTop=after;
                    const actual=target.scrollTop;
                    if(actual>before+2)return {state:'moved',target:describe(target),before:before,after:actual,max:max};
                  }
                  const pending=candidates.some(e=>e.scrollTop<e.scrollHeight-e.clientHeight-4);
                  const signature=cards.filter(e=>{const r=e.getBoundingClientRect();return r.width>0&&r.height>0&&r.bottom>0&&r.top<innerHeight;})
                    .map(e=>(e.innerText||e.textContent||'').replace(/\\s+/g,' ').trim()).join('|')+'@'+
                    candidates.map(e=>Math.round(e.scrollTop)).join(',');
                  const detail=candidates.map(e=>describe(e)+':'+Math.round(e.scrollTop)+'/'+Math.max(0,e.scrollHeight-e.clientHeight)).join(';');
                  if(!candidates.length)return {state:'no_mission_scroller',signature:signature,checkInVisible:checkInVisible};
                  return {state:pending?'stuck':'end',signature:signature,candidates:detail};
                })();
                """
                webView.evaluateJavaScript(scanScript) { [weak self] result, _ in
                    guard let self, self.sessionActive, self.automationEnabled else { return }
                    let state=(result as? [String:Any])?["state"] as? String ?? "unknown"
                    if state == "moved" {
                        self.lastAutomationLogIndex = nil
                        self.lastClaimScanSignature = nil
                        self.lastBottomScanSignature = nil
                        self.bottomScanCount = 0
                    } else if state == "end" {
                        let signature = (result as? [String: Any])?["signature"] as? String ?? "empty"
                        if signature == self.lastBottomScanSignature {
                            self.bottomScanCount += 1
                        } else {
                            self.lastBottomScanSignature = signature
                            self.bottomScanCount = 1
                        }
                        if self.bottomScanCount >= 3 {
                            self.lastAutomationLogIndex = -7
                            self.appendLog("Đã xác nhận cuối danh sách qua 3 lần quét ổn định; không còn vùng cuộn hoặc thẻ mới")
                        }
                    } else if state == "no_mission_cards" || state == "no_mission_scroller" {
                        self.lastAutomationLogIndex = -7
                        self.automationEnabled = false
                        let checkInVisible = (result as? [String: Any])?["checkInVisible"] as? Bool ?? false
                        self.appendLog(checkInVisible
                            ? "Tạm dừng an toàn: nút Điểm danh còn hiện; không cuộn trang ngoài danh sách nhiệm vụ"
                            : "Tạm dừng an toàn: chưa tìm thấy vùng cuộn thuộc danh sách nhiệm vụ; chưa xác nhận hết nhiệm vụ")
                    } else if state == "stuck" {
                        self.lastAutomationLogIndex = -7
                        self.automationEnabled = false
                        let detail = (result as? [String: Any])?["candidates"] as? String ?? "không xác định"
                        self.appendLog("Tạm dừng an toàn: vùng cuộn không di chuyển; chưa kết luận hết danh sách: " + detail)
                    }
                }
                return
            }
            automationTaskIndex = next
            automationEnteredTaskPage = false
            let name = taskNames[next]
            let duration = secondsRequired(in: name + " " + taskDetails[next])
            automationDuration = min(180, max(5, duration ?? 15))
            automationPhase = .selecting
        }

        guard let index = automationTaskIndex, taskNames.indices.contains(index) else {
            automationTaskIndex = nil
            automationPhase = .selecting
            return
        }

        let taskName = taskNames[index]
        switch automationPhase {
        case .selecting:
            // Claim được quét độc lập. Các nhiệm vụ scroll/product/video dùng
            // chung timed-visit state machine; không được khóa product/video ở đây.
            let kind = missionKind(for: taskName)
            guard supportsTimedVisitHandler(for: taskName) else {
                attemptedTaskIndices.insert(index)
                automationScanCursor = (index + 1) % max(1, taskNames.count)
                automationTaskIndex = nil
                automationStartedAt = nil
                automationPhase = .selecting
                lastAutomationLogIndex = nil
                appendLog("CHƯA HỖ TRỢ · Loại \(kind) chưa có handler; đã bỏ qua an toàn: \(taskName)")
                return
            }
            guard let encoded = try? JSONSerialization.data(withJSONObject: [taskName]),
                  let json = String(data: encoded, encoding: .utf8) else { return }
            let script = """
            (function(){
              const title = \(json)[0].normalize('NFC').toLowerCase();
              const norm = s => (s || '').replace(/\\s+/g,' ').trim().normalize('NFC').toLowerCase();
              const visible = e => {
                const r=e.getBoundingClientRect(),s=getComputedStyle(e);
                return r.width>0&&r.height>0&&r.bottom>0&&r.right>0&&r.top<innerHeight&&r.left<innerWidth&&s.display!=='none'&&s.visibility!=='hidden';
              };
              const center = (e, action='perform', taskTitle='') => {
                const r=e.getBoundingClientRect();
                return {status:'ready',action:action,taskTitle:taskTitle,x:r.left+r.width/2,y:r.top+r.height/2};
              };
              const cardTitle = card => norm(card.innerText || card.textContent)
                .replace(/\\b\\d+\\s*\\/\\s*\\d+\\b[\\s\\S]*$/, '')
                .replace(/\\b(làm ngay|thực hiện|đi ngay|xem ngay|bắt đầu|tham gia|tìm kiếm)\\b/gi, ' ')
                .replace(/\\s+/g, ' ').trim();
              // Nút Nhận đã được quét độc lập trước khi chọn nhiệm vụ chưa hoàn thành.
              const cards = Array.from(document.querySelectorAll('.mission-item-center'))
                .filter(e => {
                  const r=e.getBoundingClientRect(),s=getComputedStyle(e);
                  return r.width>0&&r.height>0&&s.display!=='none'&&s.visibility!=='hidden'&&!e.parentElement?.closest('.mission-item-center');
                });
              if (cards.length) {
                const matches = cards.filter(card => {
                  const raw = norm(card.innerText || card.textContent);
                  const cardTitle = raw.replace(/\\b\\d+\\s*\\/\\s*\\d+\\b[\\s\\S]*$/, '')
                    .replace(/\\b(làm ngay|thực hiện|đi ngay|xem ngay|bắt đầu|tham gia|tìm kiếm)\\b/gi, ' ')
                    .replace(/\\s+/g, ' ').trim();
                  return cardTitle === title || cardTitle.includes(title) || title.includes(cardTitle);
                });
                if (!matches.length) return {status:'mission_not_found', candidates:cards.map(cardTitle).filter(Boolean).slice(0,8)};
                if (matches.length !== 1) return {status:'mission_ambiguous', candidates:matches.map(cardTitle).filter(Boolean).slice(0,8)};
                const card = matches[0];
                if (!visible(card)) {
                  card.scrollIntoView({block:'center',behavior:'auto'});
                  return {status:'scrolled'};
                }
                let container = card, go = null;
                for (let depth = 0; container && depth < 5; depth++, container = container.parentElement) {
                  if (container.querySelectorAll('.mission-item-center').length > 1) break;
                  go = Array.from(container.querySelectorAll('.mission-item-btn-go')).find(visible) || null;
                  if (go) break;
                }
                if (go && visible(go)) {
                  const label = norm(go.innerText || go.textContent || go.getAttribute('aria-label'));
                  if (/^nhận(?: xu)?$/.test(label)) return center(go, 'claim', cardTitle(card));
                  return center(go, 'perform', cardTitle(card));
                }
                container = card;
                for (let depth = 0; container && depth < 5; depth++, container = container.parentElement) {
                  if (container.querySelectorAll('.mission-item-center').length > 1) break;
                  const actions = Array.from(container.querySelectorAll('.mission-item-btn-claim,.mission-item-btn-go,.mission-item-btn,a,button,[role="button"],[onclick]'))
                    .filter(e => visible(e) && !e.contains(card));
                  const action = actions.find(e => /^nhận(?: xu)?$|làm ngay|thực hiện|đi ngay|xem ngay|tham gia|bắt đầu|tìm kiếm|đi xem|khám phá/i.test(norm(e.innerText || e.textContent)));
                  if (action) return center(action);
                }
                return {status:'mission_action_not_found'};
              }
              const clickable = 'a,button,[role="button"],[onclick]';
              const titleNodes = Array.from(document.querySelectorAll('body *')).filter(e => {
                if (!visible(e)) return false;
                const t = norm(e.innerText || e.textContent);
                return t && t.includes(title) && t.length <= title.length + 100;
              }).sort((a,b) => (a.innerText || a.textContent || '').length - (b.innerText || b.textContent || '').length);
              if (!titleNodes.length) return {status:'title_not_found'};
              const titleNode = titleNodes[0];
              const direct = titleNode.closest(clickable);
              if (direct && visible(direct)) return center(direct);
              let card = titleNode;
              for (let depth=0; depth<6 && card; depth++, card=card.parentElement) {
                const actions = Array.from(card.querySelectorAll(clickable)).filter(visible);
                const action = actions.find(e => /làm ngay|thực hiện|đi ngay|xem ngay|tham gia|bắt đầu/i.test(norm(e.innerText || e.textContent)));
                if (action) return center(action);
              }
              return {status:'title_found_no_action'};
            })();
            """
            webView.evaluateJavaScript(script) { [weak self] result, error in
                guard let self, self.sessionActive, self.automationEnabled else { return }
                let payload = result as? [String: Any]
                let clickResult = payload?["status"] as? String ?? "no_result"
                if clickResult == "scrolled" {
                    let key = self.normalizedTaskText(taskName).lowercased()
                    let failures = (self.taskLookupFailures[key] ?? 0) + 1
                    self.taskLookupFailures[key] = failures
                    if failures >= 3 {
                        self.attemptedTaskIndices.insert(index)
                        self.automationScanCursor = (index + 1) % max(1, self.taskNames.count)
                        self.automationTaskIndex = nil
                        self.automationStartedAt = nil
                        self.automationPhase = .selecting
                        self.lastAutomationLogIndex = nil
                        self.appendLog("KHÔNG THỰC HIỆN · Thẻ không cuộn vào vùng nhìn thấy sau 3 lần thử; đã bỏ qua: " + taskName)
                    } else {
                        self.lastAutomationLogIndex = -6
                    }
                    return
                }
                if clickResult == "ready",
                   let x = payload?["x"] as? Double,
                   let y = payload?["y"] as? Double,
                   let window = webView.window,
                   TPIOSAutoClickEngine.backendAvailable() {
                    let action = payload?["action"] as? String ?? "perform"
                    let clickedTaskName = (payload?["taskTitle"] as? String).flatMap { title in
                        self.taskNames.first(where: {
                            self.normalizedTaskText($0).compare(self.normalizedTaskText(title), options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
                        })
                    } ?? taskName
                    let clickedTaskIndex = self.taskNames.firstIndex(of: clickedTaskName) ?? index
                    guard action == "claim" || self.supportsTimedVisitHandler(for: clickedTaskName) else {
                        self.attemptedTaskIndices.insert(clickedTaskIndex)
                        self.automationScanCursor = (clickedTaskIndex + 1) % max(1, self.taskNames.count)
                        self.automationTaskIndex = nil
                        self.automationStartedAt = nil
                        self.automationPhase = .selecting
                        self.lastAutomationLogIndex = nil
                        self.appendLog("CHƯA HỖ TRỢ · Loại \(self.missionKind(for: clickedTaskName)) chưa có handler: \(clickedTaskName)")
                        return
                    }
                    let webPoint = CGPoint(x: x, y: y)
                    guard webView.bounds.insetBy(dx: 1, dy: 1).contains(webPoint) else {
                        self.appendLog("WebView: tọa độ nút nhiệm vụ nằm ngoài vùng hiển thị; bỏ qua chạm")
                        self.automationTaskIndex = nil
                        self.automationPhase = .selecting
                        return
                    }
                    let windowPoint = webView.convert(webPoint, to: window)
                    guard TPIOSAutoClickEngine.shared.dispatchTouch(at: windowPoint, down: true) else {
                        self.appendLog("WebView: HID không gửi được chạm DOWN: \(taskName)")
                        self.automationTaskIndex = nil
                        return
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { [weak self] in
                        let released = TPIOSAutoClickEngine.shared.dispatchTouch(at: windowPoint, down: false)
                        guard let self else { return }
                        guard released, self.sessionActive, self.automationEnabled else {
                            self.appendLog("WebView: không xác nhận được chạm UP; dừng tự động để tránh kẹt touch")
                            self.automationEnabled = false
                            self.automationPhase = .selecting
                            return
                        }
                        let action = payload?["action"] as? String ?? "perform"
                        self.automationPhase = action == "claim" ? .returning : .waitingForPage
                        self.automationStartedAt = Date()
                        self.lastAutomationLogIndex = action == "claim" ? -2 : nil
                        self.automationTaskIndex = clickedTaskIndex
                        self.appendLog(action == "claim"
                            ? "Đã chạm HID nút Nhận xu: \(clickedTaskName)"
                            : "Đã chạm nút nhiệm vụ bằng DOM + HID: \(clickedTaskName)")
                    }
                } else {
                    if clickResult == "ready" {
                        self.appendLog("Tìm thấy nút nhưng HID chưa sẵn sàng; tạm dừng để không bỏ nhiệm vụ: " + taskName)
                        self.automationEnabled = false
                        self.automationTaskIndex = nil
                        self.automationPhase = .selecting
                        self.refresh()
                        return
                    }
                    let retryable: Set<String> = [
                        "title_not_found", "mission_not_found", "mission_ambiguous",
                        "mission_action_not_found", "title_found_no_action", "no_result"
                    ]
                    if retryable.contains(clickResult) {
                        let key = self.normalizedTaskText(taskName).lowercased()
                        let failures = (self.taskLookupFailures[key] ?? 0) + 1
                        self.taskLookupFailures[key] = failures
                        if failures < 3 {
                            self.lastAutomationLogIndex = nil
                            self.automationTaskIndex = nil
                            self.automationStartedAt = nil
                            self.automationPhase = .selecting
                            // Chỉ ghi nhận khi hết lượt thử.
                            return
                        }
                        let candidates = (payload?["candidates"] as? [String] ?? []).joined(separator: " | ")
                        let detail = candidates.isEmpty ? "" : " · Thẻ DOM nhìn thấy: " + candidates
                        self.appendLog("KHÔNG THỰC HIỆN · Không tìm thấy đúng thẻ sau 3 lần thử: " + taskName + detail)
                    } else if let error {
                        self.appendLog("Không thực hiện được nhiệm vụ do lỗi WebView: " + error.localizedDescription)
                    }
                    self.attemptedTaskIndices.insert(index)
                    self.automationScanCursor = (index + 1) % max(1, self.taskNames.count)
                    self.automationTaskIndex = nil
                    self.automationStartedAt = nil
                    self.automationPhase = .selecting
                }
                if let error { self.appendLog("Lỗi mở nhiệm vụ: \(error.localizedDescription)") }
            }
        case .waitingForPage:
            guard let started = automationStartedAt, Date().timeIntervalSince(started) >= 2 else { return }
            guard let expectedData = try? JSONSerialization.data(withJSONObject: [missionsPageURL ?? ""]),
                  let expectedJSON = String(data: expectedData, encoding: .utf8) else { return }
            let pageCheckScript = """
            (function(){
              const expected=\(expectedJSON)[0];
              const cards=Array.from(document.querySelectorAll('.mission-item-center')).filter(e=>{
                const r=e.getBoundingClientRect(),s=getComputedStyle(e);
                return r.width>0&&r.height>0&&s.display!=='none'&&s.visibility!=='hidden';
              });
              const current=location.href;
              const clean=u=>{try{const v=new URL(u,location.href);return v.protocol+'//'+v.host.toLowerCase()+v.pathname;}catch(_){return u;}};
              return {url:current,cards:cards.length,stillList:clean(current)===clean(expected)&&cards.length>0,
                title:(document.title||'').slice(0,100)};
            })();
            """
            webView.evaluateJavaScript(pageCheckScript) { [weak self] result, error in
                guard let self, self.sessionActive, self.automationEnabled else { return }
                let payload=result as? [String:Any] ?? [:]
                let stillList=payload["stillList"] as? Bool ?? true
                if stillList {
                    self.attemptedTaskIndices.insert(index)
                    self.automationTaskIndex=nil
                    self.automationStartedAt=nil
                    self.automationEnteredTaskPage=false
                    self.automationPhase = .selecting
                    self.lastAutomationLogIndex=nil
                    self.appendLog("Nhiệm vụ không mở trang chi tiết (vẫn còn \(payload["cards"] as? Int ?? 0) thẻ trong danh sách); không cuộn và không Back: " + taskName)
                    return
                }
                self.automationEnteredTaskPage=true
                self.automationPhase = .scrolling
                self.automationStartedAt = Date()
                self.appendLog("Đã xác nhận rời danh sách nhiệm vụ; bắt đầu lướt trang nhiệm vụ trong \(Int(self.automationDuration)) giây: " + taskName)
            }
            return
        case .scrolling:
            guard let started = automationStartedAt else { return }
            if Date().timeIntervalSince(started) >= automationDuration {
                automationPhase = .returning
                automationStartedAt = Date()
                appendLog("Đã đủ thời lượng lướt; đang tìm nút Nhận xu: \(taskName)")
            } else {
                let taskScrollScript = """
                (function(){
                  const root=document.scrollingElement||document.documentElement;
                  const visible=e=>{const r=e.getBoundingClientRect(),s=getComputedStyle(e);return r.width>0&&r.height>0&&r.bottom>0&&r.top<innerHeight&&s.display!=='none'&&s.visibility!=='hidden';};
                  const candidates=Array.from(document.querySelectorAll('body *'))
                    .filter(e=>visible(e)&&e.scrollHeight-e.clientHeight>40&&e.clientHeight>80&&/(auto|scroll|overlay)/.test(getComputedStyle(e).overflowY));
                  candidates.sort((a,b)=>(a.clientWidth*a.clientHeight)-(b.clientWidth*b.clientHeight));
                  const target=candidates[0] || (root.scrollHeight-root.clientHeight>40?root:null);
                  if(!target)return {state:'no_scroll_container'};
                  const before=target.scrollTop,max=Math.max(0,target.scrollHeight-target.clientHeight);
                  target.scrollTop=Math.min(max,before+Math.max(240,target.clientHeight*0.72));
                  return {state:target.scrollTop>before+2?'moved':'bottom',top:Math.round(target.scrollTop),max:Math.round(max)};
                })();
                """
                webView.evaluateJavaScript(taskScrollScript) { [weak self] result, _ in
                    guard let self, self.sessionActive, self.automationEnabled else { return }
                    let state=(result as? [String: Any])?["state"] as? String ?? "unknown"
                    if state == "no_scroll_container" {
                        self.appendLog("Trang nhiệm vụ không có vùng cuộn xác định; không cuộn window mù")
                    }
                }
            }
        case .returning:
            guard let started = automationStartedAt else { return }
            if lastAutomationLogIndex == -10 {
                guard Date().timeIntervalSince(started) >= 2 else { return }
                if webView.canGoBack {
                    webView.goBack()
                    lastAutomationLogIndex = -4
                    automationStartedAt = Date()
                    appendLog("Phục hồi: gọi WebView Back; chờ danh sách nhiệm vụ")
                } else if let listURL = missionsPageURL.flatMap(URL.init(string:)),
                          sanitizedPageURL(listURL) != nil {
                    guard Date().timeIntervalSince(started) >= 25 else { return }
                    webView.load(URLRequest(url: listURL))
                    lastAutomationLogIndex = -4
                    automationStartedAt = Date()
                    appendLog("Phục hồi: không có Back sau 25 giây; tải lại URL danh sách đã xác nhận")
                } else {
                    abandonCurrentTaskAndContinue("Phục hồi thất bại: thiếu Back và URL danh sách")
                }
                return
            }
            if lastAutomationLogIndex == -8 {
                guard Date().timeIntervalSince(started) >= 2 else { return }
                lastAutomationLogIndex = -9
                automationStartedAt = Date()
                appendLog("Đã chờ hộp thoại OK đóng; chuẩn bị xác minh trạng thái nhận xu")
                return
            }
            if lastAutomationLogIndex == -2 || lastAutomationLogIndex == -9 {
                let checkingOK = lastAutomationLogIndex == -2
                guard Date().timeIntervalSince(started) >= (checkingOK ? 3 : 2) else { return }
                let title = taskNames[index]
                let encoded = (try? JSONSerialization.data(withJSONObject: [title, checkingOK]))
                    .flatMap { String(data: $0, encoding: .utf8) } ?? "[]"
                let verifyScript = """
                (function(){
                  const args=\(encoded),wanted=args[0],checkOK=args[1];
                  const norm=s=>(s||'').replace(/\\s+/g,' ').trim().normalize('NFC').toLowerCase();
                  const visible=e=>{const r=e.getBoundingClientRect(),s=getComputedStyle(e);return r.width>0&&r.height>0&&r.bottom>0&&r.top<innerHeight&&s.display!=='none'&&s.visibility!=='hidden';};
                  if(checkOK){
                    const okNodes=Array.from(document.querySelectorAll('body *')).filter(e=>visible(e)&&norm(e.innerText||e.textContent)==='ok');
                    const targets=[];
                    for(const node of okNodes){
                      const target=node.closest('button,a,[role="button"],[tabindex],[onclick],[class*="button"],[class*="-btn"]')||node;
                      let parent=target,context='';
                      for(let depth=0;parent&&depth<7;depth++,parent=parent.parentElement){
                        const value=norm(parent.innerText||parent.textContent);
                        if(value.length<=300&&value.includes('xu')&&/\\d/.test(value)){context=value;break;}
                      }
                      if(context&&!targets.some(t=>t.target===target)){
                        const r=target.getBoundingClientRect();
                        targets.push({target:target,x:r.left+r.width/2,y:r.top+r.height/2});
                      }
                    }
                    if(targets.length===1)return {state:'ok',x:targets[0].x,y:targets[0].y};
                    if(targets.length>1)return {state:'ok_ambiguous'};
                  }
                  const titleOf=card=>norm(card.innerText||card.textContent)
                    .replace(/\\b\\d+\\s*\\/\\s*\\d+\\b[\\s\\S]*$/,'')
                    .replace(/\\b(làm ngay|thực hiện|đi ngay|xem ngay|bắt đầu|tham gia|tìm kiếm|nhận xu?)\\b/gi,' ')
                    .replace(/\\s+/g,' ').trim();
                  const cards=Array.from(document.querySelectorAll('.mission-item-center'));
                  const card=cards.find(e=>titleOf(e)===norm(wanted)||titleOf(e).includes(norm(wanted))||norm(wanted).includes(titleOf(e)));
                  if(!card)return {state:'card_missing'};
                  const cardText=norm(card.innerText||card.textContent);
                  const claim=Array.from(card.querySelectorAll('.mission-item-btn-claim,.mission-item-btn-go,a,button,[role="button"]'))
                    .some(e=>visible(e)&&(/^nhận(?: xu)?$/.test(norm(e.innerText||e.textContent||e.getAttribute('aria-label')||e.getAttribute('title')))||e.matches('.mission-item-btn-claim')));
                  const completed=/đã hoàn thành|đã nhận|nhận thành công|completed|claimed/.test(cardText);
                  return {state:claim?'still_claimable':(completed?'completed':'unverified')};
                })();
                """
                webView.evaluateJavaScript(verifyScript) { [weak self] result, _ in
                    guard let self, self.sessionActive, self.automationEnabled else { return }
                    let payload=result as? [String:Any] ?? [:]
                    let state=payload["state"] as? String ?? "unknown"
                    if state == "ok", let x=payload["x"] as? Double, let y=payload["y"] as? Double,
                       let window=webView.window, TPIOSAutoClickEngine.backendAvailable() {
                        let point=CGPoint(x:x,y:y)
                        guard webView.bounds.insetBy(dx:1,dy:1).contains(point) else {
                            self.appendLog("Nút OK nhận xu nằm ngoài WebView; chưa chạm")
                            self.lastAutomationLogIndex = -9
                            self.automationStartedAt = Date()
                            return
                        }
                        let windowPoint=webView.convert(point,to:window)
                        guard window.bounds.insetBy(dx:1,dy:1).contains(windowPoint) else {
                            self.appendLog("Nút OK nhận xu nằm ngoài cửa sổ; chưa chạm")
                            self.lastAutomationLogIndex = -9
                            self.automationStartedAt = Date()
                            return
                        }
                        webView.evaluateJavaScript("window.__tpiAutoTouchUntil = Date.now() + 1500")
                        guard TPIOSAutoClickEngine.shared.dispatchTouch(at:windowPoint,down:true) else {
                            self.appendLog("HID DOWN lỗi khi chạm OK nhận xu")
                            self.lastAutomationLogIndex = -9
                            self.automationStartedAt = Date()
                            return
                        }
                        DispatchQueue.main.asyncAfter(deadline:.now()+0.12) { [weak self] in
                            let released=TPIOSAutoClickEngine.shared.dispatchTouch(at:windowPoint,down:false)
                            guard let self else { return }
                            guard released else {
                                self.appendLog("HID UP lỗi khi chạm OK nhận xu; đã dừng tự động")
                                self.automationEnabled=false
                                self.automationPhase = .selecting
                                return
                            }
                            self.lastAutomationLogIndex = -8
                            self.automationStartedAt = Date()
                            self.appendLog("Đã chạm HID nút OK trong hộp thoại nhận xu: " + title)
                        }
                        return
                    }
                    if state == "completed" {
                        if self.completedTasks.indices.contains(index) { self.completedTasks[index] = true }
                        self.saveObservedTasks()
                        self.appendLog("Lazada hiển thị trạng thái hoàn thành rõ ràng trên thẻ nhiệm vụ: " + title)
                    } else {
                        self.claimRetryBlockedTitles.insert(self.normalizedTaskText(title).lowercased())
                        self.attemptedTaskIndices.insert(index)
                        self.appendLog("Chưa xác nhận được nhận xu (" + state + "); không đánh dấu hoàn thành: " + title)
                    }
                    self.automationScanCursor = (index + 1) % max(1, self.taskNames.count)
                    self.automationTaskIndex = nil
                    self.automationStartedAt = nil
                    self.automationPhase = .selecting
                    self.lastAutomationLogIndex = nil
                    self.lastClaimScanSignature = nil
                }
                return
            }
            if lastAutomationLogIndex == -4 {
                guard pageURL == missionsPageURL else {
                    let elapsed = Date().timeIntervalSince(started)
                    if elapsed >= 12, recoveryNavigationAttempts < 1,
                       let listURL = missionsPageURL.flatMap(URL.init(string:)),
                       sanitizedPageURL(listURL) != nil {
                        recoveryNavigationAttempts += 1
                        webView.load(URLRequest(url: listURL))
                        automationStartedAt = Date()
                        appendLog("Phục hồi: Back chưa về danh sách; thử tải lại URL danh sách một lần")
                    } else if elapsed >= 25 {
                        abandonCurrentTaskAndContinue("Phục hồi: không xác nhận được danh sách sau timeout")
                    }
                    return
                }
                webView.evaluateJavaScript("Array.from(document.querySelectorAll('.mission-item-center')).some(e => { const r=e.getBoundingClientRect(); return r.width>0 && r.height>0 && r.bottom>0 && r.top<innerHeight; })") { [weak self] result, _ in
                    guard let self, self.sessionActive, self.automationEnabled,
                          (result as? Bool) == true else { return }
                    self.automationTaskIndex = nil
                    self.automationStartedAt = nil
                    self.automationEnteredTaskPage = false
                    self.automationPhase = .selecting
                    self.lastAutomationLogIndex = nil
                    self.lastClaimScanSignature = nil
                    self.appendLog("Đã xác nhận danh sách nhiệm vụ trở lại; quét nút Nhận trước")
                }
                return
            }
            guard Date().timeIntervalSince(started) >= 2 else { return }
            guard automationEnteredTaskPage else {
                attemptedTaskIndices.insert(index)
                automationTaskIndex = nil
                automationStartedAt = nil
                automationPhase = .selecting
                lastAutomationLogIndex = nil
                appendLog("Chặn điều hướng Back: chưa xác nhận đã mở trang chi tiết nhiệm vụ")
                return
            }
            if webView.canGoBack {
                lastAutomationLogIndex = -4
                webView.goBack()
                automationStartedAt = Date()
                appendLog("Đã điều hướng WebView về danh sách; chờ xác nhận")
            } else if let listURL = missionsPageURL.flatMap(URL.init(string:)) {
                lastAutomationLogIndex = -4
                webView.load(URLRequest(url: listURL))
                automationStartedAt = Date()
                appendLog("Đã mở lại URL danh sách nhiệm vụ; chờ xác nhận")
            } else {
                if lastAutomationLogIndex != -5 {
                    lastAutomationLogIndex = -5
                    appendLog("Không có lịch sử hoặc URL danh sách nhiệm vụ; giữ nhiệm vụ, không chạm Back")
                }
                return
            }
            lastAutomationLogIndex = -4
            automationStartedAt = Date()
        }
    }

    private func secondsRequired(in text: String) -> TimeInterval? {
        let pattern = #"(?i)(\d{1,3})\s*(giây|giây nữa|seconds?|s)\b"#
        guard let range = text.range(of: pattern, options: .regularExpression) else { return nil }
        let digits = text[range].prefix { $0.isNumber }
        return TimeInterval(digits)
    }

    private func validatedLazadaNavigationURL(_ raw: String?) -> URL? {
        guard let raw, let url = URL(string: raw),
              let host = url.host?.lowercased(), host.contains("lazada") else { return nil }
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        components?.fragment = nil
        return components?.url
    }

    private func sanitizedPageURL(_ url: URL?) -> String? {
        guard let url, let host = url.host?.lowercased(),
              host.contains("lazada") else { return nil }
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        components?.query = nil
        components?.fragment = nil
        guard let components else { return nil }
        return "\(components.scheme ?? "https")://\(host)\(components.path)"
    }

    private func domCaptureRoots() -> [(window: UIWindow, root: UIView)] {
        let overlayLevel = self.window?.windowLevel ?? UIWindow.Level.alert + 1
        let scenes: [UIWindowScene] = UIApplication.shared.connectedScenes.compactMap {
            $0 as? UIWindowScene
        }
        var foregroundWindows: [UIWindow] = []
        for scene in scenes {
            guard scene.activationState == .foregroundActive else { continue }
            foregroundWindows.append(contentsOf: scene.windows)
        }
        let windows: [UIWindow] = foregroundWindows.filter { window in
            window !== self.window &&
            !window.isHidden &&
            window.alpha > 0.01 &&
            window.windowLevel < overlayLevel &&
            window.rootViewController != nil &&
            window.bounds.width > 1 &&
            window.bounds.height > 1
        }

        return windows.compactMap { window in
            var controller = window.rootViewController
            while let presented = controller?.presentedViewController {
                controller = presented
            }
            guard let root = controller?.view, root.window === window else { return nil }
            return (window: window, root: root)
        }
    }

    private func domCaptureIsEffectivelyVisible(_ view: UIView) -> Bool {
        var current: UIView? = view
        while let node = current {
            if node.isHidden || node.alpha <= 0.01 { return false }
            current = node.superview
        }
        return view.window != nil
    }

    private func visibleAppRoot() -> UIView? {
        let windows = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .filter { $0.activationState == .foregroundActive }
            .flatMap { $0.windows }

        let appWindow = windows
            .filter {
                $0 !== self.window &&
                !$0.isHidden &&
                $0.alpha > 0.01 &&
                $0.windowLevel == .normal &&
                $0.rootViewController != nil
            }
            .sorted {
                if $0.isKeyWindow != $1.isKeyWindow {
                    return $0.isKeyWindow
                }
                return $0.bounds.width * $0.bounds.height >
                    $1.bounds.width * $1.bounds.height
            }
            .first

        var controller = appWindow?.rootViewController
        while let presented = controller?.presentedViewController {
            controller = presented
        }
        return controller?.view ?? appWindow
    }

    private func findWebViews(in view: UIView) -> [WKWebView] {
        var result: [WKWebView] = []
        if let webView = view as? WKWebView { result.append(webView) }
        for child in view.subviews { result.append(contentsOf: findWebViews(in: child)) }
        return result
    }

    private func nativeVisibleLines(in root: UIView) -> (lines: [String], viewCount: Int, accessibilityCount: Int) {
        var result: [String] = []
        var seen = Set<String>()
        var viewCount = 0
        var accessibilityCount = 0

        func append(_ raw: String?) {
            guard let text = raw?.trimmingCharacters(in: .whitespacesAndNewlines),
                  text.count > 1 else { return }
            let key = text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
            if seen.insert(key).inserted { result.append(text) }
        }

        func visit(_ view: UIView) {
            guard !view.isHidden, view.alpha > 0.01 else { return }
            viewCount += 1

            if let label = view as? UILabel { append(label.text) }
            if let button = view as? UIButton {
                append(button.currentTitle)
                append(button.accessibilityLabel)
            }
            if let textView = view as? UITextView, !textView.isEditable {
                append(textView.text)
            }
            if !(view is UITextField), !(view is UISearchBar) {
                append(view.accessibilityLabel)
            }

            if let elements = view.accessibilityElements {
                for element in elements {
                    if let accessible = element as? UIAccessibilityElement {
                        accessibilityCount += 1
                        append(accessible.accessibilityLabel)
                    } else if let accessibleView = element as? UIView {
                        accessibilityCount += 1
                        append(accessibleView.accessibilityLabel)
                    }
                }
            }

            for child in view.subviews { visit(child) }
        }

        visit(root)
        return (result, viewCount, accessibilityCount)
    }

    private func nativeDiagnostic(in root: UIView) -> String {
        var texts: [String] = []
        var buttons: [String] = []
        var fields: [String] = []
        var scrolls: [String] = []
        var seen = Set<String>()

        func add(_ raw: String?, to values: inout [String], limit: Int) {
            guard values.count < limit,
                  let value = raw?.trimmingCharacters(in: .whitespacesAndNewlines),
                  value.count >= 2, value.count <= 120 else { return }
            let normalized = value.replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            let lower = normalized.lowercased()
            guard !lower.contains("đánh giá"), !lower.contains("đã bán"),
                  !lower.contains("freeship"), !lower.contains("₫") else { return }
            if seen.insert(normalized.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)).inserted {
                values.append(normalized)
            }
        }

        func visit(_ view: UIView) {
            guard !view.isHidden, view.alpha > 0.01 else { return }
            if let label = view as? UILabel { add(label.text, to: &texts, limit: 8) }
            if let button = view as? UIButton {
                let label = [button.currentTitle, button.accessibilityLabel].compactMap { $0 }.joined(separator: " / ")
                add(label, to: &buttons, limit: 10)
            }
            if let field = view as? UITextField {
                add(field.placeholder ?? field.accessibilityLabel, to: &fields, limit: 4)
            } else if let search = view as? UISearchBar {
                add(search.placeholder ?? search.text, to: &fields, limit: 4)
            }
            if let scroll = view as? UIScrollView,
               scroll.contentSize.height > scroll.bounds.height + 30,
               scroll.bounds.width > 100, scroll.bounds.height > 100,
               scrolls.count < 3 {
                scrolls.append("\(NSStringFromClass(type(of: scroll))):\(Int(scroll.bounds.width))x\(Int(scroll.bounds.height)) content=\(Int(scroll.contentSize.height))")
            }
            view.subviews.forEach(visit)
        }
        visit(root)

        var parts: [String] = []
        if !texts.isEmpty { parts.append("text=[" + texts.joined(separator: " | ") + "]") }
        if !buttons.isEmpty { parts.append("buttons=[" + buttons.joined(separator: " | ") + "]") }
        if !fields.isEmpty { parts.append("fields=[" + fields.joined(separator: " | ") + "]") }
        if !scrolls.isEmpty { parts.append("scroll=[" + scrolls.joined(separator: " | ") + "]") }
        return String(parts.joined(separator: " · ").prefix(850))
    }

    private func normalizedTaskText(_ raw: String) -> String {
        var text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        text = text.replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
        // Some Lazada views expose the same title twice with no separator.
        text = text.replacingOccurrences(of: #"(.{4,80})\1"#, with: "$1",
                                         options: [.regularExpression, .caseInsensitive])
        return text.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines.union(.punctuationCharacters))
    }

    private func isValidMissionCardTitle(_ raw: String) -> Bool {
        let name = normalizedTaskText(raw)
        let lower = name.lowercased()
        guard name.count >= 12, name.count <= 140 else { return false }
        let excluded: Set<String> = [
            "nhiệm vụ hôm nay", "nhiệm vụ", "tìm kiếm", "đánh giá",
            "thêm vào giỏ", "check-in ngay", "nhận xu", "thực hiện", "làm ngay"
        ]
        if excluded.contains(lower) { return false }
        let metadata = #"^\d+[\d.,]*\s*[kmb]?\s*\+?\s*(đánh giá|người theo dõi|lượt theo dõi|reviews?|followers?)"#
        return lower.range(of: metadata, options: .regularExpression) == nil
    }

    private func isLikelyTaskName(_ raw: String) -> Bool {
        let name = normalizedTaskText(raw)
        let lower = name.lowercased()
        guard name.count >= 12, name.count <= 140 else { return false }

        let excludedLabels: Set<String> = [
            "nhiệm vụ hôm nay", "nhiệm vụ", "tìm kiếm", "đánh giá",
            "thêm vào giỏ", "check-in ngay", "nhận xu"
        ]
        guard !excludedLabels.contains(lower) else { return false }

        // Exclude seller/product counters such as "200+ đánh giá có hình ảnh".
        let metadataPattern = #"^\d+[\d.,]*\s*[kmb]?\s*\+?\s*(đánh giá|người theo dõi|lượt theo dõi|reviews?|followers?)"#
        if lower.range(of: metadataPattern, options: .regularExpression) != nil { return false }

        // This is a page/category slogan, not an individual task card.
        if lower.hasPrefix("tìm kiếm & xem hot deal") { return false }

        let taskWords = [
            "điểm danh", "livestream", "live", "theo dõi", "xem sản phẩm", "xem 3 sản phẩm",
            "xem video", "xem trang", "thử thách đăng nhập", "thông báo điểm danh",
            "dailyrewards", "lazmall", "chia sẻ", "thêm vào giỏ", "mua hàng", "đánh giá",
            "tìm kiếm", "tìm ", "nhận xu", "check-in", "watch", "view any", "share",
            "visit", "lướt xem", "lướt", "siêu tiết kiệm", "chơi ", "vào game", "trò chơi"
        ]
        return taskWords.contains(where: { lower.contains($0) })
    }

    private func processObservedLines(_ rawLines: [String], pageURL: String? = nil,
                                      authoritativeMissionTitles: [String]? = nil) {
        let uniqueLines = rawLines.reduce(into: [String]()) { result, line in
            let normalized = normalizedTaskText(line)
            guard !normalized.isEmpty,
                  !result.contains(where: {
                      $0.compare(normalized, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
                  }) else { return }
            result.append(normalized)
        }
        let candidateNames = authoritativeMissionTitles ?? uniqueLines.filter { isLikelyTaskName($0) }
        let authoritativeKeys = authoritativeMissionTitles.map {
            Set($0.map { normalizedTaskText($0).folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current) })
        }
        let screenSignature = uniqueLines.prefix(14).joined(separator: "|")
        let signature = String(screenSignature.hashValue)
        if pageURL != lastObservedPageURL || signature != lastObservedScreenSignature {
            lastObservedPageURL = pageURL
            lastObservedScreenSignature = signature
            if let pageURL, !observedPageURLs.contains(pageURL) {
                observedPageURLs.append(pageURL)
                if observedPageURLs.count > 100 { observedPageURLs.removeFirst(observedPageURLs.count - 100) }
            }
        }

        let doneWords = [
            "đã hoàn thành", "hoàn thành", "đã nhận", "nhận thành công",
            "completed", "claimed", "done"
        ]
        var changed = false
        var seenThisPass = Set<String>()

        for (lineIndex, raw) in uniqueLines.enumerated() {
            let name = normalizedTaskText(raw)
            guard isLikelyTaskName(name) else { continue }
            let key = name.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
            if let authoritativeKeys, !authoritativeKeys.contains(key) { continue }
            guard seenThisPass.insert(key).inserted else { continue }

            if !taskNames.contains(where: {
                normalizedTaskText($0).compare(name, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
            }) {
                taskNames.append(name)
                completedTasks.append(false)
                taskDetails.append("")
                taskURLs.append("")
                changed = true
                // Tổng số nhiệm vụ được ghi ở log đồng bộ.
            }

            if let index = taskNames.firstIndex(where: {
                normalizedTaskText($0).compare(name, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
            }) {
                let detailLines = uniqueLines.dropFirst(lineIndex + 1)
                    .prefix(while: { !isLikelyTaskName($0) })
                    .prefix(3)
                    .filter {
                        !$0.isEmpty && !$0.lowercased().contains("nhận xu") &&
                        !$0.lowercased().contains("kiếm thêm") && !$0.lowercased().contains("làm ngay")
                    }
                let detail = detailLines.joined(separator: " · ").prefix(240).description
                if !detail.isEmpty && taskDetails[index] != detail {
                    taskDetails[index] = detail
                    changed = true
                    // Lưu hướng dẫn nội bộ.
                }
                if candidateNames.count == 1, let pageURL, taskURLs[index] != pageURL {
                    taskURLs[index] = pageURL
                    changed = true
                    // Lưu URL nội bộ.
                }
            }

            let lower = raw.lowercased()
            if doneWords.contains(where: { lower.contains($0) }),
               let index = taskNames.firstIndex(where: {
                   normalizedTaskText($0).compare(name, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
               }),
               !completedTasks[index] {
                completedTasks[index] = true
                changed = true
                appendLog("Giao diện báo hoàn thành: \(name)")
            }
        }

        // Persist only when the task list or completion state actually changes.
        if changed { saveObservedTasks() }
    }

    @objc private func copyTapped() {
        if domCaptureModeEnabled || copyButton.title(for: .normal) == "Sao chép DOM" {
            let payload: [String: Any] = ["session_id": domCaptureSessionID, "event_count": domCaptureRecords.count, "events": domCaptureRecords]
            let data = (try? JSONSerialization.data(withJSONObject: payload, options: [.prettyPrinted, .sortedKeys])) ?? Data()
            UIPasteboard.general.string = String(data: data, encoding: .utf8)
            return
        }
        UIPasteboard.general.string = logs.joined(separator: "\n")
        appendLog("Đã sao chép log")
    }

    @objc private func clearTapped() {
        if domCaptureModeEnabled || clearButton.title(for: .normal) == "Xóa DOM" {
            domCaptureRecords.removeAll()
            domCaptureSequence = 0
            if !domCaptureModeEnabled {
                copyButton.setTitle("Sao chép log", for: .normal)
                clearButton.setTitle("Xóa log", for: .normal)
                domCaptureSessionID = ""
            }
            refreshLog()
            return
        }
        logs.removeAll()
        saveState()
        refreshLog()
    }

    @objc private func domModeTapped() {
        if domCaptureModeEnabled {
            domCaptureModeEnabled = false
            titleLabel.text = "CÀO XU LAZADA"
            domModeButton.setTitle("Ghi DOM thủ công", for: .normal)
            logTitleLabel.text = "LOG CHẠM ĐIỂM DANH / NHẬN XU"
            copyButton.setTitle(domCaptureRecords.isEmpty ? "Sao chép log" : "Sao chép DOM", for: .normal)
            clearButton.setTitle(domCaptureRecords.isEmpty ? "Xóa log" : "Xóa DOM", for: .normal)
            domScopeLabel.isHidden = true
            domCaptureButton.isHidden = true
            sessionActive = true
            startObserver()
            refresh()
        } else {
            automationEnabled = false
            resetAutomationPosition()
            stopObserver()
            sessionActive = true
            domCaptureModeEnabled = true
            domCaptureRecords.removeAll()
            domCaptureSequence = 0
            domCaptureSessionID = UUID().uuidString
            titleLabel.text = "GHI DOM LAZADA"
            domModeButton.setTitle("Kết thúc phiên ghi DOM", for: .normal)
            logTitleLabel.text = "DỮ LIỆU DOM ĐÃ GHI · KHÔNG TỰ ĐỘNG THAO TÁC"
            copyButton.setTitle("Sao chép JSON", for: .normal)
            clearButton.setTitle("Xóa dữ liệu", for: .normal)
            domScopeLabel.isHidden = false
            domCaptureButton.isHidden = false
            refresh()
        }
        let hideAutomationControls = domCaptureModeEnabled
        [statusLabel, progressLabel, progressView, processTitleLabel, processLabel,
         startButton, stopButton, startCaption, stopCaption].forEach { $0.isHidden = hideAutomationControls }
        domScopeLabel.isHidden = !domCaptureModeEnabled
        domCaptureButton.isHidden = !domCaptureModeEnabled
        setNeedsLayout()
        layoutIfNeeded()
    }

    private func domCaptureSafeText(_ raw: String?, limit: Int = 180) -> String? {
        guard let raw else { return nil }
        let compact = raw.replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !compact.isEmpty else { return nil }
        let emailSafe = compact.replacingOccurrences(
            of: #"[\w.+-]+@[\w.-]+\.[A-Za-z]{2,}"#,
            with: "[email]", options: .regularExpression
        )
        let phoneSafe = emailSafe.replacingOccurrences(
            of: #"(?:\+?\d[\d .()-]{7,}\d)"#,
            with: "[phone]", options: .regularExpression
        )
        return String(phoneSafe.prefix(limit))
    }

    private func domCaptureNativeElements(in root: UIView) -> [[String: Any]] {
        var elements: [[String: Any]] = []
        var seen = Set<String>()
        var visitedCount = 0
        let genericClasses: Set<String> = [
            "UIView", "UIControl", "UILabel", "UIButton", "UIImageView",
            "UIScrollView", "UITableView", "UICollectionView",
            "UITableViewCell", "UICollectionViewCell",
            "UILayoutContainerView", "UITransitionView", "UIWindow"
        ]

        func visit(_ view: UIView, parentCustomClass: String?, depth: Int) {
            guard elements.count < 10, visitedCount < 160, depth < 12,
                  domCaptureIsEffectivelyVisible(view) else { return }
            visitedCount += 1

            let className = NSStringFromClass(type(of: view))
            let customClass = depth == 0 || genericClasses.contains(className) ? nil : className
            var text: String?
            var kind: String?
            var enabled: Bool?

            if let label = view as? UILabel {
                text = domCaptureSafeText(label.text, limit: 180)
                kind = "label"
            } else if let button = view as? UIButton {
                text = domCaptureSafeText(button.currentTitle, limit: 120)
                    ?? domCaptureSafeText(button.accessibilityLabel, limit: 120)
                kind = "button"
                enabled = button.isEnabled
            } else if let field = view as? UITextField {
                text = domCaptureSafeText(field.placeholder, limit: 100)
                kind = "input_placeholder"
                // Never read text entered by the user.
            } else if let search = view as? UISearchBar {
                text = domCaptureSafeText(search.placeholder, limit: 100)
                kind = "search_placeholder"
                // Never read the current search query.
            } else if !(view is UITextField), !(view is UISearchBar) {
                text = domCaptureSafeText(view.accessibilityLabel, limit: 160)
                if text != nil { kind = "accessibility_control" }
            }

            if let text, let kind, text.count >= 2,
               customClass != nil || parentCustomClass != nil {
                let key = kind + "|" + text.folding(
                    options: [.caseInsensitive, .diacriticInsensitive], locale: .current
                )
                if seen.insert(key).inserted {
                    var item: [String: Any] = [
                        "kind": kind,
                        "text": text
                    ]
                    if let customClass { item["class"] = customClass }
                    if let parentCustomClass { item["container_class"] = parentCustomClass }
                    if let enabled { item["enabled"] = enabled }
                    elements.append(item)
                }
            }

            let nextParent = customClass ?? parentCustomClass
            for child in view.subviews {
                if elements.count >= 10 { break }
                visit(child, parentCustomClass: nextParent, depth: depth + 1)
            }
        }

        visit(root, parentCustomClass: nil, depth: 0)
        return elements
    }

    @objc private func captureDOMTapped() {
        guard domCaptureModeEnabled else { return }
        let roots = domCaptureRoots()
        guard !roots.isEmpty else {
            appendDOMCaptureError("Không tìm thấy màn hình Lazada đang hiển thị")
            return
        }

        var candidates: [(webView: WKWebView, visibleArea: CGFloat, windowArea: CGFloat)] = []
        var seen = Set<ObjectIdentifier>()
        for entry in roots {
            for webView in findWebViews(in: entry.root) {
                let identity = ObjectIdentifier(webView)
                guard seen.insert(identity).inserted,
                      webView.window === entry.window,
                      domCaptureIsEffectivelyVisible(webView),
                      webView.bounds.width > 1, webView.bounds.height > 1 else { continue }

                let frame = webView.convert(webView.bounds, to: entry.window)
                let visibleFrame = frame.intersection(entry.window.bounds)
                let visibleArea = max(0, visibleFrame.width) * max(0, visibleFrame.height)
                let windowArea = max(1, entry.window.bounds.width * entry.window.bounds.height)
                guard visibleArea > 1 else { continue }
                candidates.append((webView, visibleArea, windowArea))
            }
        }

        let ranked = candidates.sorted { $0.visibleArea > $1.visibleArea }
        let selected: WKWebView?
        if ranked.count == 1 {
            selected = ranked[0].visibleArea / ranked[0].windowArea >= 0.25 ? ranked[0].webView : nil
        } else if let first = ranked.first, let second = ranked.dropFirst().first,
                  first.visibleArea / first.windowArea >= 0.25,
                  first.visibleArea >= second.visibleArea * 1.5 {
            selected = first.webView
        } else {
            selected = nil
        }

        guard let webView = selected else {
            if !candidates.isEmpty {
                appendDOMCaptureError("Có nhiều WebView phù hợp; không thể xác định màn hình cần ghi")
                return
            }

            let nativeRoots = roots.filter { $0.window.windowLevel <= .normal }
            let rankedRoots = nativeRoots.sorted {
                ($0.window.bounds.width * $0.window.bounds.height) >
                ($1.window.bounds.width * $1.window.bounds.height)
            }
            guard let nativeRoot = rankedRoots.first else {
                appendDOMCaptureError("Không tìm thấy màn hình native phù hợp")
                return
            }
            let rootArea = nativeRoot.window.bounds.width * nativeRoot.window.bounds.height
            let nextArea = rankedRoots.dropFirst().first.map {
                $0.window.bounds.width * $0.window.bounds.height
            } ?? 0
            guard rootArea > 1, nextArea == 0 || rootArea >= nextArea * 1.1 else {
                appendDOMCaptureError("Có nhiều màn hình native tương đương; không tự chọn")
                return
            }

            let elements = domCaptureNativeElements(in: nativeRoot.root)
            guard !elements.isEmpty else {
                appendDOMCaptureError("Không tìm thấy chữ hoặc nút hữu ích trên màn hình này")
                return
            }

            let searchBar = elements.contains {
                ($0["container_class"] as? String) == "LAAIOSSearchBar"
            }
            let searchPlaceholder = elements.first {
                ($0["container_class"] as? String) == "LAAIOSSearchBar" &&
                ($0["kind"] as? String) == "input_placeholder"
            }?["text"] as? String
            let hasSearchBack = elements.contains {
                ($0["container_class"] as? String) == "LAAIOSSearchBar" &&
                ($0["text"] as? String) == "SearchResult_HeaderBar_Button_Back"
            }
            let brandHeader = elements.contains {
                (($0["class"] as? String) == "LALazmallHeaderView" ||
                 ($0["container_class"] as? String) == "LALazmallHeaderView") &&
                ($0["text"] as? String) == "Thương Hiệu"
            }
            let nativeScreenType: String
            var page: [String: Any] = [:]
            if searchBar, let searchPlaceholder {
                nativeScreenType = "Thanh tìm kiếm native"
                page["search_fields"] = [["source": "native", "placeholder": searchPlaceholder]]
                if hasSearchBack { page["page_title"] = "Tìm kiếm Lazada" }
            } else if brandHeader {
                nativeScreenType = "Trang thương hiệu LazMall (native)"
                page["page_title"] = "Thương Hiệu"
            } else {
                nativeScreenType = "Màn hình native Lazada (chưa phân loại)"
            }
            page["screen_type"] = nativeScreenType
            domCaptureSequence += 1
            let record: [String: Any] = [
                "event_id": String(format: "DOM-%03d", domCaptureSequence),
                "session_id": domCaptureSessionID,
                "captured_at": ISO8601DateFormatter().string(from: Date()),
                "page": page
            ]
            domCaptureRecords.append(record)
            if domCaptureRecords.count > 40 { domCaptureRecords.removeFirst(domCaptureRecords.count - 40) }
            refreshLog()
            return
        }

        let script = """
        (function() {
          const visible = e => {
            if (!(e instanceof Element)) return false;
            const r=e.getBoundingClientRect(),s=getComputedStyle(e);
            return r.width>0&&r.height>0&&r.bottom>0&&r.right>0&&r.top<innerHeight&&r.left<innerWidth&&s.display!=='none'&&s.visibility!=='hidden'&&s.opacity!=='0';
          };
          const cleanText = value => (value||'')
            .replace(/[\\w.+-]+@[\\w.-]+\\.[A-Za-z]{2,}/g,'[email]')
            .replace(/(?:\\+?\\d[\\d .()-]{7,}\\d)/g,'[phone]')
            .replace(/\\s+/g,' ').trim().slice(0,180);
          const safeURL = value => {
            try { const u=new URL(value,location.href); if(u.protocol!=='https:'&&u.protocol!=='http:')return ''; return u.origin+u.pathname; }
            catch(_) { return ''; }
          };
          const selectorPath = element => {
            const parts=[]; let node=element;
            for(let depth=0;node&&node instanceof Element&&depth<4;depth++,node=node.parentElement){
              let part=node.tagName.toLowerCase();
              if(node.id)part+='#'+node.id.slice(0,48);
              const classes=typeof node.className==='string'?node.className.trim().split(/\\s+/).filter(Boolean).slice(0,2):[];
              if(classes.length)part+='.'+classes.join('.');
              parts.unshift(part); if(node.id)break;
            }
            return parts.join(' > ');
          };
          const describe = element => {
            const tag=element.tagName.toLowerCase(),attrs={};
            ['id','class','role','aria-label'].forEach(key=>{
              const value=element.getAttribute(key); if(value)attrs[key]=cleanText(value).slice(0,80);
            });
            const item={tag,attrs,path:selectorPath(element),text:cleanText(element.innerText||element.textContent)};
            if(tag==='a'){const href=safeURL(element.href);if(href)item.href=href;}
            return item;
          };
          const nodes=selector=>Array.from(document.querySelectorAll(selector)).filter(visible);
          const rendered=e=>{
            if(!(e instanceof Element))return false;
            const r=e.getBoundingClientRect(),s=getComputedStyle(e);
            return r.width>0&&r.height>0&&s.display!=='none'&&s.visibility!=='hidden'&&s.opacity!=='0';
          };
          const allMissionNodes=Array.from(document.querySelectorAll('.mission-item-center'))
            .filter(e=>rendered(e)&&cleanText(e.innerText||e.textContent).length>4)
            .filter(e=>!e.parentElement?.closest('.mission-item-center'));
          const missionNodes=allMissionNodes.slice(0,40);
          const searchFields=nodes('input[type="search"],input[placeholder],[role="search"] input').slice(0,2)
            .map(e=>({tag:e.tagName.toLowerCase(),placeholder:cleanText(e.getAttribute('placeholder')||e.getAttribute('aria-label')).slice(0,80)}))
            .filter(e=>e.placeholder);
          const path=location.pathname.toLowerCase();
          const storeLinks=[];
          const seenStores=new Set();
          for(const a of nodes('a[href]')) {
            const href=safeURL(a.href);
            const label=cleanText(a.innerText||a.textContent);
            const className=typeof a.className==='string'?a.className:'';
            const isStoreCard=/storeCard_/i.test(className)||(a.getAttribute('href')||'').toLowerCase().includes('/shop/');
            if(!isStoreCard||!href||!label||seenStores.has(href))continue;
            seenStores.add(href);
            storeLinks.push(a);
            if(storeLinks.length>=5)break;
          }
          const productLinks=[];
          const seenProducts=new Set();
          for(const a of nodes('a[href]')) {
            const label=cleanText(a.innerText||a.textContent);
            const href=safeURL(a.href);
            const className=typeof a.className==='string'?a.className:'';
            const card=a.closest('[class*="product"],[class*="goods"],[class*="item-card"]');
            const cardClass=card&&typeof card.className==='string'?card.className:'';
            const rawHref=(a.getAttribute('href')||'').toLowerCase();
            const productEvidence=/product|goods|item-card/i.test(className+' '+cardClass)||['/product/','/products/','/item/','/items/'].some(part=>rawHref.includes(part))||/[?&](?:itemId|productId|sku)=/i.test(rawHref);
            const isStoreLink=rawHref.includes('/shop/')||/storeCard_/i.test(className);
            if(!productEvidence||isStoreLink||label.length<12||!href||seenProducts.has(href))continue;
            if(/voucher|quảng cáo|đăng nhập|đăng ký/i.test(label))continue;
            seenProducts.add(href);
            productLinks.push(a);
            if(productLinks.length>=5)break;
          }
          const headings=nodes('h1,h2,[role="heading"]').slice(0,3);
          const prices=nodes('[class*="price"],[data-price]').filter(e=>/[0-9]/.test(cleanText(e.innerText||e.textContent))).slice(0,4);
          const storeMarkers=nodes('[class*="shop-name"],[class*="seller-name"],[class*="store-name"],[class*="shopName"],[class*="sellerName"]').slice(0,3);
          const storeSearch=searchFields.some(field=>/tìm trong cửa hàng/i.test(field.placeholder));
          const visiblePageText=cleanText(document.body?.innerText||'').slice(0,6000);
          const storeHeaderEvidence=[
            /gian hàng chính hãng/i.test(visiblePageText)?'official_store_label':null,
            /theo dõi/i.test(visiblePageText)?'follow_label':null,
            /cửa hàng\\s+\\d+\\s*năm/i.test(visiblePageText)?'store_age_label':null
          ].filter(Boolean);
          const isStorePage=path.startsWith('/shop/')||storeMarkers.length>0||(storeSearch&&storeHeaderEvidence.length>=2);
          let screenType='Chưa nhận diện';
          if(missionNodes.length) screenType='Danh sách nhiệm vụ';
          else if(storeLinks.length>=1) screenType='Danh sách gian hàng';
          else if(isStorePage) screenType='Gian hàng';
          else if(headings.some(e=>e.tagName.toLowerCase()==='h1')&&prices.length>0&&productLinks.length<=1) screenType='Chi tiết sản phẩm';
          else if(searchFields.length>0&&productLinks.length>0) screenType='Kết quả tìm kiếm';
          else if(productLinks.length>=2) screenType='Danh sách sản phẩm';
          const structureSummary={
            document_root:document.documentElement?.tagName?.toLowerCase()||null,
            body_children:Array.from(document.body?.children||[]).slice(0,12).map(e=>({
              tag:e.tagName.toLowerCase(),
              id:cleanText(e.id||'').slice(0,60),
              class:cleanText(typeof e.className==='string'?e.className:'').slice(0,100)
            })),
            counts:{
              elements:document.getElementsByTagName('*').length,
              visible_elements:nodes('body *').length,
              anchors:nodes('a[href]').length,
              buttons:nodes('button,[role="button"]').length,
              form_controls:document.querySelectorAll('input,select,textarea').length,
              mission_cards:allMissionNodes.length
            }
          };
          const missionCandidates=missionNodes.slice(0,40).map(card=>{
            const wrapper=card.closest('li.mission-item-wrapper')||card.parentElement;
            const controls=Array.from((wrapper||card).querySelectorAll('a[href],button,[role="button"],[tabindex],[onclick]'))
              .filter(rendered).slice(0,4).map(control=>({
                tag:control.tagName.toLowerCase(),
                text:cleanText(control.innerText||control.textContent||control.getAttribute('aria-label')).slice(0,100),
                path:selectorPath(control),
                href:control.tagName.toLowerCase()==='a'?safeURL(control.href):'',
                onclick_present:control.hasAttribute('onclick')
              }));
            return {
              title:cleanText(card.innerText||card.textContent).slice(0,180),
              path:selectorPath(card),
              wrapper_path:wrapper?selectorPath(wrapper):null,
              controls
            };
          });
          const interactiveElements=nodes('a[href],button,[role="button"],[role="link"],[tabindex],[onclick],input,select,textarea')
            .slice(0,60).map(e=>{
              const item=describe(e);
              const parentMission=e.closest('.mission-item-center');
              if(parentMission)item.mission_context=cleanText(parentMission.innerText||parentMission.textContent).slice(0,140);
              const safeData={};
              Array.from(e.attributes).filter(a=>a.name.startsWith('data-')&&!/(token|auth|session|user|phone|email|password)/i.test(a.name)).slice(0,6)
                .forEach(a=>safeData[a.name]=cleanText(a.value).slice(0,80));
              if(Object.keys(safeData).length)item.data_attributes=safeData;
              item.interaction_evidence={
                tag:e.tagName.toLowerCase(),
                role:e.getAttribute('role')||null,
                tabindex:e.getAttribute('tabindex'),
                onclick_present:e.hasAttribute('onclick'),
                href_present:e.tagName.toLowerCase()==='a'&&!!e.getAttribute('href')
              };
              return item;
            });
          if(screenType==='Chưa nhận diện') screenType='Tab Web (chưa phân loại)';
          const missionItems=screenType==='Danh sách nhiệm vụ'
            ? missionNodes.map(card=>{
                const wrapper=card.closest('li.mission-item-wrapper')||(()=>{
                  let node=card;
                  for(let depth=0;depth<3&&node.parentElement;depth++){
                    const parent=node.parentElement;
                    if(parent.querySelectorAll('.mission-item-center').length!==1)break;
                    node=parent;
                  }
                  return node;
                })();
                const wrapperClass=typeof wrapper.className==='string'?wrapper.className:'';
                const wrapperInfo={
                  tag:wrapper.tagName.toLowerCase(),
                  class:cleanText(wrapperClass).slice(0,120),
                  selector:selectorPath(wrapper)
                };
                const childSummary=Array.from(wrapper.children).slice(0,8).map(child=>({
                  tag:child.tagName.toLowerCase(),
                  class:cleanText(typeof child.className==='string'?child.className:'').slice(0,100),
                  text:cleanText(child.innerText||child.textContent).slice(0,70)
                }));
                const selector='a,button,[role="button"],[tabindex],[onclick],.mission-item-btn-claim,.mission-item-btn-go,.mission-item-btn';
                const candidates=Array.from(wrapper.querySelectorAll(selector));
                if(card.matches(selector))candidates.unshift(card);
                if(wrapper.matches(selector))candidates.unshift(wrapper);
                const seenControls=new Set();
                const controls=candidates.filter(control=>{
                  if(!rendered(control)||seenControls.has(control))return false;
                  seenControls.add(control);
                  return true;
                }).slice(0,4).map(control=>{
                  const detail=describe(control);
                  const rawHref=control.getAttribute('href')||control.closest('a[href]')?.getAttribute('href')||'';
                  const href=safeURL(rawHref);
                  const rawText=cleanText(control.innerText||control.textContent||control.getAttribute('aria-label')||control.getAttribute('title'));
                  const marker=(String(control.className||'')+' '+rawText).toLowerCase();
                  const isClaim=/claim|nhận/.test(marker);
                  detail.mission_name=cleanText(card.innerText||card.textContent).slice(0,140);
                  detail.control_type=isClaim?'claim':(/go|thực hiện|làm ngay|đi ngay|xem ngay|bắt đầu|tham gia/.test(marker)?'execute':'interactive');
                  detail.control_selector=selectorPath(control);
                  detail.onclick_present=control.hasAttribute('onclick');
                  const data={};
                  Array.from(control.attributes).filter(a=>a.name.startsWith('data-')).slice(0,8)
                    .forEach(a=>data[a.name]=cleanText(a.value).slice(0,100));
                  if(Object.keys(data).length)detail.data_attributes=data;
                  if(href){
                    detail.href=href;
                    detail.destination_type='href';
                    detail.destination_url=href;
                    detail.destination_status='href_available_navigation_not_verified';
                  }else{
                    detail.destination_type=detail.onclick_present?'javascript_handler':'unknown_or_delegated';
                    detail.destination_status='requires_user_click_observation';
                  }
                  return detail;
                });
                return {
                  item:describe(card),
                  wrapper:wrapperInfo,
                  wrapper_children:childSummary,
                  controls:controls,
                  control_status:controls.length?'controls_found':'control_not_found'
                };
              }) : [];
          const productItems=(screenType==='Danh sách sản phẩm'||screenType==='Kết quả tìm kiếm')
            ? productLinks.slice(0,5).map(describe) : [];
          const storeItems=screenType==='Danh sách gian hàng'
            ? storeLinks.slice(0,5).map(describe) : [];
          const detailActions=screenType==='Chi tiết sản phẩm'
            ? nodes('button,[role="button"],a').filter(e=>/mua ngay|thêm vào giỏ|nhận xu|follow|theo dõi/i.test(cleanText(e.innerText||e.getAttribute('aria-label')))).slice(0,4).map(describe) : [];
          const payload={
            screen_type:screenType,
            page_title:cleanText(document.title),
            source_url:safeURL(location.href),
            ready_state:document.readyState,
            structure_summary:structureSummary,
            mission_candidates:missionCandidates,
            interactive_elements:interactiveElements
          };
          if(missionItems.length) {
            payload.source_url=safeURL(location.href);
            payload.mission_count=allMissionNodes.length;
            payload.mission_items=missionItems;
            payload.mission_items_truncated=allMissionNodes.length>missionNodes.length;
          }
          if(productItems.length) payload.product_items=productItems;
          if(storeItems.length) payload.store_items=storeItems;
          if(screenType==='Gian hàng') {
            payload.store_page={
              url:safeURL(location.href),
              recognition_evidence:path.startsWith('/shop/')?'shop_path':(storeMarkers.length?'store_marker':'store_search_and_header')
            };
          }
          if(screenType==='Kết quả tìm kiếm'&&searchFields.length) payload.search_fields=searchFields;
          if(detailActions.length) payload.detail_actions=detailActions;
          return payload;
        })();
        """

        webView.evaluateJavaScript(script) { [weak self] result, error in
            guard let self, self.domCaptureModeEnabled else { return }
            if let error {
                self.appendDOMCaptureError("Không đọc được nội dung trang Lazada: " + error.localizedDescription)
                return
            }
            guard let payload = result as? [String: Any] else {
                self.appendDOMCaptureError("Nội dung trang không trả về dữ liệu hợp lệ")
                return
            }
            if let captureError = payload["capture_error"] as? String {
                let diagnostic = payload["diagnostic"] as? [String: Any]
                self.appendDOMCaptureError(captureError, details: diagnostic.map { ["diagnostic": $0] } ?? [:])
                return
            }
            guard let screenType = payload["screen_type"] as? String else {
                self.appendDOMCaptureError("DOM không xác định được loại màn hình")
                return
            }
            self.domCaptureSequence += 1
            let record: [String: Any] = [
                "event_id": String(format: "DOM-%03d", self.domCaptureSequence),
                "session_id": self.domCaptureSessionID,
                "captured_at": ISO8601DateFormatter().string(from: Date()),
                "screen_type": screenType,
                "page": payload
            ]
            self.domCaptureRecords.append(record)
            if self.domCaptureRecords.count > 40 { self.domCaptureRecords.removeFirst(self.domCaptureRecords.count - 40) }
            self.refreshLog()
        }
    }

    private func appendDOMCaptureError(_ message: String, details: [String: Any] = [:]) {
        guard domCaptureModeEnabled else { return }
        domCaptureSequence += 1
        var record: [String: Any] = [
            "event_id": String(format: "DOM-%03d", domCaptureSequence),
            "session_id": domCaptureSessionID,
            "captured_at": ISO8601DateFormatter().string(from: Date()),
            "capture_error": message
        ]
        details.forEach { record[$0.key] = $0.value }
        domCaptureRecords.append(record)
        if domCaptureRecords.count > 40 { domCaptureRecords.removeFirst(domCaptureRecords.count - 40) }
        refreshLog()
    }

    @objc private func backTapped() {
        stopObserver()
        sessionActive = false
        automationEnabled = false
        resetAutomationPosition()
        saveState()
        onBack?()
    }

    @objc private func closeTapped() {
        stopObserver()
        sessionActive = false
        automationEnabled = false
        resetAutomationPosition()
        saveState()
        onClose?()
    }

    @objc private func movePanned(_ gesture: UIPanGestureRecognizer) {
        guard let parent = superview else { return }
        switch gesture.state {
        case .began:
            moveStartFrame = frame
            moveStartedTucked = isTuckedToEdge
        case .changed:
            let delta = gesture.translation(in: parent)
            var next = frame
            next.origin.x += delta.x
            next.origin.y += delta.y
            next.origin.y = max(0, min(next.origin.y, max(0, parent.bounds.height - next.height)))
            if moveStartedTucked {
                next.origin.x = max(-next.width + 24, min(next.origin.x, parent.bounds.width - 24))
            } else {
                next.origin.x = max(0, min(next.origin.x, max(0, parent.bounds.width - next.width)))
            }
            frame = next
            gesture.setTranslation(.zero, in: parent)
        case .ended, .cancelled, .failed:
            if moveStartedTucked {
                if abs(frame.minX - moveStartFrame.minX) > 40 {
                    isTuckedToEdge = false
                    let restoredWidth = expandedFrame.width > 0 ? expandedFrame.width : 280
                    let restoredHeight = expandedFrame.height > 0 ? expandedFrame.height : 420
                    let y = max(0, min(frame.minY, parent.bounds.height - restoredHeight))
                    frame = CGRect(x: tuckedToLeft ? 12 : max(12, parent.bounds.width - restoredWidth - 12),
                                   y: y, width: restoredWidth, height: restoredHeight)
                    layer.cornerRadius = 24
                    setExpandedContentHidden(false)
                } else {
                    frame.origin.x = tuckedToLeft ? -frame.width + 24 : parent.bounds.width - 24
                }
            } else {
                let edgeDistance = min(frame.minX, parent.bounds.width - frame.maxX)
                let draggedHorizontally = abs(frame.minX - moveStartFrame.minX) > 24
                if draggedHorizontally && edgeDistance <= 12 {
                    tuckToEdge(left: frame.midX < parent.bounds.midX, in: parent)
                }
            }
            moveStartedTucked = false
        default:
            break
        }
    }

    private func setExpandedContentHidden(_ hidden: Bool) {
        [headerView, logTitleLabel, logView, copyButton, clearButton, resizeHandle, domModeButton].forEach {
            $0.isHidden = hidden
        }
        let hideAutomationControls = hidden || domCaptureModeEnabled
        [statusLabel, progressLabel, progressView, processTitleLabel, processLabel,
         startButton, stopButton, startCaption, stopCaption].forEach {
            $0.isHidden = hideAutomationControls
        }
        domScopeLabel.isHidden = hidden || !domCaptureModeEnabled
        domCaptureButton.isHidden = hidden || !domCaptureModeEnabled
        tuckHandle.isHidden = !hidden
    }

    private func tuckToEdge(left: Bool, in parent: UIView) {
        expandedFrame = frame
        tuckedToLeft = left
        isTuckedToEdge = true
        let size: CGFloat = 56
        let targetX = left ? -size + 24 : parent.bounds.width - 24
        let targetY = max(0, min(frame.minY, parent.bounds.height - size))
        setExpandedContentHidden(true)
        UIView.animate(withDuration: 0.28, delay: 0, options: [.beginFromCurrentState, .allowUserInteraction]) {
            self.frame = CGRect(x: targetX, y: targetY, width: size, height: size)
            self.layer.cornerRadius = 18
        }
    }

    @objc private func resizePanned(_ gesture: UIPanGestureRecognizer) {
        guard let parent = superview else { return }
        switch gesture.state {
        case .began:
            resizeStartFrame = frame
            resizeStartPoint = gesture.location(in: parent)
        case .changed:
            let point = gesture.location(in: parent)
            let width = max(minWidth, min(resizeStartFrame.width + point.x - resizeStartPoint.x,
                                          parent.bounds.width - resizeStartFrame.origin.x))
            let height = max(minHeight, min(resizeStartFrame.height + point.y - resizeStartPoint.y,
                                            parent.bounds.height - resizeStartFrame.origin.y))
            frame = CGRect(x: resizeStartFrame.origin.x, y: resizeStartFrame.origin.y, width: width, height: height)
            expandedFrame = frame
        default:
            break
        }
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        true
    }
}