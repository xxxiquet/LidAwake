import AppKit
import Darwin
import IOKit.ps
import ServiceManagement

// MARK: - Localization
enum Language: String, CaseIterable {
    case en, ru
    case zh = "zh-Hans"
    static let key = "interfaceLanguage"
    static func preferred(_ languages: [String]) -> Language {
        for code in languages {
            switch code.split(separator: "-").first {
            case "ru": return .ru
            case "zh": return .zh
            case "en": return .en
            default: continue
            }
        }
        return .en
    }

    static var current =
        Language(rawValue: UserDefaults.standard.string(forKey: key) ?? "")
        ?? preferred(Locale.preferredLanguages)

    var name: String {
        switch self {
        case .en: return "English"
        case .ru: return "Русский"
        case .zh: return "简体中文"
        }
    }
}

struct Phrase {
    let ru, en, zh: String
    init(_ ru: String, _ en: String, _ zh: String) {
        self.ru = ru
        self.en = en
        self.zh = zh
    }

    static let ac = Phrase("От сети", "Plugged in", "接通电源")
    static let battery = Phrase("От батареи", "On battery", "使用电池")
    static let unknownPower = Phrase("Питание неизвестно", "Power source unknown", "电源状态未知")
    static let on = Phrase("Включено", "On", "已开启")
    static let off = Phrase("Выключено", "Off", "已关闭")
    static let sleepAllowed = Phrase("Сон разрешен", "Sleep allowed", "允许睡眠")
    static let sleepBlocked = Phrase("Сон отключен", "Sleep disabled", "已禁用睡眠")
    static let unknown = Phrase("Нет данных", "Unavailable", "暂无数据")
    static let more = Phrase("Еще", "More", "更多")
    static let menuHint = Phrase(
        "Автозапуск, язык, справка и выход", "Open at login, language, help and quit", "登录时打开、语言、帮助和退出")
    static let limit = Phrase("Порог заряда", "Battery threshold", "电量阈值")
    static let limitLabel = Phrase("Порог заряда в процентах", "Battery threshold in percent", "电量阈值（百分比）")
    static let limitHint = Phrase(
        "При этом заряде режим от батареи выключится. С закрытой крышкой Mac уснет.",
        "At this level, battery mode turns off. If the lid is closed, your Mac sleeps.",
        "电量降至此值时，电池模式会关闭。若上盖已合上，Mac 将进入睡眠。")
    static let closed = Phrase("Крышка закрыта", "Lid closed", "上盖已合上")
    static let opened = Phrase("Крышка открыта", "Lid open", "上盖已打开")
    static let unknownLid = Phrase("Крышка неизвестна", "Lid state unknown", "上盖状态未知")
    static let login = Phrase("Запускать при входе", "Open at Login", "登录时打开")
    static let loginApproval = Phrase(
        "Разреши запуск LidAwake при входе в Системных настройках.",
        "Allow LidAwake to open at login in System Settings.",
        "请在“系统设置”中允许 LidAwake 在登录时打开。")
    static let loginSettings = Phrase("Открыть настройки", "Open Settings", "打开设置")
    static let removeLogin = Phrase("Отключить автозапуск", "Remove Login Item", "移除登录项")
    static let cancel = Phrase("Отмена", "Cancel", "取消")
    static let loginFailed = Phrase(
        "Не удалось изменить автозапуск. Проверь объекты входа в Системных настройках.",
        "Could not change Open at Login. Check Login Items in System Settings.",
        "无法更改登录时打开设置。请检查“系统设置”中的登录项。")
    static let language = Phrase("Язык", "Language", "语言")
    static let help = Phrase("Справка", "Help", "帮助")
    static let quit = Phrase("Выйти из LidAwake", "Quit LidAwake", "退出 LidAwake")
    static let helpTitle = Phrase("С закрытой крышкой", "With the lid closed", "合上上盖后")
    static let helpBody = Phrase(
        "Выбери питание, при котором Mac не будет засыпать.\n\nПри {limit}% на батарее Mac уснет, если крышка закрыта.\n\nПеред переноской отключи оба режима.",
        "Choose when to keep your Mac awake.\n\nAt {limit}% on battery, your Mac sleeps if the lid is closed.\n\nTurn both modes off before carrying it.",
        "选择需要让 Mac 保持唤醒的供电方式。\n\n使用电池时，若电量降至 {limit}% 且上盖已合上，Mac 将进入睡眠。\n\n携带前请关闭两种模式。")
    static let ok = Phrase("ОК", "OK", "好")
    static let outside = Phrase("Сон отключен вне LidAwake", "Sleep disabled outside LidAwake", "其他程序已禁用睡眠")
    static let readFailed = Phrase(
        "Не удалось проверить настройки сна", "Could not check sleep settings", "无法检查睡眠设置")
    static let activity = Phrase("Контроль заряда и режима сна", "Monitoring battery and sleep", "监测电量和睡眠状态")
    static let failed = Phrase(
        "Ошибка запуска. Режимы выключены", "Could not start. Both modes are off.", "启动失败。两种模式均已关闭。")
    static let interrupted = Phrase(
        "Сеанс прерван. Проверь состояние сна", "Session ended. Check sleep status.", "会话已中断。请检查睡眠状态。")
    static let denied = Phrase(
        "Доступ не получен. Режимы выключены", "Access denied. Both modes are off.", "未获授权。两种模式均已关闭。")
    static let check = Phrase("Проверь запрет сна", "Check sleep status", "检查睡眠状态")
    static let recovery = Phrase(
        "Сон может быть отключен. Оставь Mac на столе. Чтобы вернуть сон, выполни в Терминале",
        "Sleep may still be disabled. Leave your Mac on a desk. To restore sleep, run this command in Terminal",
        "睡眠可能仍被禁用。请将 Mac 放在桌上。要恢复睡眠，请在终端运行以下命令")
    static let low = Phrase("Заряд не выше порога", "Battery at or below threshold", "电量已达到或低于阈值")
    static let reached = Phrase(
        "Порог достигнут. Режим от батареи выключен", "Threshold reached. Battery mode is off.",
        "电量已降至阈值。电池模式已关闭。")
    static let connection = Phrase(
        "Нет связи. Проверь состояние сна", "Connection lost. Check sleep status.", "连接已断开。请检查睡眠状态。")
    static let acHint = Phrase("Не засыпать при питании от сети", "Stay awake when plugged in", "接通电源时保持唤醒")
    static let batteryHint = Phrase("Не засыпать при питании от батареи", "Stay awake on battery", "使用电池时保持唤醒")
    static let chargeHint = Phrase(
        "Проверь уровень заряда и порог", "Check the charge and threshold", "请检查电量和阈值")
    static let ending = Phrase("Завершение сеанса…", "Ending session…", "正在结束会话…")
    static let waiting = Phrase("Ожидание разрешения macOS…", "Waiting for macOS approval…", "正在等待 macOS 授权…")
    static let paused = Phrase(
        "Нет данных о питании. Режим приостановлен", "Power data unavailable. Mode paused.", "无法获取电源信息。模式已暂停。")
    static let unconfirmed = Phrase(
        "Запрет сна пока не подтвержден", "Sleep prevention not yet confirmed", "尚未确认是否已禁用睡眠")
    static let prompt = Phrase(
        "LidAwake будет управлять сном Mac. При низком заряде и закрытой крышке Mac уснет.",
        "Allow LidAwake to manage sleep. Your Mac will sleep if the battery is low and the lid is closed.",
        "允许 LidAwake 管理睡眠。电量低且上盖已合上时，Mac 将进入睡眠。")
}

func tr(_ phrase: Phrase) -> String {
    switch Language.current {
    case .ru: return phrase.ru
    case .en: return phrase.en
    case .zh: return phrase.zh
    }
}

// MARK: - Power state and sleep policy
struct Power {
    let mains: Bool?
    let percent: Int?
    var label: String {
        let name = mains.map { $0 ? tr(.ac) : tr(.battery) } ?? tr(.unknownPower)
        return name + (percent.map { "  ·  \($0)%" } ?? "")
    }
    static func read() -> Power {
        let unknown = Power(mains: nil, percent: nil)
        guard let snapshot = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
            let list = IOPSCopyPowerSourcesList(snapshot)?.takeRetainedValue() as? [CFTypeRef]
        else { return unknown }
        for item in list {
            guard
                let d = IOPSGetPowerSourceDescription(snapshot, item)?.takeUnretainedValue() as? [String: Any],
                d[kIOPSTypeKey] as? String == kIOPSInternalBatteryType
            else { continue }
            let state = d[kIOPSPowerSourceStateKey] as? String
            let mains: Bool? = state == kIOPSACPowerValue ? true : state == kIOPSBatteryPowerValue ? false : nil
            var percent: Int?
            if let n = d[kIOPSCurrentCapacityKey] as? Int, let max = d[kIOPSMaxCapacityKey] as? Int,
                max > 0, (0...max).contains(n)
            {
                percent = n * 100 / max
            }
            return Power(mains: mains, percent: percent)
        }
        return unknown
    }
}
func closedLid() -> Bool? {
    let root = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("IOPMrootDomain"))
    guard root != 0 else { return nil }
    defer { IOObjectRelease(root) }
    return IORegistryEntryCreateCFProperty(root, "AppleClamshellState" as CFString, kCFAllocatorDefault, 0)?
        .takeRetainedValue() as? Bool
}

func sleepDisabled() -> Bool? {
    let p = Process()
    let out = Pipe()
    p.executableURL = URL(fileURLWithPath: "/usr/bin/pmset")
    p.arguments = ["-g"]
    p.standardOutput = out
    do { try p.run() } catch { return nil }
    let data = out.fileHandleForReading.readDataToEndOfFile()
    p.waitUntilExit()
    guard p.terminationStatus == 0 else { return nil }
    for line in String(decoding: data, as: UTF8.self).split(separator: "\n") {
        let fields = line.split(whereSeparator: { $0.isWhitespace })
        if fields.count == 2, fields[0] == "SleepDisabled" {
            return fields[1] == "1" ? true : fields[1] == "0" ? false : nil
        }
    }
    return nil
}

enum Request: String { case on, off, sleep }
struct Policy {
    var ac = false, battery = false
    var limit = 20
    var armed: Bool { ac || battery }
    mutating func decide(_ power: Power, closed: Bool?) -> Request {
        guard let mains = power.mains else { return .off }
        if mains { return ac ? .on : .off }
        guard battery, let percent = power.percent else { return .off }
        if percent > limit { return .on }
        battery = false
        return closed == true ? .sleep : .off
    }
}

// MARK: - Temporary privileged session
// The privileged process only accepts a fixed vocabulary. No command, file
// name or argument received from the UI is evaluated as shell code.
let systemFunctions = #"""
    export LC_ALL=C
    flag() {
      /usr/bin/pmset -g | /usr/bin/awk '$1=="SleepDisabled" && ($2=="1" || $2=="0") {print $2; exit}'
    }
    setFlag() {
      /usr/bin/pmset -a disablesleep "$1" && [[ "$(flag)" == "$1" ]]
    }
    sleepIfClosed() {
      /usr/bin/pmset -g batt | /usr/bin/grep -q "drawing from 'Battery Power'" || return 0
      /usr/sbin/ioreg -r -k AppleClamshellState -d 1 | /usr/bin/grep -q '"AppleClamshellState" = Yes' || return 0
      /usr/bin/pmset sleepnow
    }
    """#
let loopCode = #"""
    owned=0
    restore() {
      if [[ $owned == 1 ]]; then
        setFlag 0 || return 1
        owned=0
      fi
    }
    trap 'restore || exit 9' EXIT
    trap 'exit 8' HUP TERM INT
    while IFS= read -r -t 25 request; do
      case "$request" in
        on)
          if [[ $owned == 0 ]]; then
            [[ "$(flag)" == 0 ]] || exit 4
            owned=1
            setFlag 1 || exit 5
          fi ;;
        off) restore || exit 6 ;;
        sleep)
          restore || exit 6
          [[ "$(flag)" == 0 ]] || exit 4
          sleepIfClosed || exit 7 ;;
        stop) exit 0 ;;
        *) exit 8 ;;
      esac
    done
    """#

func quote(_ word: String) -> String {
    "'" + word.replacingOccurrences(of: "'", with: "'\\''") + "'"
}

final class Session {
    private var listener: Int32 = -1, peer: Int32 = -1
    private var dir = ""
    var connected: Bool { peer >= 0 }
    let task = Process()
    private var source: DispatchSourceRead?
    private var socketPath: String { dir + "/control" }

    init() throws {
        var template = Array("/private/tmp/LidAwake-XXXXXXXXXXXX".utf8CString)
        guard mkdtemp(&template) != nil else { throw POSIXError(.EACCES) }
        dir = String(cString: template)
        listener = socket(AF_UNIX, SOCK_STREAM, 0)
        guard listener >= 0 else { throw POSIXError(.ENOTSOCK) }
        guard fcntl(listener, F_SETFD, FD_CLOEXEC) != -1,
            fcntl(listener, F_SETFL, O_NONBLOCK) != -1
        else { throw POSIXError(.EIO) }
        var addr = sockaddr_un()
        addr.sun_family = sa_family_t(AF_UNIX)
        let bytes = Array(socketPath.utf8) + [UInt8(0)]
        guard bytes.count <= MemoryLayout.size(ofValue: addr.sun_path) else { throw POSIXError(.ENAMETOOLONG) }
        addr.sun_len = UInt8(bytes.count + 2)
        withUnsafeMutableBytes(of: &addr.sun_path) { $0.copyBytes(from: bytes) }
        let length = socklen_t(addr.sun_len)
        let bound = withUnsafePointer(to: &addr) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) { bind(listener, $0, length) }
        }
        guard bound == 0, listen(listener, 1) == 0 else { throw POSIXError(.EACCES) }
    }
    func start(
        simulated: Bool = false, ready: @escaping () -> Void,
        ended: @escaping (Int32) -> Void
    ) throws {
        let control = DispatchSource.makeReadSource(fileDescriptor: listener, queue: .main)
        // The dispatch source owns this descriptor until its cancellation handler runs.
        let listeningFD = listener
        control.setCancelHandler { close(listeningFD) }
        source = control
        control.setEventHandler { [weak self] in
            guard let self, self.listener >= 0 else { return }
            let fd = accept(self.listener, nil, nil)
            guard fd >= 0 else { return }
            var uid = uid_t.max
            var gid = gid_t.max
            guard getpeereid(fd, &uid, &gid) == 0, uid == (simulated ? getuid() : 0) else {
                close(fd)
                return
            }
            self.peer = fd
            _ = fcntl(fd, F_SETFL, O_NONBLOCK)
            _ = fcntl(fd, F_SETFD, FD_CLOEXEC)
            var yes: Int32 = 1
            _ = setsockopt(fd, SOL_SOCKET, SO_NOSIGPIPE, &yes, 4)
            self.closeListener()
            ready()
        }
        control.resume()
        let code =
            (simulated ? fakeFunctions : systemFunctions) + "\n" + loopCode
            + " < <(/usr/bin/nc -d -U " + quote(socketPath) + ")\n"
        let cmd =
            "/usr/bin/env -i PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C /bin/bash --noprofile --norc -c "
            + quote(code)
        let authorization = simulated ? "" : " with administrator privileges with prompt (item 2 of argv)"
        task.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        task.arguments = [
            "-e", "on run argv", "-e", "with timeout of 31536000 seconds",
            "-e", "do shell script (item 1 of argv)" + authorization + " without altering line endings",
            "-e", "end timeout", "-e", "end run", cmd, tr(.prompt),
        ]
        task.terminationHandler = { process in
            let status = process.terminationStatus
            DispatchQueue.main.async { ended(status) }
        }
        try task.run()
    }
    func sendRequest(_ request: Request) -> Bool {
        guard connected else { return false }
        let data = Array((request.rawValue + "\n").utf8)
        return data.withUnsafeBytes { Darwin.send(peer, $0.baseAddress, $0.count, 0) == $0.count }
    }
    private func closeListener() {
        if let source { source.cancel() } else if listener >= 0 { close(listener) }
        source = nil
        listener = -1
        if !dir.isEmpty {
            unlink(socketPath)
            rmdir(dir)
            dir = ""
        }
    }
    func finish() {
        closeListener()
        if peer >= 0 {
            close(peer)
            peer = -1
        }
    }
    deinit { finish() }
}

// MARK: - Open at login
// macOS is the only source of truth. No registration on launch or when building the menu.
protocol LoginItem {
    var status: SMAppService.Status { get }
    func register() throws
    func unregister() throws
}
extension SMAppService: LoginItem {}

enum LoginResult: Equatable { case changed, needsApproval, failed }

func changeLogin(_ item: LoginItem, enable: Bool) -> LoginResult {
    let desired: SMAppService.Status = enable ? .enabled : .notRegistered
    if item.status == desired { return .changed }
    if enable && item.status == .requiresApproval { return .needsApproval }
    do {
        if enable { try item.register() } else { try item.unregister() }
    } catch {
        if enable && item.status == .requiresApproval { return .needsApproval }
        return .failed
    }
    let status = item.status
    if enable && status == .requiresApproval { return .needsApproval }
    return status == desired ? .changed : .failed
}

// MARK: - Offline tests
let fakeFunctions = #"""
    state=0
    flag() { echo "$state"; }
    setFlag() { state="$1"; echo "set:$1"; }
    sleepIfClosed() { echo sleep; }
    """#

func tests() throws {
    final class MockLogin: LoginItem {
        var status = SMAppService.Status.notRegistered
        var next = SMAppService.Status.enabled
        var calls = 0
        func register() throws {
            calls += 1
            if next == .notFound { throw CocoaError(.fileNoSuchFile) }
            status = next
        }
        func unregister() throws { calls += 1; status = .notRegistered }
    }
    let login = MockLogin()
    precondition(changeLogin(login, enable: true) == .changed && login.status == .enabled)
    precondition(changeLogin(login, enable: true) == .changed && login.calls == 1)
    precondition(changeLogin(login, enable: false) == .changed && login.status == .notRegistered)
    login.next = .requiresApproval
    precondition(changeLogin(login, enable: true) == .needsApproval)
    precondition(changeLogin(login, enable: true) == .needsApproval && login.calls == 3)
    precondition(changeLogin(login, enable: false) == .changed && login.status == .notRegistered)
    login.next = .notFound
    precondition(changeLogin(login, enable: true) == .failed && login.status == .notRegistered)
    login.next = .notRegistered
    precondition(changeLogin(login, enable: true) == .failed)
    print("Simulated login item checks passed")
    precondition(Language.preferred(["ru-RU"]) == .ru)
    precondition(Language.preferred(["zh-Hans-CN"]) == .zh)
    precondition(Language.preferred(["fr-FR", "en-GB"]) == .en)
    precondition(Language.preferred([]) == .en)
    let ac = Power(mains: true, percent: 5)
    let bat = Power(mains: false, percent: 21)
    let low = Power(mains: false, percent: 20)
    for a in [true, false] {
        for b in [true, false] {
            var policy = Policy(ac: a, battery: b)
            precondition(policy.decide(ac, closed: true) == (a ? .on : .off))
            precondition(policy.decide(bat, closed: true) == (b ? .on : .off))
            precondition(policy.decide(.init(mains: nil, percent: nil), closed: true) == .off)
            precondition(policy.decide(.init(mains: false, percent: nil), closed: true) == .off)
            precondition(policy.decide(low, closed: true) == (b ? .sleep : .off))
            precondition(policy.decide(low, closed: true) == .off && !policy.battery && policy.ac == a)
            precondition(policy.decide(ac, closed: true) == (a ? .on : .off))
        }
    }
    for limit in 10...50 {
        for lid in [true, false, nil] as [Bool?] {
            var p = Policy(ac: false, battery: true, limit: limit)
            precondition(p.decide(.init(mains: false, percent: limit + 1), closed: lid) == .on)
            precondition(
                p.decide(.init(mains: false, percent: limit - 1), closed: lid) == (lid == true ? .sleep : .off))
            precondition(!p.armed)
        }
    }
    print("Power policy and language tests passed")
}

func testSession() throws {
    let session = try Session()
    let output = Pipe()
    session.task.standardOutput = output
    try session.start(
        simulated: true,
        ready: {
            for request: Request in [.on, .on, .off, .on, .sleep, .on] {
                precondition(session.sendRequest(request))
            }
            session.finish()
        },
        ended: { status in
            let log = String(decoding: output.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
            print("Simulated session \(status): \(log)")
            exit(
                status == 0
                    && log.trimmingCharacters(in: .whitespacesAndNewlines)
                        == "set:1\nset:0\nset:1\nset:0\nsleep\nset:1\nset:0"
                    ? 0 : 1)
        })
    DispatchQueue.main.asyncAfter(deadline: .now() + 6) {
        print("Timeout")
        exit(2)
    }
    withExtendedLifetime(session) { RunLoop.main.run() }
}
if CommandLine.arguments.contains("--test") {
    try tests()
    exit(0)
}
if CommandLine.arguments.contains("--test-session") {
    try testSession()
    exit(0)
}
// MARK: - Application icon
func iconset(at path: String) throws {
    for points in [16, 32, 128, 256, 512] {
        for scale in [1, 2] {
            let px = points * scale
            let n = CGFloat(px)
            guard
                let rep = NSBitmapImageRep(
                    bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8, samplesPerPixel: 4,
                    hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
                ), let ctx = NSGraphicsContext(bitmapImageRep: rep)
            else { exit(2) }
            NSGraphicsContext.saveGraphicsState()
            NSGraphicsContext.current = ctx
            ctx.cgContext.scaleBy(x: n / 100, y: n / 100)
            let tile = NSBezierPath(
                roundedRect: NSRect(x: 8, y: 8, width: 84, height: 84), xRadius: 20, yRadius: 20)
            NSGraphicsContext.saveGraphicsState()
            let shadow = NSShadow()
            shadow.shadowBlurRadius = n * 0.035
            shadow.shadowOffset = .init(width: 0, height: -n * 0.02)
            shadow.shadowColor = NSColor.black.withAlphaComponent(0.35)
            shadow.set()
            NSColor.black.setFill()
            tile.fill()
            NSGraphicsContext.restoreGraphicsState()
            tile.addClip()
            func color(_ rgb: Int) -> NSColor {
                NSColor(srgbRed: CGFloat(rgb >> 16) / 255, green: CGFloat(rgb >> 8 & 255) / 255,
                        blue: CGFloat(rgb & 255) / 255, alpha: 1)
            }
            func gradient(_ path: NSBezierPath, _ colors: [Int], angle: CGFloat = 90) {
                NSGradient(colors: colors.map(color))!.draw(in: path, angle: angle)
            }
            func oval(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> NSBezierPath {
                NSBezierPath(ovalIn: NSRect(x: x, y: y, width: w, height: h))
            }
            gradient(tile, [0x23120e, 0x482519, 0x855338], angle: 70)
            color(0x29140e).withAlphaComponent(0.65).setFill()
            oval(22, 18, 57, 8).fill()
            let saucer = NSBezierPath()
            saucer.move(to: .init(x: 19, y: 29))
            saucer.curve(to: .init(x: 81, y: 29), controlPoint1: .init(x: 24, y: 17),
                         controlPoint2: .init(x: 76, y: 17))
            saucer.close()
            gradient(saucer, [0xc78049, 0xffe6c6])
            gradient(oval(19, 25, 62, 8), [0xffe9cf, 0xa85b32])
            color(0x6a321c).withAlphaComponent(0.75).setFill()
            oval(29, 26, 39, 5).fill()
            let handle = NSBezierPath()
            handle.move(to: .init(x: 66, y: 53))
            handle.curve(to: .init(x: 63, y: 36), controlPoint1: .init(x: 85, y: 57),
                         controlPoint2: .init(x: 79, y: 36))
            handle.lineWidth = 5.2
            color(0xffdcaf).setStroke()
            handle.stroke()
            let body = NSBezierPath()
            body.move(to: .init(x: 25, y: 56))
            body.curve(to: .init(x: 47, y: 28), controlPoint1: .init(x: 25, y: 36),
                       controlPoint2: .init(x: 34, y: 28))
            body.curve(to: .init(x: 69, y: 56), controlPoint1: .init(x: 60, y: 28),
                       controlPoint2: .init(x: 69, y: 36))
            body.close()
            gradient(body, [0xe3aa73, 0xfff9ec, 0xffe2b9, 0xd19259], angle: -22)
            gradient(oval(25, 49, 44, 13), [0xffd9a7, 0xfffdf4])
            gradient(oval(28, 51, 38, 9), [0xe79650, 0x713617])
            gradient(oval(30, 51.5, 34, 7), [0x9b4923, 0x391b10])
            for x: CGFloat in [37, 47, 57] {
                let steam = NSBezierPath()
                let top: CGFloat = x == 47 ? 81 : 77
                steam.move(to: .init(x: x, y: 65))
                steam.curve(to: .init(x: x, y: top), controlPoint1: .init(x: x + 5.5, y: 70),
                            controlPoint2: .init(x: x - 5.5, y: top - 5))
                steam.lineWidth = px <= 32 ? 3.7 : 3.1
                steam.lineCapStyle = .round
                color(0xffdfb1).setStroke()
                steam.stroke()
            }
            NSColor.white.withAlphaComponent(0.24).setStroke()
            tile.lineWidth = 1.6
            tile.stroke()
            NSGraphicsContext.restoreGraphicsState()
            let suffix = scale == 1 ? "" : "@2x"
            let url = URL(fileURLWithPath: path).appendingPathComponent("icon_\(points)x\(points)\(suffix).png")
            try rep.representation(using: .png, properties: [:])!.write(to: url)
        }
    }
}
if CommandLine.arguments.count == 3 && CommandLine.arguments[1] == "--iconset" {
    try iconset(at: CommandLine.arguments[2])
    exit(0)
}

// MARK: - Menu bar panel
private let cappuccino = NSColor(srgbRed: 119 / 255, green: 80 / 255, blue: 58 / 255, alpha: 1)
private let foam = NSColor(srgbRed: 1, green: 248 / 255, blue: 236 / 255, alpha: 1)
private let latte = NSColor(srgbRed: 196 / 255, green: 150 / 255, blue: 116 / 255, alpha: 1)
private let pale = NSColor.white.withAlphaComponent(0.95)

private func label(
    _ text: String, _ size: CGFloat, _ weight: NSFont.Weight = .regular, _ color: NSColor = .white
) -> NSTextField {
    let v = NSTextField(labelWithString: text)
    v.font = .systemFont(ofSize: size, weight: weight)
    v.textColor = color
    let edge = NSShadow()
    edge.shadowColor = NSColor.black.withAlphaComponent(0.86)
    edge.shadowBlurRadius = 3
    edge.shadowOffset = NSSize(width: 0, height: -0.5)
    v.shadow = edge
    v.lineBreakMode = .byTruncatingTail
    return v
}

final class Tile: NSButton {
    private let glyph = NSImageView(), mark = NSImageView()
    private(set) var caption: NSTextField
    func translate(_ text: String) {
        caption.stringValue = text
        setAccessibilityLabel(text)
        refresh()
    }
    private var hovered = false
    private var tracker: NSTrackingArea?
    var selected = false { didSet { refresh() } }
    override var isEnabled: Bool { didSet { refresh() } }
    init(_ text: String, symbol: String) {
        caption = label(text, 13, .semibold)
        super.init(frame: NSRect(x: 0, y: 0, width: 121, height: 60))
        isBordered = false
        title = ""
        setButtonType(.momentaryChange)
        setAccessibilityLabel(text)
        wantsLayer = true
        layer?.cornerRadius = 13
        layer?.cornerCurve = .continuous
        layer?.borderWidth = 0.7
        glyph.image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)
        glyph.symbolConfiguration = .init(pointSize: 16, weight: .medium)
        glyph.frame = NSRect(x: 10, y: 8, width: 23, height: 21)
        mark.frame = NSRect(x: 94, y: 10, width: 18, height: 18)
        mark.symbolConfiguration = .init(pointSize: 13, weight: .semibold)
        caption.frame = NSRect(x: 12, y: 33, width: 104, height: 18)
        for v in [glyph, mark, caption] { addSubview(v) }
        refresh()
    }
    required init?(coder: NSCoder) { fatalError() }
    override func hitTest(_ point: NSPoint) -> NSView? { super.hitTest(point) == nil ? nil : self }
    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let tracker { removeTrackingArea(tracker) }
        let area = NSTrackingArea(
            rect: .zero, options: [.inVisibleRect, .mouseEnteredAndExited, .activeAlways], owner: self,
            userInfo: nil)
        addTrackingArea(area)
        tracker = area
    }
    override func mouseEntered(with event: NSEvent) {
        hovered = true
        refresh()
    }
    override func mouseExited(with event: NSEvent) {
        hovered = false
        refresh()
    }
    override func highlight(_ flag: Bool) {
        super.highlight(flag)
        refresh()
    }
    private func refresh() {
        let over = hovered && isEnabled
        let roast = over ? cappuccino.blended(withFraction: 0.08, of: .white) ?? cappuccino : cappuccino
        let fill = selected ? roast : NSColor.black.withAlphaComponent(over ? 0.13 : 0.24)
        layer?.backgroundColor = fill.cgColor
        layer?.borderColor = (selected ? latte : NSColor.white.withAlphaComponent(0.34)).cgColor
        glyph.contentTintColor = selected ? foam : .white
        caption.textColor = selected ? foam : .white
        caption.shadow = nil
        mark.image = NSImage(
            systemSymbolName: selected ? "checkmark.circle.fill" : "circle", accessibilityDescription: nil)
        mark.contentTintColor = selected ? foam : NSColor.white.withAlphaComponent(0.5)
        alphaValue = isEnabled ? (isHighlighted ? 0.78 : 1) : 0.54
        setAccessibilityValue(selected ? tr(.on) : tr(.off))
    }
}

final class ChargeSlider: NSSlider {
    override func draw(_ dirtyRect: NSRect) {
        let edge: CGFloat = 8
        let y = bounds.midY
        let width = bounds.width - 2 * edge
        let x = edge + width * CGFloat((doubleValue - minValue) / (maxValue - minValue))
        let rail = NSRect(x: edge, y: y - 2, width: width, height: 4)
        NSColor.white.withAlphaComponent(0.22).setFill()
        NSBezierPath(roundedRect: rail, xRadius: 2, yRadius: 2).fill()
        latte.setFill()
        NSBezierPath(roundedRect: NSRect(x: edge, y: y - 2, width: x - edge, height: 4), xRadius: 2, yRadius: 2)
            .fill()
        NSColor.white.setFill()
        NSBezierPath(ovalIn: NSRect(x: x - 7, y: y - 7, width: 14, height: 14)).fill()
    }
    override func mouseDown(with event: NSEvent) {
        var next: NSEvent? = event
        while let e = next {
            let fraction = (convert(e.locationInWindow, from: nil).x - 8) / (bounds.width - 16)
            doubleValue = minValue + ((maxValue - minValue) * min(1, max(0, fraction)) / 5).rounded() * 5
            needsDisplay = true
            onPreview?(integerValue)
            if e.type == .leftMouseUp { break }
            next = window?.nextEvent(matching: [.leftMouseDragged, .leftMouseUp])
        }
        sendAction(action, to: target)
    }
    var onPreview: ((Int) -> Void)?
}

final class GlassPanel: NSPanel {
    let ac = Tile(tr(.ac), symbol: "powerplug.fill")
    let battery = Tile(tr(.battery), symbol: "battery.75")
    let slider = ChargeSlider()
    let threshold = label(tr(.limit), 13, .medium)
    let percent = label("20%", 13, .semibold, latte)
    let cup = NSImageView()
    let status = label(tr(.sleepAllowed), 13, .semibold, .white)
    let dot = NSView()
    let surface = NSView()
    let controls = NSView(frame: NSRect(x: 0, y: 0, width: 280, height: 195))
    let foot = label("", 12, .regular, pale)
    let more = NSButton(
        image: NSImage(systemSymbolName: "ellipsis", accessibilityDescription: tr(.more))!, target: nil,
        action: nil)
    override var canBecomeKey: Bool { true }
    override func cancelOperation(_ sender: Any?) { orderOut(nil) }
    init() {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 280, height: 195),
            styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        isOpaque = false
        backgroundColor = .clear
        isReleasedWhenClosed = false
        hasShadow = true
        level = .popUpMenu
        collectionBehavior = [.transient, .moveToActiveSpace, .fullScreenAuxiliary]
        appearance = NSAppearance(named: .darkAqua)
        // Only the background is translucent. Glass materials would tint it again.
        surface.frame = controls.bounds
        surface.autoresizingMask = [.width, .height]
        surface.wantsLayer = true
        surface.layer?.cornerRadius = 21
        surface.layer?.cornerCurve = .continuous
        surface.layer?.masksToBounds = true
        surface.layer?.backgroundColor = NSColor(srgbRed: 0, green: 0, blue: 0, alpha: 0.70).cgColor
        surface.layer?.borderWidth = 0.8
        surface.layer?.borderColor = NSColor.white.withAlphaComponent(0.20).cgColor
        contentView = surface
        surface.addSubview(controls)
        surface.addSubview(foot)
        foot.maximumNumberOfLines = 2
        foot.lineBreakMode = .byWordWrapping
        foot.isHidden = true
        func put(_ v: NSView, _ x: Int, _ y: Int, _ w: Int, _ h: Int) {
            v.frame = NSRect(x: x, y: y, width: w, height: h)
            controls.addSubview(v)
        }
        cup.image = NSImage(systemSymbolName: "cup.and.saucer.fill", accessibilityDescription: "LidAwake")
        cup.symbolConfiguration = .init(pointSize: 17, weight: .medium)
        cup.contentTintColor = latte
        put(cup, 15, 155, 26, 26)
        dot.wantsLayer = true
        dot.layer?.cornerRadius = 3.5
        put(dot, 52, 165, 7, 7)
        put(status, 66, 158, 166, 19)
        more.isBordered = false
        more.wantsLayer = true
        more.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.11).cgColor
        more.layer?.cornerRadius = 13
        more.contentTintColor = .white
        put(more, 240, 155, 26, 26)
        put(ac, 15, 84, 121, 60)
        put(battery, 144, 84, 121, 60)
        put(threshold, 17, 51, 160, 20)
        percent.alignment = .right
        put(percent, 202, 51, 61, 20)
        slider.minValue = 10
        slider.maxValue = 50
        slider.numberOfTickMarks = 9
        slider.allowsTickMarkValuesOnly = true
        slider.isContinuous = false
        slider.onPreview = { [weak self] value in self?.percent.stringValue = "\(value)%" }
        put(slider, 10, 26, 260, 24)
        put(label("10%", 11, .regular, pale), 17, 9, 38, 16)
        let high = label("50%", 11, .regular, pale)
        high.alignment = .right
        put(high, 225, 9, 38, 16)
        translate()
    }
    func translate() {
        ac.translate(tr(.ac))
        battery.translate(tr(.battery))
        threshold.stringValue = tr(.limit)
        more.toolTip = tr(.menuHint)
        more.setAccessibilityLabel(tr(.more))
        slider.setAccessibilityLabel(tr(.limitLabel))
        slider.toolTip = tr(.limitHint)
    }
    func notice(_ text: String) {
        guard text != foot.stringValue else { return }
        foot.stringValue = text
        let extra: CGFloat = text.isEmpty ? 0 : 42
        let top = frame.maxY
        setFrame(NSRect(x: frame.minX, y: top - 195 - extra, width: 280, height: 195 + extra), display: true)
        controls.setFrameOrigin(NSPoint(x: 0, y: extra))
        foot.isHidden = text.isEmpty
        foot.frame = NSRect(x: 17, y: 9, width: 246, height: 34)
    }
    func showBelow(_ button: NSStatusBarButton) {
        guard let w = button.window, let screen = w.screen ?? NSScreen.main else { return }
        let rect = w.convertToScreen(button.convert(button.bounds, to: nil))
        let x = max(
            screen.frame.minX + 6, min(rect.midX - frame.width / 2, screen.frame.maxX - frame.width - 6))
        setFrameTopLeftPoint(NSPoint(x: round(x), y: rect.minY - 5))
        makeKeyAndOrderFront(nil)
    }
}

// MARK: - Application lifecycle
final class App: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private let item: NSStatusItem = {
        // Suggest a position clear of the camera housing. A saved user position takes priority.
        let name = "LidAwakeCup"
        if NSScreen.screens.contains(where: { $0.auxiliaryTopRightArea != nil }) {
            UserDefaults.standard.register(defaults: ["NSStatusItem Preferred Position " + name: 345.0])
        }
        let cup = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        cup.autosaveName = name
        return cup
    }()
    private let panel = GlassPanel()
    private var inMenu = false
    private var clickMonitor: Any?

    private var policy = Policy()
    private var session: Session?
    private var activity: NSObjectProtocol?
    private var source: CFRunLoopSource?
    private var timer: Timer?
    private var message: Phrase?
    private var stopping = false, quitting = false
    private var last: Request?
    private var confirmed: Bool?
    private var lastRead = Date.distantPast
    private var revision = 0

    func applicationDidFinishLaunching(_ notification: Notification) {
        let saved = UserDefaults.standard.integer(forKey: "chargeLimit")
        if (10...50).contains(saved) && saved.isMultiple(of: 5) { policy.limit = saved }

        item.button?.target = self
        item.button?.action = #selector(togglePanel)
        panel.delegate = self
        for tile in [panel.ac, panel.battery] {
            tile.target = self
            tile.action = #selector(toggle(_:))
        }
        panel.more.target = self
        panel.more.action = #selector(showMore)
        panel.slider.target = self
        panel.slider.action = #selector(setLimit(_:))
        if let s = IOPSNotificationCreateRunLoopSource(
            { ptr in
                guard let ptr else { return }
                Unmanaged<App>.fromOpaque(ptr).takeUnretainedValue().update()
            }, Unmanaged.passUnretained(self).toOpaque())?.takeRetainedValue()
        {
            source = s
            CFRunLoopAddSource(CFRunLoopGetMain(), s, .commonModes)
        }
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(wake), name: NSWorkspace.didWakeNotification, object: nil)
        update(forceRead: true)

        // Launch quietly. Open the panel on an explicit click or reopen.
        if CommandLine.arguments.contains("--test-menu") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { [weak self] in
                guard let self else { return }
                precondition(!self.panel.isVisible && self.session == nil && !self.policy.armed)
                self.item.button?.performClick(nil)
                self.testPanel()
            }
        }
    }

    private func show() {
        guard let button = item.button else { return }
        update(forceRead: true)
        panel.showBelow(button)
        if clickMonitor == nil {
            clickMonitor = NSEvent.addGlobalMonitorForEvents(matching: [
                .leftMouseDown, .rightMouseDown, .otherMouseDown,
            ]) { [weak self] _ in
                guard let self, !self.inMenu, self.panel.attachedSheet == nil else { return }
                self.hide()
            }
        }
    }
    private func hide() {
        if let clickMonitor {
            NSEvent.removeMonitor(clickMonitor)
            self.clickMonitor = nil
        }
        panel.orderOut(nil)
    }
    func windowDidResignKey(_ notification: Notification) {
        if !inMenu && panel.attachedSheet == nil && panel.isVisible { hide() }
    }
    @objc private func togglePanel() { panel.isVisible ? hide() : show() }
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        show()
        return true
    }
    @objc private func wake() { update(forceRead: true) }
    @objc private func showMore() {
        inMenu = true
        defer { inMenu = false }
        let menu = makeMenu()
        menu.popUp(positioning: nil, at: NSPoint(x: 0, y: panel.more.bounds.maxY), in: panel.more)
    }

    private func menuIcon(_ symbol: String) -> NSImage? {
        let config = NSImage.SymbolConfiguration(pointSize: 13, weight: .regular)
        return NSImage(systemSymbolName: symbol, accessibilityDescription: nil)?
            .withSymbolConfiguration(config)
    }

    private func makeMenu(loginStatus: SMAppService.Status = SMAppService.mainApp.status) -> NSMenu {
        let menu = NSMenu()
        // Some macOS versions still draw a leading check for .on when the state column is hidden.
        menu.showsStateColumn = false
        let power = Power.read()
        let lid = closedLid().map { $0 ? tr(.closed) : tr(.opened) } ?? tr(.unknownLid)
        menu.addItem(.sectionHeader(title: power.label + "  ·  " + lid))
        let login = NSMenuItem(title: tr(.login), action: #selector(toggleLogin(_:)), keyEquivalent: "")
        login.target = self
        login.representedObject = loginStatus
        let description: Phrase
        switch loginStatus {
        case .enabled:
            description = .on
            login.image = menuIcon("checkmark.circle.fill")
        case .requiresApproval:
            description = .loginApproval
            login.image = menuIcon("minus.circle")
        default:
            description = .off
            login.image = menuIcon("circle")
        }
        login.setAccessibilityLabel(tr(.login) + ", " + tr(description))
        menu.addItem(login)
        let languages = NSMenu()
        for language in Language.allCases {
            let option = NSMenuItem(
                title: language.name, action: #selector(selectLanguage(_:)), keyEquivalent: "")
            option.target = self
            option.representedObject = language.rawValue
            option.state = language == Language.current ? .on : .off
            languages.addItem(option)
        }
        let picker = NSMenuItem(title: tr(.language), action: nil, keyEquivalent: "")
        picker.image = menuIcon("globe")
        picker.submenu = languages
        menu.addItem(picker)
        let help = NSMenuItem(title: tr(.help), action: #selector(showHelp), keyEquivalent: "")
        help.image = menuIcon("questionmark.circle")
        help.target = self
        menu.addItem(help)
        menu.addItem(.separator())
        let quit = NSMenuItem(
            title: tr(.quit), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        quit.image = menuIcon("power.circle")
        quit.target = NSApp
        menu.addItem(quit)
        return menu
    }

    @objc private func toggleLogin(_ sender: NSMenuItem) {
        guard let status = sender.representedObject as? SMAppService.Status else { return }
        setLogin(enabled: status != .enabled)
    }

    private func setLogin(enabled: Bool) {
        let result = changeLogin(SMAppService.mainApp, enable: enabled)
        guard result != .changed else { return }
        let alert = NSAlert()
        alert.messageText = tr(.login)
        if result == .needsApproval {
            alert.informativeText = tr(.loginApproval)
            alert.addButton(withTitle: tr(.loginSettings))
            alert.addButton(withTitle: tr(.removeLogin))
            alert.addButton(withTitle: tr(.cancel)).keyEquivalent = "\u{1b}"
            alert.beginSheetModal(for: panel) { [weak self] response in
                if response == .alertFirstButtonReturn {
                    SMAppService.openSystemSettingsLoginItems()
                } else if response == .alertSecondButtonReturn {
                    self?.setLogin(enabled: false)
                }
            }
        } else {
            alert.informativeText = tr(.loginFailed)
            alert.addButton(withTitle: tr(.loginSettings))
            alert.addButton(withTitle: tr(.cancel)).keyEquivalent = "\u{1b}"
            alert.beginSheetModal(for: panel) { response in
                if response == .alertFirstButtonReturn { SMAppService.openSystemSettingsLoginItems() }
            }
        }
    }

    @objc private func selectLanguage(_ sender: NSMenuItem) {
        guard let code = sender.representedObject as? String,
            let language = Language(rawValue: code)
        else { return }
        Language.current = language
        if !CommandLine.arguments.contains("--test-menu") {
            UserDefaults.standard.set(code, forKey: Language.key)
        }
        panel.translate()
        // Redrawing text must not issue power commands or restart the session.
        draw(Power.read())
    }

    private func helpAlert() -> NSAlert {
        let alert = NSAlert()
        alert.messageText = tr(.helpTitle)
        alert.informativeText = tr(.helpBody).replacingOccurrences(of: "{limit}", with: String(policy.limit))
        alert.addButton(withTitle: tr(.ok))
        return alert
    }
    @objc private func showHelp() {
        helpAlert().beginSheetModal(for: panel)
    }
    @objc private func toggle(_ sender: Tile) {
        guard !stopping, sender.isEnabled else { return }
        if sender === panel.ac { policy.ac.toggle() } else { policy.battery.toggle() }
        message = nil
        update(forceRead: true)
    }
    @objc private func setLimit(_ sender: ChargeSlider) {
        policy.limit = sender.integerValue
        UserDefaults.standard.set(policy.limit, forKey: "chargeLimit")
        message = nil
        update(forceRead: true)
    }

    private func start() {
        guard confirmed == false else {
            policy.ac = false
            policy.battery = false
            message = confirmed == true ? .outside : .readFailed
            return
        }
        do {
            let worker = try Session()
            session = worker
            try worker.start(
                ready: { [weak self] in self?.update(forceRead: true) },
                ended: { [weak self] code in self?.ended(code) })
            activity = ProcessInfo.processInfo.beginActivity(
                options: .userInitiatedAllowingIdleSystemSleep, reason: tr(.activity))
            let timer = Timer(timeInterval: 5, repeats: true) { [weak self] _ in self?.update() }
            self.timer = timer
            RunLoop.main.add(timer, forMode: .common)
        } catch {
            session = nil
            policy.ac = false
            policy.battery = false
            message = .failed
        }
    }

    private func stop() {
        guard session != nil, !stopping else { return }
        stopping = true
        session?.finish()
        timer?.invalidate()
        timer = nil
        revision += 1
    }
    private func ended(_ code: Int32) {
        let expected = stopping
        let connected = session?.connected == true
        session?.finish()
        session = nil
        timer?.invalidate()
        timer = nil
        if let activity { ProcessInfo.processInfo.endActivity(activity) }
        activity = nil
        stopping = false
        last = nil
        revision += 1
        policy.ac = false
        policy.battery = false
        if code != 0 || !expected {
            message = connected || expected ? .interrupted : .denied
        }
        update(forceRead: true)
        if quitting {
            if confirmed != false {
                let alert = NSAlert()
                alert.messageText = tr(.check)
                alert.informativeText = tr(.recovery) + "\n\nsudo pmset -a disablesleep 0"
                alert.addButton(withTitle: tr(.ok))
                alert.runModal()
            }
            NSApp.reply(toApplicationShouldTerminate: true)
        }
    }

    private func update(forceRead: Bool = false) {
        let power = Power.read()
        if forceRead || (session != nil && Date().timeIntervalSince(lastRead) > 25) {
            confirmed = sleepDisabled()
            lastRead = Date()
        }
        if !stopping {
            if policy.armed && session == nil {
                if power.mains == false, let level = power.percent, level <= policy.limit, policy.battery {
                    policy.battery = false
                    message = .low
                }
                if policy.armed { start() }
            }
            if let worker = session, worker.connected {
                let previous = policy.battery
                let request = policy.decide(power, closed: closedLid())
                if previous && !policy.battery { message = .reached }
                if !worker.sendRequest(request) {
                    message = .connection
                    stop()
                } else if request != last {
                    last = request
                    revision += 1
                    let token = revision
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
                        guard let self, self.revision == token else { return }
                        self.update(forceRead: true)
                    }
                }
            }
            if !policy.armed { stop() }
        }
        draw(power)
    }
    private func draw(_ power: Power) {
        let pending = session != nil && session?.connected != true
        let symbol = confirmed == true ? "cup.and.saucer.fill" : "cup.and.saucer"
        let icon = NSImage(systemSymbolName: symbol, accessibilityDescription: "LidAwake")
        icon?.isTemplate = true
        item.button?.image = icon
        if icon == nil { item.button?.title = "LA" }
        let lid = closedLid().map { $0 ? tr(.closed) : tr(.opened) } ?? tr(.unknownLid)

        let text = confirmed.map { $0 ? tr(.sleepBlocked) : tr(.sleepAllowed) } ?? tr(.unknown)
        panel.status.stringValue = text
        panel.status.toolTip = power.label + "  ·  " + lid
        panel.dot.layer?.backgroundColor =
            (confirmed == true ? NSColor.systemGreen : pale.withAlphaComponent(0.52)).cgColor
        item.button?.toolTip = "LidAwake  ·  " + power.label + "\n" + text + "  ·  " + lid
        panel.ac.selected = policy.ac
        panel.battery.selected = policy.battery
        panel.ac.isEnabled = !pending && !stopping
        panel.battery.isEnabled =
            panel.ac.isEnabled && (policy.battery || power.mains == true || (power.percent ?? 0) > policy.limit)
        panel.ac.toolTip = tr(.acHint)
        panel.battery.toolTip = panel.battery.isEnabled ? tr(.batteryHint) : tr(.chargeHint)
        panel.slider.integerValue = policy.limit
        panel.percent.stringValue = "\(policy.limit)%"
        var note = message.map(tr) ?? ""
        if stopping {
            note = tr(.ending)
        } else if pending {
            note = tr(.waiting)
        } else if confirmed == true && session == nil {
            note = tr(.outside)
        } else if policy.armed && (power.mains == nil || (power.mains == false && power.percent == nil)) {
            note = tr(.paused)
        } else if last == .on && confirmed != true {
            note = tr(.unconfirmed)
        }
        panel.notice(note)
    }

    // This test uses fake controls and never starts a privileged session.
    private func testPanel() {
        let p = panel
        precondition(item.isVisible && item.button?.image != nil && p.isVisible && !p.isOpaque)
        precondition(item.autosaveName == "LidAwakeCup")
        if let window = item.button?.window {
            print("Cup frame", window.frame, "visible", window.isVisible)
        }
        precondition(p.backgroundColor.alphaComponent == 0 && p.alphaValue == 1)
        precondition(p.contentView === p.surface && p.controls.alphaValue == 1)
        precondition(p.cup.image != nil && p.cup.contentTintColor == latte)
        precondition(p.percent.textColor == latte)
        guard let fill = p.surface.layer?.backgroundColor,
            let color = NSColor(cgColor: fill)?.usingColorSpace(.sRGB)
        else {
            fatalError("Missing panel background")
        }
        precondition(color.redComponent == 0 && color.greenComponent == 0 && color.blueComponent == 0)
        precondition(abs(color.alphaComponent - 0.70) < 0.0001)
        print("Panel background", color)
        precondition(!p.ac.selected && !p.battery.selected && session == nil)
        precondition(p.ac.frame.height == 60 && !p.ac.frame.intersects(p.battery.frame))
        precondition(p.slider.numberOfTickMarks == 9 && p.slider.integerValue == policy.limit)
        print(
            "Panel", p.frame, "tiles", p.ac.frame, p.battery.frame, "status", p.status.stringValue, "slider",
            p.slider.integerValue)
        item.button?.performClick(nil)
        precondition(!p.isVisible)
        item.button?.performClick(nil)
        precondition(p.isVisible)
        let original = Language.current
        let savedLimit = policy.limit
        let states: [SMAppService.Status] = [.enabled, .requiresApproval, .notRegistered, .notFound]
        for status in states {
            let menu = makeMenu(loginStatus: status)
            let actions = menu.items.filter { !$0.isSeparatorItem && !$0.isSectionHeader }
            precondition(!menu.showsStateColumn && actions.count == 4)
            precondition(actions.allSatisfy { $0.image != nil })
            precondition(actions.allSatisfy { $0.state == .off })
            precondition(actions.first?.representedObject as? SMAppService.Status == status)
            precondition(actions.first { $0.submenu != nil }?.submenu?.showsStateColumn == true)
        }
        print("Menu icon checks passed, login status:", SMAppService.mainApp.status.rawValue)
        for language in Language.allCases + [original] {
            let picker = makeMenu().items.first { $0.submenu != nil }!.submenu!
            let option = picker.items.first { $0.title == language.name }!
            precondition(NSApp.sendAction(option.action!, to: option.target, from: option))
            let menu = makeMenu()
            let login = menu.items.first { $0.action == #selector(toggleLogin(_:)) }!
            precondition(login.title == tr(.login) && login.target === self)
            precondition(login.representedObject as? SMAppService.Status == SMAppService.mainApp.status)
            let chosen = menu.items.first { $0.submenu != nil }!.submenu!.items.filter { $0.state == .on }
            precondition(chosen.count == 1 && chosen[0].title == language.name)
            precondition(Language.current == language && p.ac.caption.stringValue == tr(.ac))
            precondition(p.battery.caption.stringValue == tr(.battery) && p.threshold.stringValue == tr(.limit))
            precondition(menu.items.last?.title == tr(.quit) && p.more.toolTip == tr(.menuHint))
            precondition(p.slider.toolTip == tr(.limitHint))
            for field in [p.ac.caption, p.battery.caption, p.status, p.threshold] {
                precondition(field.intrinsicContentSize.width <= field.frame.width)
            }
            let alert = helpAlert()
            precondition(alert.informativeText.contains("\(savedLimit)%"))
            precondition(alert.messageText == tr(.helpTitle) && alert.buttons[0].title == tr(.ok))
            precondition(session == nil && !policy.armed && policy.limit == savedLimit)
            print(language.name, p.ac.caption.stringValue, p.battery.caption.stringValue, alert.informativeText)
        }
        // Route clicks to a test target. Do not start a power session or write defaults.
        let probe = ControlProbe()
        for button in [p.ac, p.battery] {
            button.target = probe
            button.action = #selector(ControlProbe.click(_:))
            button.isEnabled = true
            button.performClick(nil)
            precondition(button.selected)
            guard let fill = button.layer?.backgroundColor,
                let tile = NSColor(cgColor: fill)?.usingColorSpace(.sRGB)
            else { fatalError() }
            precondition(tile.redComponent > tile.greenComponent && tile.greenComponent > tile.blueComponent)
            precondition(
                abs(cappuccino.redComponent * 255 - 119) < 0.01
                    && abs(cappuccino.greenComponent * 255 - 80) < 0.01
                    && abs(cappuccino.blueComponent * 255 - 58) < 0.01)
        }
        precondition(probe.count == 2)
        p.slider.target = probe
        p.slider.action = #selector(ControlProbe.change(_:))
        for value in stride(from: 10, through: 50, by: 5) {
            p.slider.integerValue = value
            p.slider.sendAction(p.slider.action, to: probe)
            precondition(probe.limit == value)
        }
        p.notice(tr(.reached))
        precondition(p.frame.height == 237)
        p.notice("")
        precondition(p.frame.height == 195)
        draw(Power.read())
        print("Panel checks passed")
        exit(0)
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard session != nil else { return .terminateNow }
        quitting = true
        policy.ac = false
        policy.battery = false
        stop()
        return .terminateLater
    }
}
final class ControlProbe: NSObject {
    var count = 0, limit = 0
    @objc func click(_ sender: Tile) {
        sender.selected.toggle()
        count += 1
    }
    @objc func change(_ sender: ChargeSlider) { limit = sender.integerValue }
}
let app = NSApplication.shared
let delegate = App()
app.setActivationPolicy(.accessory)
app.delegate = delegate
app.run()
