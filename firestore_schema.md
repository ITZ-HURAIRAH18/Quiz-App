# Firestore Schema - AI Quiz Master

## Collections

### 1. `users`
Stores user profile and game data.

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| `uid` | string | - | Firebase Auth UID (document ID) |
| `name` | string | - | User display name |
| `email` | string | - | User email |
| `photoUrl` | string | "" | Profile photo URL |
| `xp` | number | 0 | Total XP earned |
| `level` | number | 1 | Current level (1-20+) |
| `streak` | number | 0 | Consecutive login days |
| `createdAt` | timestamp | now | Account creation date |
| `lastLogin` | timestamp | now | Last login timestamp |
| `badges` | array<string> | [] | List of earned badge IDs |
| `completedQuizzes` | number | 0 | Total quizzes completed |
| `averageScore` | number | 0.0 | Average score percentage |
| `totalCorrect` | number | 0 | Total correct answers |
| `totalWrong` | number | 0 | Total wrong answers |
| `settings` | map | {} | User settings (dark mode, notifications, etc.) |

### 2. `quizzes`
Stores generated quizzes.

| Field | Type | Description |
|-------|------|-------------|
| `id` | string | Quiz document ID |
| `userId` | string | Creator's UID |
| `category` | string | Quiz category |
| `difficulty` | string | Beginner/Intermediate/Advanced/Expert |
| `questionCount` | number | Number of questions |
| `questions` | array<object> | Array of question objects |
| `createdAt` | timestamp | Generation timestamp |
| `isCustomTopic` | boolean | Whether custom topic was used |
| `customTopic` | string? | Custom topic text (if applicable) |

#### Question Object:
| Field | Type | Description |
|-------|------|-------------|
| `id` | string | Question ID (q1, q2, etc.) |
| `question` | string | Question text |
| `options` | array<string> | 4 answer options |
| `correctAnswer` | string | Correct option text |
| `explanation` | string | Explanation text |

### 3. `results`
Stores quiz results for each attempt.

| Field | Type | Description |
|-------|------|-------------|
| `id` | string | Result document ID |
| `quizId` | string | Associated quiz ID |
| `userId` | string | User's UID |
| `category` | string | Quiz category |
| `difficulty` | string | Quiz difficulty |
| `score` | number | Correct answers count |
| `totalQuestions` | number | Total questions count |
| `correctCount` | number | Number of correct answers |
| `wrongCount` | number | Number of wrong answers |
| `skippedCount` | number | Number of skipped questions |
| `percentage` | number | Score percentage (0-100) |
| `timeTaken` | number | Time taken in seconds |
| `xpEarned` | number | XP earned from this quiz |
| `answers` | map<string, string> | Question ID -> User's answer |
| `completedAt` | timestamp | Completion timestamp |

### 4. `leaderboards`
Stores leaderboard entries for different periods.

| Field | Type | Description |
|-------|------|-------------|
| `userId` | string | User's UID |
| `userName` | string | User display name |
| `userPhotoUrl` | string | User photo URL |
| `xp` | number | Total XP |
| `level` | number | User level |
| `score` | number | Leaderboard score |
| `rank` | number | Current rank position |
| `category` | string? | Category filter (null for global) |
| `timePeriod` | string | 'global'/'weekly'/'monthly' |

### 5. `badges`
Stores badge definitions and user earned badges.

| Field | Type | Description |
|-------|------|-------------|
| `id` | string | Badge ID |
| `name` | string | Badge display name |
| `description` | string | Badge description |
| `icon` | string | Badge icon name |
| `requirement` | string | Requirement description |
| `requirementValue` | number | Required value to unlock |
| `xpReward` | number | XP awarded on unlock |
| `userId` | string | User's UID (if user-specific) |
| `unlockedAt` | timestamp | When badge was earned |

### 6. `notifications`
Stores push notifications for users.

| Field | Type | Description |
|-------|------|-------------|
| `id` | string | Notification ID |
| `userId` | string | Target user's UID |
| `title` | string | Notification title |
| `body` | string | Notification body |
| `type` | string | 'badge'/'xp'/'streak'/'quiz'/'system' |
| `data` | map? | Additional data payload |
| `isRead` | boolean | Read status |
| `createdAt` | timestamp | Creation timestamp |
