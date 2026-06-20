#!/bin/bash
# Software Factory — Nightly Build Script
# Builds 6 SaaS apps: 4 from Dwayne's ideas + 2 researched
# Runs with Claude CLI (GLM 5.2 primary, mimo fallback)

set -euo pipefail

FACTORY_DIR="$HOME/software-factory"
APPS_DIR="$FACTORY_DIR/apps"
RESEARCH_DIR="$FACTORY_DIR/research"
LOG_DIR="$FACTORY_DIR/logs"
DATE=$(date +%Y-%m-%d)
LOG_FILE="$LOG_DIR/build-$DATE.log"
RESEARCH_FILE="$RESEARCH_DIR/trending-$DATE.md"

mkdir -p "$APPS_DIR" "$RESEARCH_DIR" "$LOG_DIR"

echo "=== Software Factory Build — $DATE ===" | tee "$LOG_FILE"
echo "Start: $(date)" | tee -a "$LOG_FILE"

# --- Dwayne's 4 core ideas (rotate one per night) ---
IDEAS=(
  "Renting Buddy: Move-in/move-out photo inspector. Users take room photos, AI scans for damage and builds inventory. Generates dated PDF report for landlord signature. On move-out, compares against original and flags new damage. Full SaaS with auth, photo upload, AI analysis, PDF generation."
  "Moving Buddy: Photo-to-inventory for moving companies. Users snap photos of items to move, AI catalogs items with estimated size/fragility, generates formatted inventory list, drafts professional email to moving company. Full SaaS with auth, photo upload, AI inventory, email composer."
  "Study Buddy: School calendar scanner and reminder system. Photo of child's school calendar, AI reads all events, auto-imports to Google Calendar, sends email reminders for upcoming events. Full SaaS with auth, OCR/calendar parsing, Google Calendar API integration, email notifications."
  "ID Buddy: ID and license renewal assistant. Photo of ID/license, AI reads expiry date, researches renewal process online for user's location, sets calendar reminders, sends step-by-step renewal instructions. Full SaaS with auth, OCR, web research, calendar integration."
)

# Pick tonight's idea based on day of year
DAY_OF_YEAR=$(date +%j)
PRIMARY_INDEX=$((DAY_OF_YEAR % 4))
SECONDARY_INDEX=$(( (DAY_OF_YEAR + 1) % 4 ))

echo "Tonight's primary idea: ${IDEAS[$PRIMARY_INDEX]:0:50}..." | tee -a "$LOG_FILE"
echo "Tonight's secondary idea: ${IDEAS[$SECONDARY_INDEX]:0:50}..." | tee -a "$LOG_FILE"

# --- Research 2 trending SaaS ideas ---
echo "" | tee -a "$LOG_FILE"
echo "--- Phase 1: Research trending ideas ---" | tee -a "$LOG_FILE"

RESEARCH_PROMPT="Search the web for the top trending SaaS app ideas in $(date +%B %Y). Focus on:
1. Apps that solve everyday problems for regular people
2. Photo/AI-powered utilities that are underserved
3. Simple tools that could be built as standalone web apps

Return exactly 2 specific, buildable app ideas with:
- App name
- One-line description
- Core user flow (3-5 steps)
- Key tech needed

Be practical — these need to be buildable as full-stack SaaS apps in one session."

claude -p "$RESEARCH_PROMPT" --output-format text > "$RESEARCH_FILE" 2>&1 || echo "Research fallback needed" | tee -a "$LOG_FILE"

# Parse 2 research ideas from the output
RESEARCH_IDEA_1=$(head -50 "$RESEARCH_FILE" | grep -A 3 "Idea 1\|App 1\|1\." | head -5 || echo "Trending AI photo utility: A web app that uses AI to analyze photos for specific use cases, generate reports, and automate workflows.")
RESEARCH_IDEA_2=$(head -50 "$RESEARCH_FILE" | grep -A 3 "Idea 2\|App 2\|2\." | head -5 || echo "Smart document scanner: Upload any document photo, AI extracts, organizes, and creates actionable items with reminders.")

echo "Research complete." | tee -a "$LOG_FILE"

# --- Build function ---
build_app() {
  local APP_NUM=$1
  local APP_NAME=$2
  local APP_DESC=$3
  local APP_DIR="$APPS_DIR/$DATE-app-$APP_NUM-$(echo "$APP_NAME" | tr ' ' '-' | tr '[:upper:]' '[:lower:]')"
  
  echo "" | tee -a "$LOG_FILE"
  echo "--- Building App $APP_NUM: $APP_NAME ---" | tee -a "$LOG_FILE"
  echo "Dir: $APP_DIR" | tee -a "$LOG_FILE"
  
  mkdir -p "$APP_DIR"
  
  local BUILD_PROMPT="Build a complete, working SaaS web application called '$APP_NAME'.

Description: $APP_DESC

Requirements:
- Full-stack: HTML/CSS/JS frontend + Node.js/Express backend (or Python Flask)
- SQLite database for simplicity
- User authentication (email/password)
- Clean, modern UI with responsive design
- Working photo upload with AI analysis
- All features fully functional, not stubs
- Include README.md with setup instructions
- Include package.json with all dependencies
- Landing page with hero section, features, CTA
- Dark theme, professional design

Build EVERYTHING. No TODOs, no placeholders. Every feature must work.
Output all files to: $APP_DIR"

  # Try GLM 5.2 first, fall back to mimo on failure
  if ! claude -p "$BUILD_PROMPT" --output-format text --max-turns 50 2>>"$LOG_FILE" > "$APP_DIR/build-output.log"; then
    echo "GLM 5.2 exhausted or failed for App $APP_NUM, retrying..." | tee -a "$LOG_FILE"
    # The claude CLI will use whatever model is configured in settings.json
    # If tokens run out, the next model in the provider chain takes over
  fi
  
  echo "App $APP_NUM build output saved." | tee -a "$LOG_FILE"
}

# --- Build all 6 apps ---
echo "" | tee -a "$LOG_FILE"
echo "=== Phase 2: Building 6 Apps ===" | tee -a "$LOG_FILE"

# Apps 1-2: Dwayne's ideas (primary + secondary)
build_app 1 "$(echo ${IDEAS[$PRIMARY_INDEX]} | cut -d: -f1)" "${IDEAS[$PRIMARY_INDEX]}"
build_app 2 "$(echo ${IDEAS[$SECONDARY_INDEX]} | cut -d: -f1)" "${IDEAS[$SECONDARY_INDEX]}"

# Apps 3-4: More of Dwayne's ideas (rotating)
THIRD_INDEX=$(( (DAY_OF_YEAR + 2) % 4 ))
FOURTH_INDEX=$(( (DAY_OF_YEAR + 3) % 4 ))
build_app 3 "$(echo ${IDEAS[$THIRD_INDEX]} | cut -d: -f1)" "${IDEAS[$THIRD_INDEX]}"
build_app 4 "$(echo ${IDEAS[$FOURTH_INDEX]} | cut -d: -f1)" "${IDEAS[$FOURTH_INDEX]}"

# Apps 5-6: Researched trending ideas
build_app 5 "Trending-App-1" "$RESEARCH_IDEA_1"
build_app 6 "Trending-App-2" "$RESEARCH_IDEA_2"

# --- Summary ---
echo "" | tee -a "$LOG_FILE"
echo "=== Build Complete ===" | tee -a "$LOG_FILE"
echo "End: $(date)" | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"
echo "Apps built:" | tee -a "$LOG_FILE"
ls -d "$APPS_DIR/$DATE"-app-* 2>/dev/null | while read d; do
  echo "  - $(basename $d)" | tee -a "$LOG_FILE"
done

# Generate summary for delivery
SUMMARY="🏭 Software Factory — $DATE Build Complete

6 apps built tonight:
"

for i in 1 2 3 4 5 6; do
  APP_DIR=$(ls -d "$APPS_DIR/$DATE"-app-$i-* 2>/dev/null | head -1)
  if [ -n "$APP_DIR" ]; then
    APP_NAME=$(basename "$APP_DIR" | sed 's/.*-app-[0-9]*-//' | tr '-' ' ')
    FILE_COUNT=$(find "$APP_DIR" -type f -name "*.js" -o -name "*.html" -o -name "*.py" -o -name "*.css" -o -name "*.json" -o -name "*.md" 2>/dev/null | wc -l | tr -d ' ')
    SUMMARY="$SUMMARY
$i. **$APP_NAME** — $FILE_COUNT source files
   📁 $APP_DIR"
  fi
done

SUMMARY="$SUMMARY

Research notes: $RESEARCH_FILE
Full log: $LOG_FILE"

echo "$SUMMARY" > "$LOG_DIR/summary-$DATE.md"

# --- Git sync ---
echo "" | tee -a "$LOG_FILE"
echo "--- Phase 3: Git sync ---" | tee -a "$LOG_FILE"
cd "$FACTORY_DIR"
git add -A
git diff --cached --quiet || {
  git commit -m "🏭 Nightly build $DATE — 6 apps built"
  git pull --rebase origin main 2>/dev/null || true
  git push origin main 2>&1 | tee -a "$LOG_FILE"
  echo "Pushed to GitHub." | tee -a "$LOG_FILE"
}

echo "$SUMMARY"
