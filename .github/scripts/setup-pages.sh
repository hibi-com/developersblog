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
GRAY="${ESC}[90m"

BUILD_TYPE="legacy"

TARGET_BRANCH="gh-pages"
TARGET_PATH="/"

tput civis
echo -e "${BOLD}${CYAN}---------------------------------------------${RESET}"
echo -e "${BOLD}${CYAN}   🌍  GITHUB PAGES MANAGER initialized      ${RESET}"
echo -e "${BOLD}${CYAN}---------------------------------------------${RESET}"

echo -e "${BLUE}🔍 Fetching repository info...${RESET}"
REPO_JSON=$(gh repo view --json owner,name)
OWNER=$(echo "$REPO_JSON" | jq -r .owner.login)
REPO_NAME=$(echo "$REPO_JSON" | jq -r .name)

echo -e "   Target: ${BOLD}$OWNER/$REPO_NAME${RESET}"
echo -e "   Method: ${BOLD}GitHub Actions (Workflow)${RESET}\n"

echo -ne "${BLUE}⏳ Checking current status...${RESET}"

PAGES_INFO=$(gh api "repos/$OWNER/$REPO_NAME/pages" 2>/dev/null || true)

if [ -n "$PAGES_INFO" ]; then
    tput el
    CURRENT_URL=$(echo "$PAGES_INFO" | jq -r .html_url)
    echo -e "\r${YELLOW}⚠️  Already enabled${RESET} at: $CURRENT_URL"
else
    tput el
    echo -ne "\r${BLUE}⚙️  Enabling GitHub Pages...${RESET}"

    if [ "$BUILD_TYPE" == "workflow" ]; then
        PAYLOAD='{"build_type": "workflow"}'
    else
        PAYLOAD="{\"source\":{\"branch\":\"$TARGET_BRANCH\",\"path\":\"$TARGET_PATH\"}}"
    fi

    RESPONSE=$(gh api "repos/$OWNER/$REPO_NAME/pages" --method POST --input - <<< "$PAYLOAD")

    echo -e "\r${GREEN}✅ Successfully enabled!${RESET} ${RESPONSE}"
fi

FINAL_URL="https://$OWNER.github.io/$REPO_NAME/"

echo ""
echo -e "${BOLD}${GREEN}🎉 Setup complete!${RESET}"
echo -e "${CYAN}---------------------------------------------${RESET}"
echo -e "🔗 Your site will be available at:"
echo -e "   ${BOLD}${BLUE}👉 $FINAL_URL${RESET}"
echo ""
echo -e "${GRAY}Note: Don't forget to configure your CI/CD workflow file.${RESET}"

tput cnorm
