#!/bin/bash

set -e
trap 'tput cnorm; exit 1' INT

ESC=$(printf '\033')
RESET="${ESC}[0m"
BOLD="${ESC}[1m"
GREEN="${ESC}[32m"
BLUE="${ESC}[34m"
CYAN="${ESC}[36m"
GRAY="${ESC}[90m"
MAGENTA="${ESC}[35m"

raw_labels="
draft           | fbca04 | 📝 Draft article
published       | 0e8a16 | 🚀 Published article
needs-review    | d93f0b | 👀 Needs review
wip             | 1d76db | 🚧 Work in progress
japanese        | bc002d | 🇯🇵 Japanese article
english         | 012169 | 🇺🇸 English article
javascript      | f1e05a | JavaScript
typescript      | 3178c6 | TypeScript
react           | 61dafb | React
nextjs          | 000000 | Next.js
nodejs          | 339933 | Node.js
python          | 3776ab | Python
devops          | 326ce5 | DevOps
github-actions  | 2088ff | GitHub Actions
docker          | 2496ed | Docker
aws             | ff9900 | AWS
database        | 336791 | Database
security        | d73a4a | Security
performance     | 7057ff | Performance
testing         | 0e8a16 | Testing
career          | e99695 | Career
learning        | bfdadc | Learning / TIL
"

draw_bar() {
    local current=$1
    local total=$2
    local msg=$3
    local width=30

    local percent=$((current * 100 / total))
    local filled=$((current * width / total))
    local empty=$((width - filled))

    local bar_filled=$(printf "%0.s▓" $(seq 1 $filled))
    local bar_empty=$(printf "%0.s░" $(seq 1 $empty))

    printf "\r${BLUE}[${bar_filled}${GRAY}${bar_empty}${BLUE}] ${BOLD}%3d%%${RESET} ${MAGENTA}Processing:${RESET} %s" "$percent" "$msg"
    tput el
}

tput civis

echo -e "${BOLD}${CYAN}---------------------------------------------${RESET}"
echo -e "${BOLD}${CYAN}   🏷️  GITHUB LABEL MANAGER with Progress    ${RESET}"
echo -e "${BOLD}${CYAN}---------------------------------------------${RESET}"

if ! command -v gh &> /dev/null; then
    tput cnorm
    echo -e "${ESC}[31mError: GitHub CLI (gh) not found.${RESET}"
    exit 1
fi

echo -e "${BLUE}🔍 Fetching repository info...${RESET}"
REPO=$(gh repo view --json nameWithOwner -q .nameWithOwner)
echo -e "   Target: ${BOLD}${REPO}${RESET}\n"

IFS=$'\n' read -rd '' -a label_lines <<< "$raw_labels" || true
labels=()
for line in "${label_lines[@]}"; do
    [[ -n "$line" ]] && labels+=("$line")
done

total_count=${#labels[@]}
current_count=0

echo -e "${CYAN}🚀 Starting label synchronization...${RESET}"
echo ""

for line in "${labels[@]}"; do
    name=$(echo "$line" | cut -d'|' -f1 | xargs)
    color=$(echo "$line" | cut -d'|' -f2 | xargs)
    desc=$(echo "$line" | cut -d'|' -f3 | xargs)

    current_count=$((current_count + 1))
    draw_bar "$current_count" "$total_count" "$name"

    gh label create "$name" --color "$color" --description "$desc" --force >/dev/null 2>&1
done

echo ""
echo -e "${BOLD}${GREEN}🎉 All tasks completed successfully!${RESET}"
echo -e "${CYAN}---------------------------------------------${RESET}"

tput cnorm

echo -e "To view labels, run: ${BOLD}gh label list${RESET}"
