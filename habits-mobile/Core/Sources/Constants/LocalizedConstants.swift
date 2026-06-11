//
//  TextConstants.swift
//  Core
//
//  Created by Agent on 06.12.2025.
//

import Foundation

public enum LocalizedConstants {
    // MARK: - Common
    public static let save = NSLocalizedString("Save", comment: "")
    public static let done = NSLocalizedString("Done", comment: "")
    public static let cancel = NSLocalizedString("Cancel", comment: "") // If used
    public static let later = NSLocalizedString("Later", comment: "")
    public static let updateNow = NSLocalizedString("Update Now", comment: "")
    public static let yes = NSLocalizedString("Yes", comment: "")
    public static let archive = NSLocalizedString("Archive", comment: "")
    public static let continueAction = NSLocalizedString("Continue", comment: "")
    public static let startOverPrompt = NSLocalizedString("Do you want to start over?", comment: "")
    public static let archiveAction = NSLocalizedString("Archive Action", comment: "")
    
    // MARK: - Tabs
    public static let habitsTab = NSLocalizedString("Habits", comment: "")
    public static let challengesTab = NSLocalizedString("Challenges", comment: "")
    public static let homeTab = NSLocalizedString("Home", comment: "")
    public static let newTab = NSLocalizedString("New", comment: "")
    
    // MARK: - Home
    public static let homeSettings = NSLocalizedString("Settings", comment: "")
    public static let homeStatistics = NSLocalizedString("Statistics", comment: "")
    public static let archiveTab = NSLocalizedString("Archive", comment: "")
    public static let homeSettingsSubtitle = NSLocalizedString("Preferences and account", comment: "")
    public static let homeStatisticsSubtitle = NSLocalizedString("Trends and insights", comment: "")
    public static let homeArchivedSubtitle = NSLocalizedString("Past habits and challenges", comment: "")
    
    // MARK: - Days
    public static let today = NSLocalizedString("Today", comment: "")
    public static let yesterday = NSLocalizedString("Yesterday", comment: "")
    
    public static let monday = NSLocalizedString("Monday", comment: "")
    public static let tuesday = NSLocalizedString("Tuesday", comment: "")
    public static let wednesday = NSLocalizedString("Wednesday", comment: "")
    public static let thursday = NSLocalizedString("Thursday", comment: "")
    public static let friday = NSLocalizedString("Friday", comment: "")
    public static let saturday = NSLocalizedString("Saturday", comment: "")
    public static let sunday = NSLocalizedString("Sunday", comment: "")
    
    // MARK: - Forms & Placeholders
    public static let name = NSLocalizedString("Name", comment: "")
    public static let notes = NSLocalizedString("Notes", comment: "")
    public static let addNotes = NSLocalizedString("Add notes", comment: "")
    public static let addReward = NSLocalizedString("Add reward", comment: "")
    public static let addNotesPlaceholder = NSLocalizedString("Add notes...", comment: "")
    public static let reward = NSLocalizedString("Reward", comment: "")
    public static let rewardUnlockedTitle = NSLocalizedString("You did it — enjoy your reward!", comment: "")
    public static let rewardPlaceholder = NSLocalizedString("Add a reward for completing the challenge", comment: "")
    public static let removeRewardPrompt = NSLocalizedString("Remove this reward?", comment: "")
    public static let activeDays = NSLocalizedString("Active Days", comment: "")
    public static let newHabit = NSLocalizedString("New Habit", comment: "")
    public static let newChallenge = NSLocalizedString("New Challenge", comment: "")
    
    public static let whatHabitPlaceholder = NSLocalizedString("What habit would you like to build?", comment: "")
    public static let whatChallengePlaceholder = NSLocalizedString("What challenge would you like to start?", comment: "")
    public static let motivationHelper = NSLocalizedString("Add some details to keep you motivated", comment: "")
    public static let challengeDuration = NSLocalizedString("Challenge Duration", comment: "")
    public static let goal = NSLocalizedString("Goal", comment: "")
    public static let dailyTarget = NSLocalizedString("Daily target", comment: "")
    public static let progressIncrement = NSLocalizedString("Progress increment", comment: "")
    public static let whatToMeasure = NSLocalizedString("What would you like to measure?", comment: "")
    public static let step = NSLocalizedString("Step", comment: "")
    
    // MARK: - Empty States & Helpers
    public static let startJourney = NSLocalizedString("Start Your Journey!", comment: "")
    public static let createFirstHabitMsg = NSLocalizedString("Create your first habit\n and begin transforming your life, \none small step at a time.", comment: "")
    public static let startFirstChallenge = NSLocalizedString("Start Your First Challenge!", comment: "")
    public static let createChallengeMsg = NSLocalizedString("Create a challenge to commit to an action for a set number of days.", comment: "")
    public static func switchTo(_ mode: String) -> String {
        String(format: NSLocalizedString("Switch to %@", comment: ""), mode)
    }
    
    // MARK: - Statistics
    public static let completionRate = NSLocalizedString("Completion rate", comment: "")
    public static let daysCompleted = NSLocalizedString("Days completed", comment: "")
    public static let daysSkipped = NSLocalizedString("Days skipped", comment: "")
    public static let daysRemaining = NSLocalizedString("Days remaining", comment: "")
    public static let longestStreak = NSLocalizedString("Longest streak", comment: "")
    public static let completed = NSLocalizedString("Completed", comment: "")
    public static let failed = NSLocalizedString("Failed", comment: "")
    public static let restartChallenge = NSLocalizedString("Restart Challenge", comment: "")
    public static let restartChallengeAction = NSLocalizedString("Restart challenge", comment: "")
    public static let continueChallengeTitle = NSLocalizedString("Challenge", comment: "")
    public static let continueChallengeAction = NSLocalizedString("Continue", comment: "")
    public static let completedChallengeBannerTitle = NSLocalizedString("Congratulations, awesome job!", comment: "")
    public static let startedOn = NSLocalizedString("Started on", comment: "")
    public static let archivedOn = NSLocalizedString("Archived on", comment: "")
    public static let completeYesterday = NSLocalizedString("Complete Yesterday", comment: "")
    public static let abandonChallenge = NSLocalizedString("Abandon Challenge", comment: "")
    public static let missedYesterdayPrompt = NSLocalizedString("Seems like you've forgot to mark yesterday as done", comment: "")
    public static let pendingFailurePrompt = NSLocalizedString("Looks like you forgot to check some days", comment: "")
    public static let checkAllPastDays = NSLocalizedString("Check all", comment: "")
    public static let restartChallengePrompt = NSLocalizedString("Do you want to restart this challenge", comment: "")
    public static let checkAllPastDaysPrompt = NSLocalizedString("Mark all past days as completed?", comment: "")
    public static let archiveChallengePrompt = NSLocalizedString("Archive this challenge?", comment: "")

    public static func skippedDaysCount(_ count: Int) -> String {
        let dayFormat = count == 1
            ? NSLocalizedString("%lld day skipped", comment: "")
            : NSLocalizedString("%lld days skipped", comment: "")

        return String(format: dayFormat, count)
    }
    
    public static func daysRemainingCount(_ count: Int) -> String {
        // NSLocalizedString with format for plurals would be ideal, but using the key we defined
        // "%lld days remaining" mapping to localized dict.
        // Since we are traversing Core (Swift code), we rely on Bundle.main usually, but Core is a framework.
        // However, NSLocalizedString by default looks in main bundle if no bundle specified? 
        // Or we might need to be careful if resources are in App.
        // Assuming localized resources are in Habits (main bundle).
        let format = NSLocalizedString("%lld days remaining", comment: "")
        return String(format: format, count)
    }
    
    public static func startedDate(_ date: String) -> String {
        String(format: NSLocalizedString("Started on %@", comment: ""), date)
    }
    
    public static func createdDaysAgoInfo(days: Int, date: String) -> String {
        if days == 0 {
            return String(format: NSLocalizedString("Created today - %@", comment: ""), date)
        } else if days == 1 {
            return String(format: NSLocalizedString("Created 1 day ago - %@", comment: ""), date)
        } else {
            return String(format: NSLocalizedString("Created %lld days ago - %@", comment: ""), days, date)
        }
    }
    
    // MARK: - Updates
    public static let updateAvailable = "Update Available" // These were hardcoded in VM/Coordinator logic usually, but let's centralize
    public static let updateRequired = "Update Required"
    // Note: The specific long messages for updates might remain in the coordinator or be moved here.
    // "We've launched a new..."
    
    // MARK: - Widget
    public static let selectChallenge = NSLocalizedString("Select Challenge", comment: "")
    public static let challengeCompletedTitle = NSLocalizedString("Challenge complete!", comment: "")
    public static let challengeCompletedSubtitle = NSLocalizedString("Great job!", comment: "")

    public static let widgetNoHabits = NSLocalizedString("No Habits", comment: "")
    public static let widgetAllDone = NSLocalizedString("All Done!", comment: "")
    public static let widgetLetsJustDoIt = NSLocalizedString("Let's just do it", comment: "")
    public static let widgetGreatStart = NSLocalizedString("Great start", comment: "")
    public static let widgetKeepGoing = NSLocalizedString("Keep going", comment: "")
    public static let widgetAlmostThere = NSLocalizedString("Almost there", comment: "")
    public static let widgetCompleted = NSLocalizedString("Completed", comment: "")
    public static let widgetAddHabitToGetStarted = NSLocalizedString("Add a habit to get started", comment: "")
    public static let widgetAllDoneCelebration = NSLocalizedString("All done! 🎉", comment: "")
    public static let widgetDoneForToday = NSLocalizedString("Done for today", comment: "")
    public static let widgetJustDoIt = NSLocalizedString("Just do it", comment: "")
    public static let widgetSelectChallenge = NSLocalizedString("Select a challenge!", comment: "")
    public static let widgetKickOffPath = NSLocalizedString("Kick off the path to your better self, tap here to add a habit", comment: "")

    public static func habitsTodayMessage(count: Int) -> String {
        let format = count == 1
            ? NSLocalizedString("%lld habit today", comment: "")
            : NSLocalizedString("%lld habits today", comment: "")
        return String(format: format, count)
    }

    public static func moreToGoMessage(count: Int) -> String {
        let format = NSLocalizedString("%lld more to go", comment: "")
        return String(format: format, count)
    }

    public static func letsGetStartedMessage(total: Int) -> String {
        let format = total == 1
            ? NSLocalizedString("Let's get started! %lld habit to complete today.", comment: "")
            : NSLocalizedString("Let's get started! %lld habits to complete today.", comment: "")
        return String(format: format, total)
    }

    public static func allHabitsCompletedMessage(total: Int) -> String {
        let format = total == 1
            ? NSLocalizedString("All %lld habit completed today! 🎉", comment: "")
            : NSLocalizedString("All %lld habits completed today! 🎉", comment: "")
        return String(format: format, total)
    }

    public static func greatProgressMessage(remaining: Int) -> String {
        let format = NSLocalizedString("Great progress! %lld more to go!", comment: "")
        return String(format: format, remaining)
    }
    
    public static let encouragementNewMonth1 = NSLocalizedString("New month, new you, let's goo!", comment: "")
    public static let encouragementNewMonth2 = NSLocalizedString("The perfect month starts today!", comment: "")
    public static let encouragementNewMonth3 = NSLocalizedString("Let's do it this month!", comment: "")
    
    public static let encouragementCrushing = NSLocalizedString("You're crushing it!", comment: "")
    public static let encouragementAmazing = NSLocalizedString("Amazing progress!", comment: "")
    public static let encouragementKeepUp = NSLocalizedString("Keep up the good work!", comment: "")
    public static let encouragementHalfway = NSLocalizedString("You're halfway there!", comment: "")
    public static let encouragementEveryDay = NSLocalizedString("Every day counts!", comment: "")
    public static let encouragementStreak = NSLocalizedString("Build your streak!", comment: "")
    
    public static let encouragementNeverLate = NSLocalizedString("It's never too late!", comment: "")
    public static let encouragementStartToday = NSLocalizedString("Start today, feel great!", comment: "")
    public static let encouragementJourneyBegins = NSLocalizedString("Your journey begins now!", comment: "")
    public static let failedChallengeEncouragement = NSLocalizedString("Didn’t work out this time? Start fresh and try again.", comment: "")

    public static let leadingTheWayCombined = NSLocalizedString("is leading the way with", comment: "")
    
    // MARK: - Units
    public static let days = NSLocalizedString("days", comment: "")
    public static let day = NSLocalizedString("day", comment: "")
    public static let months = NSLocalizedString("months", comment: "")
    public static let outOf = NSLocalizedString("out of", comment: "")
    public static let total = NSLocalizedString("total", comment: "")
    public static let perfect = NSLocalizedString("perfect", comment: "")
    public static let thisMonth = NSLocalizedString("this month", comment: "")
    
    // MARK: - Error Messages
    public static let unableToUpdateHabit = NSLocalizedString("Unable to update habit", comment: "") 
    public static let minimumDays = NSLocalizedString("At least %lld days", comment: "")
    public static let minimumMonth = NSLocalizedString("At least 1 month", comment: "")
    public static let minimumMonths = NSLocalizedString("At least %lld months", comment: "")
}
