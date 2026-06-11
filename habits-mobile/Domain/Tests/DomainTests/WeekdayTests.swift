import XCTest
@testable import Domain

final class WeekdayTests: XCTestCase {
    
    // MARK: - Raw Value Tests
    
    func testRawValues() throws {
        XCTAssertEqual(Weekday.monday.rawValue, "Mon")
        XCTAssertEqual(Weekday.tuesday.rawValue, "Tue")
        XCTAssertEqual(Weekday.wednesday.rawValue, "Wed")
        XCTAssertEqual(Weekday.thursday.rawValue, "Thu")
        XCTAssertEqual(Weekday.friday.rawValue, "Fri")
        XCTAssertEqual(Weekday.saturday.rawValue, "Sat")
        XCTAssertEqual(Weekday.sunday.rawValue, "Sun")
    }
    
    func testInitFromRawValue() throws {
        XCTAssertEqual(Weekday(rawValue: "Mon"), .monday)
        XCTAssertEqual(Weekday(rawValue: "Tue"), .tuesday)
        XCTAssertEqual(Weekday(rawValue: "Wed"), .wednesday)
        XCTAssertEqual(Weekday(rawValue: "Thu"), .thursday)
        XCTAssertEqual(Weekday(rawValue: "Fri"), .friday)
        XCTAssertEqual(Weekday(rawValue: "Sat"), .saturday)
        XCTAssertEqual(Weekday(rawValue: "Sun"), .sunday)
    }
    
    // MARK: - Date Conversion Tests
    
    func testInitFromDate_SundayFirstLocale() throws {
        // U.S., Canada, Japan, China, Philippines
        // Sunday = 1, Monday = 2, ..., Saturday = 7
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "en_US")
        calendar.firstWeekday = 1 // Sunday
        
        // Create dates for each day of the week
        // January 1, 2023 was a Sunday
        let dateFormatter = DateFormatter()
        dateFormatter.calendar = calendar
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        let sunday = dateFormatter.date(from: "2023-01-01")! // Sunday
        let monday = dateFormatter.date(from: "2023-01-02")! // Monday
        let tuesday = dateFormatter.date(from: "2023-01-03")! // Tuesday
        let wednesday = dateFormatter.date(from: "2023-01-04")! // Wednesday
        let thursday = dateFormatter.date(from: "2023-01-05")! // Thursday
        let friday = dateFormatter.date(from: "2023-01-06")! // Friday
        let saturday = dateFormatter.date(from: "2023-01-07")! // Saturday
        
        XCTAssertEqual(Weekday(from: sunday), .sunday)
        XCTAssertEqual(Weekday(from: monday), .monday)
        XCTAssertEqual(Weekday(from: tuesday), .tuesday)
        XCTAssertEqual(Weekday(from: wednesday), .wednesday)
        XCTAssertEqual(Weekday(from: thursday), .thursday)
        XCTAssertEqual(Weekday(from: friday), .friday)
        XCTAssertEqual(Weekday(from: saturday), .saturday)
    }
    
    func testInitFromDate_MondayFirstLocale() throws {
        // Most of Europe, U.K., Australia, New Zealand, India
        // Monday = 1 (but Calendar.weekday: Sunday = 1, Monday = 2, ...)
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "en_GB") // UK uses Monday-first
        calendar.firstWeekday = 2 // Monday
        
        let dateFormatter = DateFormatter()
        dateFormatter.calendar = calendar
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        // January 1, 2023 was a Sunday
        let sunday = dateFormatter.date(from: "2023-01-01")!
        let monday = dateFormatter.date(from: "2023-01-02")!
        let tuesday = dateFormatter.date(from: "2023-01-03")!
        let wednesday = dateFormatter.date(from: "2023-01-04")!
        let thursday = dateFormatter.date(from: "2023-01-05")!
        let friday = dateFormatter.date(from: "2023-01-06")!
        let saturday = dateFormatter.date(from: "2023-01-07")!
        
        // Weekday enum init uses Calendar.component(.weekday) which is locale-independent
        // Sunday is always 1, Monday is always 2, etc., regardless of firstWeekday
        XCTAssertEqual(Weekday(from: sunday), .sunday)
        XCTAssertEqual(Weekday(from: monday), .monday)
        XCTAssertEqual(Weekday(from: tuesday), .tuesday)
        XCTAssertEqual(Weekday(from: wednesday), .wednesday)
        XCTAssertEqual(Weekday(from: thursday), .thursday)
        XCTAssertEqual(Weekday(from: friday), .friday)
        XCTAssertEqual(Weekday(from: saturday), .saturday)
    }
    
    func testInitFromDate_SaturdayFirstLocale() throws {
        // Iran, parts of Afghanistan, some Middle Eastern countries
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "fa_IR") // Persian (Iran)
        calendar.firstWeekday = 7 // Saturday
        
        let dateFormatter = DateFormatter()
        dateFormatter.calendar = calendar
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        let sunday = dateFormatter.date(from: "2023-01-01")!
        let monday = dateFormatter.date(from: "2023-01-02")!
        let saturday = dateFormatter.date(from: "2023-01-07")!
        
        // Calendar.weekday is still consistent: Sunday = 1, Monday = 2, Saturday = 7
        XCTAssertEqual(Weekday(from: sunday), .sunday)
        XCTAssertEqual(Weekday(from: monday), .monday)
        XCTAssertEqual(Weekday(from: saturday), .saturday)
    }
    
    func testInitFromDate_FridayFirstLocale() throws {
        // Maldives, some Gulf locales
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "dv_MV") // Maldives
        calendar.firstWeekday = 6 // Friday
        
        let dateFormatter = DateFormatter()
        dateFormatter.calendar = calendar
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        let thursday = dateFormatter.date(from: "2023-01-05")!
        let friday = dateFormatter.date(from: "2023-01-06")!
        let saturday = dateFormatter.date(from: "2023-01-07")!
        
        // Calendar.weekday is still: Thursday = 5, Friday = 6, Saturday = 7
        XCTAssertEqual(Weekday(from: thursday), .thursday)
        XCTAssertEqual(Weekday(from: friday), .friday)
        XCTAssertEqual(Weekday(from: saturday), .saturday)
    }
    
    // MARK: - Display Name Tests
    
    func testDisplayName() throws {
        XCTAssertEqual(Weekday.monday.displayName, "Mon")
        XCTAssertEqual(Weekday.tuesday.displayName, "Tue")
        XCTAssertEqual(Weekday.wednesday.displayName, "Wed")
        XCTAssertEqual(Weekday.thursday.displayName, "Thu")
        XCTAssertEqual(Weekday.friday.displayName, "Fri")
        XCTAssertEqual(Weekday.saturday.displayName, "Sat")
        XCTAssertEqual(Weekday.sunday.displayName, "Sun")
    }
    
    func testFullName() throws {
        XCTAssertEqual(Weekday.monday.fullName, "Monday")
        XCTAssertEqual(Weekday.tuesday.fullName, "Tuesday")
        XCTAssertEqual(Weekday.wednesday.fullName, "Wednesday")
        XCTAssertEqual(Weekday.thursday.fullName, "Thursday")
        XCTAssertEqual(Weekday.friday.fullName, "Friday")
        XCTAssertEqual(Weekday.saturday.fullName, "Saturday")
        XCTAssertEqual(Weekday.sunday.fullName, "Sunday")
    }
    
    func testShortName() throws {
        XCTAssertEqual(Weekday.monday.shortName, "M")
        XCTAssertEqual(Weekday.tuesday.shortName, "T")
        XCTAssertEqual(Weekday.wednesday.shortName, "W")
        XCTAssertEqual(Weekday.thursday.shortName, "T")
        XCTAssertEqual(Weekday.friday.shortName, "F")
        XCTAssertEqual(Weekday.saturday.shortName, "S")
        XCTAssertEqual(Weekday.sunday.shortName, "S")
    }
    
    // MARK: - NextWeekday Tests
    
    func testNextWeekday_MondayToFriday() throws {
        let activeDays: [Weekday] = [.monday, .tuesday, .wednesday, .thursday, .friday]
        
        // From Monday -> Tuesday
        XCTAssertEqual(Weekday.nextWeekday(from: .monday, in: activeDays), .tuesday)
        
        // From Tuesday -> Wednesday
        XCTAssertEqual(Weekday.nextWeekday(from: .tuesday, in: activeDays), .wednesday)
        
        // From Wednesday -> Thursday
        XCTAssertEqual(Weekday.nextWeekday(from: .wednesday, in: activeDays), .thursday)
        
        // From Thursday -> Friday
        XCTAssertEqual(Weekday.nextWeekday(from: .thursday, in: activeDays), .friday)
        
        // From Friday (last active day) -> Monday (wrap around)
        XCTAssertEqual(Weekday.nextWeekday(from: .friday, in: activeDays), .monday)
    }
    
    func testNextWeekday_SaturdayToMonday() throws {
        // Test case from user: Saturday with Mon-Fri active should give Monday
        let activeDays: [Weekday] = [.monday, .tuesday, .wednesday, .thursday, .friday]
        
        // From Saturday (not in active days) -> Monday (next active day)
        XCTAssertEqual(Weekday.nextWeekday(from: .saturday, in: activeDays), .monday)
    }
    
    func testNextWeekday_SundayToMonday() throws {
        let activeDays: [Weekday] = [.monday, .tuesday, .wednesday, .thursday, .friday]
        
        // From Sunday (not in active days) -> Monday (next active day)
        XCTAssertEqual(Weekday.nextWeekday(from: .sunday, in: activeDays), .monday)
    }
    
    func testNextWeekday_NonConsecutiveDays() throws {
        let activeDays: [Weekday] = [.monday, .wednesday, .friday]
        
        // From Monday -> Wednesday (skip Tuesday)
        XCTAssertEqual(Weekday.nextWeekday(from: .monday, in: activeDays), .wednesday)
        
        // From Tuesday (not in active) -> Wednesday
        XCTAssertEqual(Weekday.nextWeekday(from: .tuesday, in: activeDays), .wednesday)
        
        // From Wednesday -> Friday
        XCTAssertEqual(Weekday.nextWeekday(from: .wednesday, in: activeDays), .friday)
        
        // From Friday (last) -> Monday (wrap)
        XCTAssertEqual(Weekday.nextWeekday(from: .friday, in: activeDays), .monday)
        
        // From Saturday -> Monday (wrap)
        XCTAssertEqual(Weekday.nextWeekday(from: .saturday, in: activeDays), .monday)
    }
    
    func testNextWeekday_WeekendOnly() throws {
        let activeDays: [Weekday] = [.saturday, .sunday]
        
        // From Monday -> Saturday
        XCTAssertEqual(Weekday.nextWeekday(from: .monday, in: activeDays), .saturday)
        
        // From Friday -> Saturday
        XCTAssertEqual(Weekday.nextWeekday(from: .friday, in: activeDays), .saturday)
        
        // From Saturday -> Sunday
        XCTAssertEqual(Weekday.nextWeekday(from: .saturday, in: activeDays), .sunday)
        
        // From Sunday -> Saturday (wrap)
        XCTAssertEqual(Weekday.nextWeekday(from: .sunday, in: activeDays), .saturday)
    }
    
    func testNextWeekday_UnorderedInput() throws {
        // Input array is not sorted - function should handle this
        let activeDays: [Weekday] = [.friday, .monday, .wednesday]
        
        // Should still work correctly
        XCTAssertEqual(Weekday.nextWeekday(from: .sunday, in: activeDays), .monday)
        XCTAssertEqual(Weekday.nextWeekday(from: .monday, in: activeDays), .wednesday)
        XCTAssertEqual(Weekday.nextWeekday(from: .tuesday, in: activeDays), .wednesday)
        XCTAssertEqual(Weekday.nextWeekday(from: .wednesday, in: activeDays), .friday)
        XCTAssertEqual(Weekday.nextWeekday(from: .friday, in: activeDays), .monday)
    }

    
    func testNextWeekday_EmptySet() throws {
        let activeDays: [Weekday] = []
        XCTAssertNil(Weekday.nextWeekday(from: .monday, in: activeDays))
    }
    
    func testNextWeekday_SingleDay() throws {
        let activeDays: [Weekday] = [.wednesday]
        
        // Any day should return Wednesday (the only active day)
        XCTAssertEqual(Weekday.nextWeekday(from: .monday, in: activeDays), .wednesday)
        XCTAssertEqual(Weekday.nextWeekday(from: .wednesday, in: activeDays), .wednesday)
        XCTAssertEqual(Weekday.nextWeekday(from: .sunday, in: activeDays), .wednesday)
    }
    
    // MARK: - Codable Tests
    
    func testCodable() throws {
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()
        
        // Test encoding
        let weekday = Weekday.monday
        let encoded = try encoder.encode(weekday)
        
        // Test decoding
        let decoded = try decoder.decode(Weekday.self, from: encoded)
        XCTAssertEqual(decoded, .monday)
        XCTAssertEqual(decoded.rawValue, "Mon")
    }
    
    func testCodableAllDays() throws {
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()
        
        let allDays = Weekday.allCases
        
        for day in allDays {
            let encoded = try encoder.encode(day)
            let decoded = try decoder.decode(Weekday.self, from: encoded)
            XCTAssertEqual(decoded, day)
        }
    }
    
    func testCodableSet() throws {
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()
        
        let activeDays: [Weekday] = [.monday, .wednesday, .friday]
        let encoded = try encoder.encode(activeDays)
        let decoded = try decoder.decode([Weekday].self, from: encoded)
        
        XCTAssertEqual(decoded, activeDays)
    }
}
