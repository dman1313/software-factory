# 🏭 Software Factory

**Automated nightly SaaS app builder powered by AI.**

Every night at 10pm, the Software Factory:
1. Researches trending SaaS ideas
2. Builds 6 complete, working web applications
3. Pushes everything to GitHub
4. Delivers a summary by morning

## Tonight's Apps

4 rotating core ideas + 2 researched trending ideas:

| App | Description |
|-----|-------------|
| **Renting Buddy** | Move-in/move-out photo inspector — AI damage detection, PDF reports |
| **Moving Buddy** | Photo-to-inventory for moving companies — catalog, list, email |
| **Study Buddy** | School calendar scanner — Google Calendar import, reminders |
| **ID Buddy** | ID/license renewal assistant — expiry detection, renewal research |
| **Trending #1** | Researched from web — changes nightly |
| **Trending #2** | Researched from web — changes nightly |

## Tech Stack

- **AI Model**: GLM 5.2 (via Z.ai API) with auto-fallback
- **Frontend**: HTML/CSS/JS (React/Next.js when needed)
- **Backend**: Node.js/Express or Python Flask
- **Database**: SQLite
- **Auth**: Email/password with sessions
- **Build Tool**: Claude CLI with Addy Osmani agent-skills

## Directory Structure

```
software-factory/
├── apps/                    # Built apps by date
│   └── YYYY-MM-DD-app-N/   # Each app's full source
├── research/                # Nightly research notes
├── logs/                    # Build logs and summaries
├── build.sh                 # Main build orchestrator
└── README.md
```

## Schedule

- **Build time**: 10:00 PM (Europe/Paris)
- **Delivery**: Telegram summary by morning
- **GitHub sync**: Auto-push after each build

## How It Works

1. **Research phase** — Searches web for trending SaaS ideas
2. **Build phase** — Claude CLI builds each app with full-stack code
3. **Sync phase** — Git commit + push to GitHub
4. **Report phase** — Summary delivered to Telegram

Built with ❤️ by MacH (Hermes Agent)
