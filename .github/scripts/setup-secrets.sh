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
MAGENTA="${ESC}[35m"

ENV_FILE=".env"

tput civis
echo -e "${BOLD}${CYAN}---------------------------------------------${RESET}"
echo -e "${BOLD}${CYAN}   🔐  GITHUB SECRETS MANAGER initialized    ${RESET}"
echo -e "${BOLD}${CYAN}---------------------------------------------${RESET}"

echo -e "${BLUE}🔍 Fetching repository info...${RESET}"
REPO=$(gh repo view --json nameWithOwner -q .nameWithOwner)
echo -e "   Target: ${BOLD}${REPO}${RESET}\n"

if [ ! -f "$ENV_FILE" ]; then
    tput cnorm
    echo -e "${RED}❌ Error: '$ENV_FILE' not found.${RESET}"
    echo "   Please create a .env file with your secrets."
    exit 1
fi

echo -ne "${BLUE}🛡️  Checking security...${RESET}"
if ! grep -q "$ENV_FILE" .gitignore 2>/dev/null; then
    tput el
    echo -e "\r${YELLOW}⚠️  WARNING: '$ENV_FILE' is NOT in .gitignore!${RESET}"
    echo -e "   You might accidentally commit your secrets."
    echo -e "   Do you want to proceed anyway? (y/N) "
    tput cnorm
    read -r response
    if [[ ! "$response" =~ ^([yY][eE][sS]|[yY])$ ]]; then
        echo "Aborted."
        exit 1
    fi
    tput civis
else
    tput el
    echo -e "\r${GREEN}✅ Security check passed (.gitignore)${RESET}   "
fi

echo -e "${CYAN}🚀 Syncing secrets from $ENV_FILE...${RESET}"
echo ""

total_lines=$(grep -v '^#' "$ENV_FILE" | grep -v '^\s*$' | wc -l)
current_count=0

while IFS= read -r line || [ -n "$line" ]; do
    [[ "$line" =~ ^#.*$ ]] && continue
    [[ -z "$line" ]] && continue

    key=$(echo "$line" | cut -d '=' -f 1)
    value=$(echo "$line" | cut -d '=' -f 2-)

    key=$(echo "$key" | xargs)

    current_count=$((current_count + 1))

    printf "\r${MAGENTA}Processing:${RESET} 🔑 %-25s" "$key..."

    echo -n "$value" | gh secret set "$key"

    printf "\r${GREEN}✅ Synced:${RESET}    🔑 %-25s\n" "$key"

done < "$ENV_FILE"

echo ""
echo -e "${BOLD}${GREEN}🎉 All secrets have been set successfully!${RESET}"
echo -e "${CYAN}---------------------------------------------${RESET}"
echo -e "To verify keys (values are hidden), run: ${BOLD}gh secret list${RESET}"

tput cnorm
