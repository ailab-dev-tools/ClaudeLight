import Foundation
import Combine
import UserNotifications

final class PeakHoursService: ObservableObject {
    @Published var isPeak: Bool = false
    @Published var timeUntilChange: TimeInterval = 0
    @Published var currentStatusText: String = ""
    @Published var notifyOnOffPeak: Bool = false {
        didSet {
            if notifyOnOffPeak {
                requestNotificationPermission()
            }
        }
    }

    private var timer: Timer?
    private var previousIsPeak: Bool?

    // FIX 5: Fallback instead of fatalError
    private let ptTimeZone: TimeZone = {
        if let tz = TimeZone(identifier: "America/Los_Angeles") {
            return tz
        }
        return TimeZone(secondsFromGMT: -28800)! // UTC-8 fallback
    }()

    private var ptCalendar: Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = ptTimeZone
        return cal
    }

    private static let peakStartHour = 5
    private static let peakEndHour = 11

    // FIX 7: Static DateFormatter with timezone set once at init
    private static let ptTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        formatter.timeZone = TimeZone(identifier: "America/Los_Angeles")
            ?? TimeZone(secondsFromGMT: -28800)!
        return formatter
    }()

    init() {
        update()
        // FIX 4: Ensure timer is scheduled on main RunLoop
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.timer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
                self?.update()
            }
            RunLoop.main.add(self.timer!, forMode: .common)
        }
    }

    deinit {
        timer?.invalidate()
    }

    private func update() {
        let now = Date()
        let cal = ptCalendar
        let weekday = cal.component(.weekday, from: now)
        let hour = cal.component(.hour, from: now)

        let isWeekday = (2...6).contains(weekday)
        let isInPeakWindow = hour >= Self.peakStartHour && hour < Self.peakEndHour

        let newIsPeak = isWeekday && isInPeakWindow
        isPeak = newIsPeak

        // FIX 2: Pass currentlyPeak as parameter instead of reading self.isPeak
        timeUntilChange = computeTimeUntilChange(now: now, cal: cal, weekday: weekday, hour: hour, isWeekday: isWeekday, currentlyPeak: newIsPeak)

        let h = Int(timeUntilChange) / 3600
        let m = (Int(timeUntilChange) % 3600) / 60

        if newIsPeak {
            currentStatusText = "Off-peak in \(h)h \(m)m"
        } else {
            currentStatusText = "Peak starts in \(h)h \(m)m"
        }

        // FIX 8: Send notification when transitioning from peak to off-peak
        if let prev = previousIsPeak, prev && !newIsPeak && notifyOnOffPeak {
            sendOffPeakNotification()
        }
        previousIsPeak = newIsPeak
    }

    // FIX 2: Added currentlyPeak parameter
    private func computeTimeUntilChange(now: Date, cal: Calendar, weekday: Int, hour: Int, isWeekday: Bool, currentlyPeak: Bool) -> TimeInterval {
        if currentlyPeak {
            return timeUntil(hour: Self.peakEndHour, onDate: now, now: now, cal: cal)
        }

        if isWeekday && hour < Self.peakStartHour {
            return timeUntil(hour: Self.peakStartHour, onDate: now, now: now, cal: cal)
        }

        let nextWeekdayDate = nextWeekday(after: now, cal: cal, currentWeekday: weekday, currentHour: hour, isWeekday: isWeekday)
        return timeUntil(hour: Self.peakStartHour, onDate: nextWeekdayDate, now: now, cal: cal)
    }

    // FIX 1: Use `now` parameter instead of Date()
    private func timeUntil(hour: Int, onDate date: Date, now: Date, cal: Calendar) -> TimeInterval {
        var components = cal.dateComponents([.year, .month, .day], from: date)
        components.hour = hour
        components.minute = 0
        components.second = 0
        guard let target = cal.date(from: components) else { return 0 }
        return max(0, target.timeIntervalSince(now))
    }

    private func nextWeekday(after date: Date, cal: Calendar, currentWeekday: Int, currentHour: Int, isWeekday: Bool) -> Date {
        var daysToAdd: Int

        if isWeekday && currentHour >= Self.peakEndHour {
            if currentWeekday == 6 {
                daysToAdd = 3
            } else {
                daysToAdd = 1
            }
        } else {
            switch currentWeekday {
            case 7: // Saturday
                daysToAdd = 2
            case 1: // Sunday
                daysToAdd = 1
            default:
                daysToAdd = 1
            }
        }

        guard let next = cal.date(byAdding: .day, value: daysToAdd, to: cal.startOfDay(for: date)) else {
            return date
        }
        return next
    }

    // FIX 7: Use static formatter (timezone set once at init)
    var currentPTTimeString: String {
        return Self.ptTimeFormatter.string(from: Date())
    }

    // MARK: - FIX 8: Notifications

    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, error in
            if let error = error {
                print("ClaudeLight: Notification permission error: \(error.localizedDescription)")
            }
        }
    }

    private func sendOffPeakNotification() {
        let content = UNMutableNotificationContent()
        content.title = "ClaudeLight"
        content.body = "Off-peak started. Full speed ahead! 🟢"
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: "claudelight-offpeak-\(UUID().uuidString)",
            content: content,
            trigger: nil // deliver immediately
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("ClaudeLight: Failed to send notification: \(error.localizedDescription)")
            }
        }
    }
}
