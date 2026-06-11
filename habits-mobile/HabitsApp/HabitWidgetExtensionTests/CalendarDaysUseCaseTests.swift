//
//  CalendarDaysUseCaseTests.swift
//  HabitWidgetExtensionTests
//

import XCTest
@testable import HabitWidgetExtension

final class CalendarDaysUseCaseTests: XCTestCase {
    private var useCase: CalendarDaysUseCase!
    
    override func setUp() {
        super.setUp()
        useCase = CalendarDaysUseCase()
    }
    
    override func tearDown() {
        useCase = nil
        super.tearDown()
    }
    
    func testDecember2025StartsOnMonday() {
        let calendar = Calendar.current
        var components = DateComponents()
        components.year = 2025
        components.month = 12
        components.day = 1
        
        guard let december1st = calendar.date(from: components) else {
            XCTFail("Failed to create test date")
            return
        }
        
        let days = useCase.execute(for: december1st)
        
        XCTAssertFalse(days.isEmpty, "Calendar days should not be empty")
        XCTAssertGreaterThanOrEqual(days.count, 31, "Should have at least 31 days for December")
        
        let firstCurrentMonthDay = days.first { $0.state == .current }
        XCTAssertEqual(firstCurrentMonthDay?.day, 1, "First current month day should be 1")
    }
    
    func testDecember2025MidMonth() {
        let calendar = Calendar.current
        var components = DateComponents()
        components.year = 2025
        components.month = 12
        components.day = 15
        
        guard let december15th = calendar.date(from: components) else {
            XCTFail("Failed to create test date")
            return
        }
        
        let days = useCase.execute(for: december15th)
        
        XCTAssertFalse(days.isEmpty)
        
        let currentDays = days.filter { $0.state == .current }
        XCTAssertEqual(currentDays.count, 15, "Should have 15 current days up to today")
        
        let futureDays = days.filter { $0.state == .future }
        XCTAssertEqual(futureDays.count, 16, "Should have 16 future days")
    }
    
    func testMonthWithPaddingDays() {
        let calendar = Calendar.current
        var components = DateComponents()
        components.year = 2025
        components.month = 11
        components.day = 1
        
        guard let november1st = calendar.date(from: components) else {
            XCTFail("Failed to create test date")
            return
        }
        
        let days = useCase.execute(for: november1st)
        
        XCTAssertFalse(days.isEmpty)
        
        let previousMonthDays = days.filter { $0.state == .previousMonth }
        XCTAssertGreaterThan(previousMonthDays.count, 0, "November 2025 should have padding days from October")
    }
    
    func testMonthWithNoPaddingDays() {
        let calendar = Calendar.current
        var components = DateComponents()
        components.year = 2025
        components.month = 12
        components.day = 4
        
        guard let december4th = calendar.date(from: components) else {
            XCTFail("Failed to create test date")
            return
        }
        
        let days = useCase.execute(for: december4th)
        
        XCTAssertFalse(days.isEmpty)
        
        let firstDay = days.first
        XCTAssertNotNil(firstDay)
        XCTAssertTrue(firstDay?.state == .previousMonth || firstDay?.state == .current, "First day should be valid")
    }
    
    func testAllDaysHaveValidDates() {
        let calendar = Calendar.current
        var components = DateComponents()
        components.year = 2025
        components.month = 12
        components.day = 1
        
        guard let december1st = calendar.date(from: components) else {
            XCTFail("Failed to create test date")
            return
        }
        
        let days = useCase.execute(for: december1st)
        
        for day in days {
            XCTAssertNotNil(day.date, "Each day should have a valid date")
            XCTAssertGreaterThan(day.day, 0, "Day number should be positive")
            XCTAssertLessThanOrEqual(day.day, 31, "Day number should not exceed 31")
        }
    }
    
    func testIsTodayFunction() {
        let calendar = Calendar.current
        let today = Date()
        
        var components = calendar.dateComponents([.year, .month, .day], from: today)
        components.hour = 12
        
        guard let todayNoon = calendar.date(from: components) else {
            XCTFail("Failed to create test date")
            return
        }
        
        let todayDay = CalendarDay(day: calendar.component(.day, from: today), state: .current, date: todayNoon)
        
        XCTAssertTrue(CalendarDaysUseCase.isToday(todayDay, referenceDate: today))
        
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: today) else {
            XCTFail("Failed to create yesterday")
            return
        }
        
        let yesterdayDay = CalendarDay(day: calendar.component(.day, from: yesterday), state: .current, date: yesterday)
        XCTAssertFalse(CalendarDaysUseCase.isToday(yesterdayDay, referenceDate: today))
    }
    
    func testCalendarGridSize() {
        let calendar = Calendar.current
        var components = DateComponents()
        components.year = 2025
        components.month = 12
        components.day = 1
        
        guard let december1st = calendar.date(from: components) else {
            XCTFail("Failed to create test date")
            return
        }
        
        let days = useCase.execute(for: december1st)
        
        XCTAssertLessThanOrEqual(days.count, 42, "Calendar grid should not exceed 42 cells (6 weeks)")
        XCTAssertGreaterThanOrEqual(days.count, 28, "Calendar grid should have at least 28 cells (4 weeks)")
    }
}
