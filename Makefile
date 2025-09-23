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

security-scan: ## run comprehensive security scan
	@echo "Running security scan..."
	@'$(CURDIR)/scripts/security-scan.sh' || true

security-fix: ## auto-fix security issues where possible
	@echo "Fixing security issues..."
	@go get -u ./...
	@go mod tidy

security-deps: ## check and update vulnerable dependencies
	@echo "Checking dependencies for vulnerabilities..."
	@go list -json -deps ./... | nancy sleuth || true
	@echo "Run 'make security-fix' to update dependencies"

security-quick: ## quick security check (gosec only)
	@echo "Running quick security check with gosec..."
	@gosec -fmt text -severity medium ./...

security-report: ## generate detailed security report
	@echo "Generating security report..."
	@mkdir -p security-reports
	@gosec -fmt json -out security-reports/gosec-report.json ./... 2>/dev/null || true
	@gosec -fmt html -out security-reports/gosec-report.html ./... 2>/dev/null || true
	@echo "Reports saved in security-reports/"

include $(CURDIR)/test/e2e-tests.mk

.PHONY: default help build_in_docker build_m1_in_docker build build_m1 build_dev fmt inspect tools test clean security-scan security-fix security-deps security-quick security-report
