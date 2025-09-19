#!/bin/bash

# Security Scanning Script for SlimToolkit
# Runs comprehensive security scans and generates reports

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
REPORT_DIR="security-reports"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
REPORT_FILE="${REPORT_DIR}/security-scan-${TIMESTAMP}.txt"

# Create reports directory
mkdir -p "$REPORT_DIR"

echo -e "${BLUE}=== SlimToolkit Security Scan ===${NC}"
echo "Report will be saved to: $REPORT_FILE"
echo

# Function to print section headers
print_section() {
    echo -e "\n${BLUE}=== $1 ===${NC}"
    echo "=== $1 ===" >> "$REPORT_FILE"
}

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Start report
echo "SlimToolkit Security Scan Report" > "$REPORT_FILE"
echo "Generated: $(date)" >> "$REPORT_FILE"
echo "========================================" >> "$REPORT_FILE"

# 1. Go Vulnerability Check
print_section "Go Vulnerability Scan (govulncheck)"
if command_exists govulncheck; then
    echo -e "${GREEN}Running govulncheck...${NC}"
    if govulncheck ./... 2>&1 | tee -a "$REPORT_FILE"; then
        echo -e "${GREEN}✓ govulncheck completed${NC}"
    else
        echo -e "${RED}✗ govulncheck found vulnerabilities${NC}"
    fi
else
    echo -e "${YELLOW}⚠ govulncheck not found, installing...${NC}"
    go install golang.org/x/vuln/cmd/govulncheck@latest
    echo "Running govulncheck..."
    govulncheck ./... 2>&1 | tee -a "$REPORT_FILE" || true
fi

# 2. Static Security Analysis with gosec
print_section "Static Security Analysis (gosec)"
if command_exists gosec; then
    echo -e "${GREEN}Running gosec...${NC}"
    if gosec -fmt=text ./... 2>&1 | tee -a "$REPORT_FILE"; then
        echo -e "${GREEN}✓ gosec completed successfully${NC}"
    else
        echo -e "${YELLOW}⚠ gosec found potential issues${NC}"
    fi
else
    echo -e "${YELLOW}⚠ gosec not found, please install manually${NC}"
    echo "Install with: curl -sfL https://raw.githubusercontent.com/securecodewarrior/gosec/master/install.sh | sh -s"
fi

# 3. Dependency Analysis
print_section "Dependency Security Analysis"
echo -e "${GREEN}Analyzing go.mod dependencies...${NC}"
echo "Direct dependencies with versions:" >> "$REPORT_FILE"
grep -E "^[[:space:]]*[^[:space:]]+[[:space:]]+v" go.mod >> "$REPORT_FILE"

echo "Checking for known vulnerable patterns..." >> "$REPORT_FILE"
if grep -i "v0\|alpha\|beta\|rc\|dev" go.mod; then
    echo -e "${YELLOW}⚠ Found pre-release dependencies${NC}"
    echo "WARNING: Pre-release dependencies found" >> "$REPORT_FILE"
else
    echo -e "${GREEN}✓ No pre-release dependencies found${NC}"
fi

# 4. File Permission Check
print_section "File Permission Security Check"
echo -e "${GREEN}Checking file permissions...${NC}"
echo "Checking for world-writable files:" >> "$REPORT_FILE"
find . -type f -perm -002 -not -path "./.git/*" -not -path "./vendor/*" 2>/dev/null >> "$REPORT_FILE" || echo "No world-writable files found" >> "$REPORT_FILE"

echo "Checking for executable scripts:" >> "$REPORT_FILE"
find . -type f -executable -name "*.sh" -o -name "*.py" -o -name "*.pl" 2>/dev/null >> "$REPORT_FILE" || echo "No executable scripts found" >> "$REPORT_FILE"

# 5. Secrets Detection
print_section "Secrets and Credentials Check"
echo -e "${GREEN}Scanning for potential secrets...${NC}"
echo "Checking for potential secrets (excluding vendor/):" >> "$REPORT_FILE"

# Common secret patterns
SECRET_PATTERNS=(
    "password\s*=\s*['\"][^'\"]*['\"]"
    "api[_-]?key\s*=\s*['\"][^'\"]*['\"]"
    "secret\s*=\s*['\"][^'\"]*['\"]"
    "token\s*=\s*['\"][^'\"]*['\"]"
    "-----BEGIN\s+(RSA\s+)?PRIVATE KEY-----"
    "github\.com/[^/]+/[^/]+\.git"
)

for pattern in "${SECRET_PATTERNS[@]}"; do
    echo "Checking pattern: $pattern" >> "$REPORT_FILE"
    if grep -rE -i "$pattern" . --exclude-dir=vendor --exclude-dir=.git --exclude="*.md" 2>/dev/null; then
        echo "FOUND: $pattern" >> "$REPORT_FILE"
        echo -e "${RED}✗ Found potential secrets matching: $pattern${NC}"
    else
        echo "CLEAN: $pattern" >> "$REPORT_FILE"
    fi
done

# 6. Container Security (if Docker available)
print_section "Container Security Check"
if command_exists docker; then
    echo -e "${GREEN}Docker available, checking container security...${NC}"

    # Check if we have any Dockerfiles
    if find . -name "Dockerfile*" -not -path "./vendor/*" | head -1 | grep -q .; then
        echo "Found Dockerfiles:" >> "$REPORT_FILE"
        find . -name "Dockerfile*" -not -path "./vendor/*" >> "$REPORT_FILE"

        # Basic Dockerfile security checks
        echo "Dockerfile security analysis:" >> "$REPORT_FILE"
        for dockerfile in $(find . -name "Dockerfile*" -not -path "./vendor/*"); do
            echo "Analyzing $dockerfile:" >> "$REPORT_FILE"

            # Check for running as root
            if grep -q "USER root\|USER 0" "$dockerfile" 2>/dev/null; then
                echo "WARNING: Running as root user found in $dockerfile" >> "$REPORT_FILE"
                echo -e "${YELLOW}⚠ Found root user in $dockerfile${NC}"
            fi

            # Check for latest tags
            if grep -q ":latest" "$dockerfile" 2>/dev/null; then
                echo "WARNING: Using latest tags in $dockerfile" >> "$REPORT_FILE"
                echo -e "${YELLOW}⚠ Found latest tags in $dockerfile${NC}"
            fi
        done
    else
        echo "No Dockerfiles found" >> "$REPORT_FILE"
    fi
else
    echo "Docker not available, skipping container checks" >> "$REPORT_FILE"
fi

# 7. Go Module Security
print_section "Go Module Security"
echo -e "${GREEN}Checking Go module integrity...${NC}"

if [ -f "go.sum" ]; then
    echo "go.sum file exists - good for integrity checking" >> "$REPORT_FILE"

    # Check if go.sum is up to date
    if go mod verify 2>&1 | tee -a "$REPORT_FILE"; then
        echo -e "${GREEN}✓ Go modules verified successfully${NC}"
    else
        echo -e "${RED}✗ Go module verification failed${NC}"
    fi
else
    echo -e "${YELLOW}⚠ No go.sum file found${NC}"
    echo "WARNING: No go.sum file for dependency integrity checking" >> "$REPORT_FILE"
fi

# Summary
print_section "Security Scan Summary"
echo -e "${BLUE}Security scan completed!${NC}"
echo "Scan completed at: $(date)" >> "$REPORT_FILE"
echo "Full report saved to: $REPORT_FILE"

# Quick summary
TOTAL_ISSUES=$(grep -c "WARNING:\|ERROR:\|✗\|FOUND:" "$REPORT_FILE" 2>/dev/null || echo "0")
echo "Total potential issues found: $TOTAL_ISSUES" >> "$REPORT_FILE"

if [ "$TOTAL_ISSUES" -eq 0 ]; then
    echo -e "${GREEN}✓ No critical security issues found${NC}"
else
    echo -e "${YELLOW}⚠ Found $TOTAL_ISSUES potential security issues${NC}"
    echo -e "${YELLOW}Please review the report: $REPORT_FILE${NC}"
fi

echo
echo -e "${BLUE}Next steps:${NC}"
echo "1. Review the full report: $REPORT_FILE"
echo "2. Address any critical vulnerabilities"
echo "3. Update dependencies with 'go get -u' and 'go mod tidy'"
echo "4. Re-run this scan after fixes"
echo "5. Consider integrating this scan into your CI/CD pipeline"