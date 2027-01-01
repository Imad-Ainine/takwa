#!/usr/bin/env python3
import os

# Read the file
with open('/home/user/takwa/apps/mobile/lib/l10n/app_en.arb', 'r') as f:
    content = f.read()

# New strings to add
new_strings = '''
  // Quran Memorization Features
  "hifzTrackerTitle": "Hifz Tracker",
  "myMemorizationProgress": "My Memorization Progress",
  "myGoals": "My Goals",
  "recentSessions": "Recent Sessions",
  "sectionAdded": "Section added successfully",
  "sectionName": "Section Name",
  "surahName": "Surah Name",
  "startPage": "Start Page",
  "endPage": "End Page",
  "memorizationType": "Type",
  "surah": "Surah",
  "juz": "Juz",
  "hizb": "Hizb",
  "rub": "Rub'",
  "memorizedPages": "Memorized Pages",
  "totalPages": "Total Pages",
  "updateProgress": "Update Progress",
  "editGoal": "Edit Goal",
  "deleteGoal": "Delete Goal",
  "goalAdded": "Goal added successfully",
  "goalName": "Goal Name",
  "targetPages": "Target Pages",
  "dailyTarget": "Daily Target",
  "dailyPages": "Daily Pages",
  "startDate": "Start Date",
  "targetDate": "Target Date",

  // Audio Comparison
  "audioComparisonTitle": "Audio Comparison",
  "selectQari": "Select Qari",
  "selectSurah": "Select Surah",
  "recordRecitation": "Record Recitation",
  "compareRecitation": "Compare Recitation",
  "recordingStarted": "Recording started",
  "recordingSaved": "Recording saved",
  "recordingCancelled": "Recording cancelled",
  "playQariAudio": "Play Qari Audio",
  "playYourRecording": "Play Your Recording",
  "stopAll": "Stop All",

  // Tajweed Learning
  "tajweedLearningTitle": "Tajweed Learning",
  "takeQuiz": "Take Quiz",
  "categoryDescription": "Learn {category}",
  "ruleTitle": "{title}",
  "ruleDescription": "Description",
  "ruleDetails": "Details",
  "ruleExamples": "Examples",
  "playAudio": "Play Audio",
  "markImportant": "Mark Important",
  "markNotImportant": "Mark Not Important",

  // Verse by Verse
  "verseByVerseTitle": "Verse by Verse Memorization",
  "selectLevel": "Select Level",
  "beginnerLevel": "Beginner",
  "intermediateLevel": "Intermediate",
  "advancedLevel": "Advanced",
  "selectAyahs": "Select Ayahs",
  "startMemorization": "Start Memorization",
  "needsReview": "Mark for Review",
  "memorized": "Mark as Memorized",
  "memorizationTips": "Memorization Tips",
  "previous": "Previous",
  "next": "Next",
  "play": "Play",
  "pause": "Pause",
  "resume": "Resume",

  // Memorization Tips Text
  "memorizationTip1": "Listen to the verse multiple times before memorizing",
  "memorizationTip2": "Understand the meaning to help memorization",
  "memorizationTip3": "Break long verses into smaller parts",
  "memorizationTip4": "Repeat each verse 10-20 times",
  "memorizationTip5": "Recite from memory without looking",
  "memorizationTip6": "Have someone listen and correct you",
  "memorizationTip7": "Review previously memorized verses regularly",
  "memorizationTip8": "Be consistent - memorize a little every day"
'''

# Find the position to insert (before the closing })
insert_pos = content.rfind('}')
if insert_pos != -1:
    # Insert before the closing brace
    new_content = content[:insert_pos] + new_strings + '\n}' 
else:
    new_content = content + new_strings

# Write back
with open('/home/user/takwa/apps/mobile/lib/l10n/app_en.arb', 'w') as f:
    f.write(new_content)

print("Localization strings added successfully")
