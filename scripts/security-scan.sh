#!/bin/bash

# Security Scan Script for Docker Slim
# This script performs comprehensive security scanning and vulnerability detection

set -e

echo "==================================="
echo "Docker Slim Security Scan"
echo "==================================="

SCAN_DATE=$(date +"%Y-%m-%d %H:%M:%S")
REPORT_DIR="security-reports"
mkdir -p $REPORT_DIR

echo "[*] Scan started at: $SCAN_DATE"
echo ""

# Check if Go is installed
if ! command -v go &> /dev/null; then
    echo "[!] Go is not installed. Please install Go to run security scans."
    echo "    Visit: https://golang.org/doc/install"
    exit 1
fi

# Function to check for security tools
check_tool() {
    local tool=$1
    if ! command -v $tool &> /dev/null; then
        echo "[!] $tool is not installed."
        return 1
    else
        echo "[+] $tool is installed"
        return 0
    fi
}

# Install security scanning tools if not present
echo "[*] Checking security scanning tools..."
echo ""

# Install gosec (Go security checker)
if ! check_tool gosec; then
    echo "[*] Installing gosec..."
    go install github.com/securego/gosec/v2/cmd/gosec@latest
fi

# Install nancy (vulnerability scanner for Go dependencies)
if ! check_tool nancy; then
    echo "[*] Installing nancy..."
    go install github.com/sonatype-nexus-community/nancy@latest
fi

# Install staticcheck
if ! check_tool staticcheck; then
    echo "[*] Installing staticcheck..."
    go install honnef.co/go/tools/cmd/staticcheck@latest
fi

echo ""
echo "==================================="
echo "Running Security Scans"
echo "==================================="
echo ""

# 1. Dependency Vulnerability Scan
echo "[1/5] Scanning dependencies for vulnerabilities..."
echo "-------------------------------------"
if [ -f "go.sum" ]; then
    go list -json -deps ./... 2>/dev/null | nancy sleuth 2>&1 | tee "$REPORT_DIR/dependency-scan-$(date +%Y%m%d).txt" || true
    echo ""
else
    echo "[!] go.sum not found. Run 'go mod download' first."
fi

# 2. Static Security Analysis with gosec
echo "[2/5] Running static security analysis..."
echo "-------------------------------------"
gosec -fmt json -out "$REPORT_DIR/gosec-report-$(date +%Y%m%d).json" -severity medium ./... 2>/dev/null || true
gosec -fmt text -severity medium ./... 2>&1 | tee "$REPORT_DIR/gosec-report-$(date +%Y%m%d).txt" || true
echo ""

# 3. Check for hardcoded secrets
echo "[3/5] Scanning for hardcoded secrets..."
echo "-------------------------------------"
# Basic pattern matching for common secret patterns
grep -r -E "(api[_-]?key|api[_-]?secret|auth[_-]?token|password|passwd|pwd|secret[_-]?key|private[_-]?key)" \
    --include="*.go" \
    --include="*.yaml" \
    --include="*.yml" \
    --include="*.json" \
    --include="*.env" \
    --exclude-dir=vendor \
    --exclude-dir=.git \
    . 2>/dev/null | tee "$REPORT_DIR/secrets-scan-$(date +%Y%m%d).txt" || true

if [ ! -s "$REPORT_DIR/secrets-scan-$(date +%Y%m%d).txt" ]; then
    echo "[+] No hardcoded secrets found"
fi
echo ""

# 4. Check for insecure functions
echo "[4/5] Checking for insecure functions..."
echo "-------------------------------------"
INSECURE_PATTERNS=(
    "md5.Sum"
    "sha1.Sum"
    "rand.Read"
    "http.ListenAndServe"
    "tls.Config{InsecureSkipVerify"
    "exec.Command"
    "os.Exec"
    "template.HTML"
    "template.JS"
    "template.URL"
)

for pattern in "${INSECURE_PATTERNS[@]}"; do
    result=$(grep -r "$pattern" --include="*.go" --exclude-dir=vendor . 2>/dev/null || true)
    if [ ! -z "$result" ]; then
        echo "[!] Found usage of potentially insecure function: $pattern"
        echo "$result" >> "$REPORT_DIR/insecure-functions-$(date +%Y%m%d).txt"
    fi
done

if [ ! -f "$REPORT_DIR/insecure-functions-$(date +%Y%m%d).txt" ]; then
    echo "[+] No insecure functions detected"
fi
echo ""

# 5. Check Go version for known vulnerabilities
echo "[5/5] Checking Go version..."
echo "-------------------------------------"
GO_VERSION=$(go version | awk '{print $3}')
echo "Current Go version: $GO_VERSION"

# Check if Go version is outdated (considering 1.19+ as secure)
MIN_VERSION="go1.19"
if [[ "$GO_VERSION" < "$MIN_VERSION" ]]; then
    echo "[!] Warning: Go version is outdated. Consider upgrading to Go 1.19 or later."
    echo "    Current: $GO_VERSION"
    echo "    Recommended: go1.20 or later"
else
    echo "[+] Go version is up to date"
fi
echo ""

# Generate summary report
echo "==================================="
echo "Security Scan Summary"
echo "==================================="
echo "Scan completed at: $(date +"%Y-%m-%d %H:%M:%S")"
echo "Reports saved in: $REPORT_DIR/"
echo ""

# Count issues
if [ -f "$REPORT_DIR/gosec-report-$(date +%Y%m%d).txt" ]; then
    GOSEC_ISSUES=$(grep -c "Severity:" "$REPORT_DIR/gosec-report-$(date +%Y%m%d).txt" 2>/dev/null || echo "0")
    echo "Static Analysis Issues: $GOSEC_ISSUES"
fi

if [ -f "$REPORT_DIR/secrets-scan-$(date +%Y%m%d).txt" ] && [ -s "$REPORT_DIR/secrets-scan-$(date +%Y%m%d).txt" ]; then
    SECRET_ISSUES=$(wc -l < "$REPORT_DIR/secrets-scan-$(date +%Y%m%d).txt")
    echo "Potential Secrets Found: $SECRET_ISSUES"
fi

echo ""
echo "[*] Security scan complete!"
echo "[*] Review the reports in $REPORT_DIR/ for detailed findings."
echo ""

# Return non-zero if critical issues found
if [ -f "$REPORT_DIR/gosec-report-$(date +%Y%m%d).txt" ]; then
    if grep -q "HIGH" "$REPORT_DIR/gosec-report-$(date +%Y%m%d).txt" 2>/dev/null; then
        echo "[!] HIGH severity issues found. Please review and fix immediately."
        exit 1
    fi
fi

exit 0