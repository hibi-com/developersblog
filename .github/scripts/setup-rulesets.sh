#!/bin/bash

set -e
trap 'tput cnorm; exit 1' INT

ESC=$(printf '\033')
RESET="${ESC}[0m"
BOLD="${ESC}[1m"
GREEN="${ESC}[32m"
BLUE="${ESC}[34m"
CYAN="${ESC}[36m"
YELLOW="${ESC}[33m"
RED="${ESC}[31m"
GRAY="${ESC}[90m"
MAGENTA="${ESC}[35m"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RULES_DIR="$SCRIPT_DIR/../rules"

TARGET_FILES=(
  "master-branch-protection.json"
  "draft-branch-rules.json"
  "tag-protection.json"
)

draw_bar() {
    local current=$1
    local total=$2
    local msg=$3
    local width=25

    local percent=$((current * 100 / total))
    local filled=$((current * width / total))
    local empty=$((width - filled))

    local bar_filled=$(printf "%0.s▓" $(seq 1 $filled))
    local bar_empty=$(printf "%0.s░" $(seq 1 $empty))

    printf "\r${BLUE}[${bar_filled}${GRAY}${bar_empty}${BLUE}] ${BOLD}%3d%%${RESET} ${MAGENTA}Setting up:${RESET} %s" "$percent" "$msg"
    tput el
}

tput civis

echo -e "${BOLD}${CYAN}---------------------------------------------${RESET}"
echo -e "${BOLD}${CYAN}   🔒  GITHUB RULESET MANAGER initialized    ${RESET}"
echo -e "${BOLD}${CYAN}---------------------------------------------${RESET}"

if [ ! -d "$RULES_DIR" ]; then
    tput cnorm
    echo -e "${RED}Error: Rules directory not found at:${RESET} $RULES_DIR"
    exit 1
fi

echo -e "${BLUE}🔍 Fetching repository info...${RESET}"
REPO_INFO=$(gh repo view --json owner,name)
OWNER=$(echo "$REPO_INFO" | jq -r .owner.login)
REPO_NAME=$(echo "$REPO_INFO" | jq -r .name)

echo -e "   Target: ${BOLD}$OWNER/$REPO_NAME${RESET}"
echo -e "   Source: ${GRAY}$RULES_DIR${RESET}\n"

total_count=${#TARGET_FILES[@]}
current_count=0

echo -e "${CYAN}🚀 Applying rulesets...${RESET}"
echo ""

for json_filename in "${TARGET_FILES[@]}"; do
    file_path="$RULES_DIR/$json_filename"

    draw_bar "$current_count" "$total_count" "$json_filename"

    if [ ! -f "$file_path" ]; then
        printf "\r${RED}❌ Missing${RESET}  : %s\n" "$json_filename"
        current_count=$((current_count + 1))
        continue
    fi

    if gh api "repos/$OWNER/$REPO_NAME/rulesets" --method POST --input "$file_path" 2>&1; then
        STATUS_ICON="${GREEN}✅ Created${RESET}"
    else
        STATUS_ICON="${YELLOW}⚠️  Skipped${RESET}"
    fi

    printf "\r%-12b : %s\n" "$STATUS_ICON" "$json_filename"

    current_count=$((current_count + 1))
done

draw_bar "$total_count" "$total_count" "Done!"
echo ""
echo ""

echo -e "${BOLD}${GREEN}🎉 Process complete!${RESET}"
echo -e "${CYAN}---------------------------------------------${RESET}"
echo -e "📝 ${BOLD}Active Rulesets:${RESET}"

gh api "repos/$OWNER/$REPO_NAME/rulesets" --jq '.[] | {name: .name, status: .enforcement}' | \
while read -r line; do
    r_name=$(echo "$line" | jq -r .name)
    r_status=$(echo "$line" | jq -r .status)

    if [ "$r_status" == "active" ]; then
        s_color="$GREEN"
    elif [ "$r_status" == "disabled" ]; then
        s_color="$GRAY"
    else
        s_color="$YELLOW"
    fi

    printf "   • ${BOLD}%-25s${RESET} [${s_color}%s${RESET}]\n" "$r_name" "$r_status"
done

echo ""
tput cnorm
