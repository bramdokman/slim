default: build_in_docker ## build docker-slim in docker by default

build_in_docker:   ## build docker-slim in docker
	rm -rfv bin
	'$(CURDIR)/scripts/docker-builder.run.sh'

build_m1_in_docker:
	rm -rfv bin
	'$(CURDIR)/scripts/docker-builder-m1.run.sh'

build:  ## build docker-slim
	'$(CURDIR)/scripts/src.build.sh'

build_m1:  ## build docker-slim
	'$(CURDIR)/scripts/src.build.m1.sh'

build_dev:  ## build docker-slim for development (quickly), in bin/
	'$(CURDIR)/scripts/src.build.quick.sh'

fmt:  ## format all golang files
	'$(CURDIR)/scripts/src.fmt.sh'

help: ## prints out the menu of command options
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'

inspect: ## report suspicious constructs and linting errors
	'$(CURDIR)/scripts/src.inspect.sh'

tools: ## install necessary tools
	'$(CURDIR)/scripts/tools.get.sh'

## run unit tests
test: export GO_TEST_FLAGS ?=
test:
	'$(CURDIR)/scripts/src.test.sh'

clean: ## clean up
	'$(CURDIR)/scripts/src.cleanup.sh'

## Security targets
security-scan: ## run comprehensive security scans
	@echo "Running security scans..."
	@$(MAKE) security-deps || true
	@$(MAKE) security-gosec || true
	@$(MAKE) security-trivy || true
	@$(MAKE) security-secrets || true
	@$(MAKE) security-licenses || true
	@echo "Security scan complete. Check reports for details."

security-deps: ## check for vulnerable dependencies
	@echo "Checking for vulnerable dependencies..."
	@go list -json -m all | go run golang.org/x/vuln/cmd/govulncheck@latest ./... || echo "govulncheck not available"

security-gosec: ## run gosec static analysis
	@echo "Running gosec static analysis..."
	@go run github.com/securego/gosec/v2/cmd/gosec@latest -conf .gosec.json ./... || echo "gosec not available"

security-trivy: ## run trivy vulnerability scanner
	@echo "Running trivy vulnerability scanner..."
	@docker run --rm -v $(CURDIR):/src aquasec/trivy fs /src || echo "trivy not available"

security-secrets: ## scan for hardcoded secrets
	@echo "Scanning for secrets..."
	@docker run --rm -v $(CURDIR):/src trufflesecurity/trufflehog:latest filesystem /src --json || echo "trufflehog not available"

security-licenses: ## check license compliance
	@echo "Checking license compliance..."
	@go run github.com/google/go-licenses@latest check ./... || echo "go-licenses not available"

security-update-deps: ## update dependencies to fix vulnerabilities
	@echo "Updating dependencies..."
	@'$(CURDIR)/scripts/update-deps.sh'

security-pre-commit: ## install pre-commit hooks
	@echo "Installing pre-commit hooks..."
	@pip install pre-commit || echo "pip not available"
	@pre-commit install || echo "pre-commit not available"

include $(CURDIR)/test/e2e-tests.mk

.PHONY: default help build_in_docker build_m1_in_docker build build_m1 build_dev fmt inspect tools test clean security-scan security-deps security-gosec security-trivy security-secrets security-licenses security-update-deps security-pre-commit
