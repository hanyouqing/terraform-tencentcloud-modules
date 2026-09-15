.PHONY: help fmt fmt-check validate validate-prep validate-modules validate-examples lint docs clean list-modules list-examples install-tools pre-commit ci

.DEFAULT_GOAL := help

TERRAFORM_VERSION ?= 1.14.2

help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  %-20s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

fmt: ## Format all Terraform and Terragrunt HCL files
	@terraform fmt -recursive
	@if command -v terragrunt >/dev/null 2>&1; then \
		terragrunt hclfmt --working-dir terragrunt; \
	else \
		echo "terragrunt not found; skipping terragrunt hclfmt."; \
	fi

fmt-check: ## Check Terraform formatting
	@terraform fmt -check -recursive

validate-prep: ## Ensure plugin cache dir exists
	@mkdir -p "$$HOME/.terraform.d/plugin-cache"

validate-modules: validate-prep ## Validate all modules
	@set -e; \
	for dir in */; do \
		dir=$${dir%/}; \
		[ -f "$$dir/main.tf" ] || continue; \
		echo "Validating $$dir..."; \
		(cd "$$dir" && terraform init -backend=false -input=false >/dev/null && terraform validate); \
	done

validate-examples: validate-prep ## Validate all examples
	@set -e; \
	for dir in $$(find . -type f -name '*.tf' -path '*/examples/*' \
		-not -path '*/.terraform/*' 2>/dev/null | sed 's|/[^/]*$$||' | sort -u); do \
		echo "Validating $$dir..."; \
		(cd "$$dir" && terraform init -backend=false -input=false >/dev/null && terraform validate); \
	done

validate: validate-modules validate-examples ## Validate modules and examples

lint: ## Run tflint
	@if command -v tflint >/dev/null; then \
		tflint --init >/dev/null 2>&1 || true; \
		if [ -f .tflint.hcl ]; then tflint --config .tflint.hcl --recursive; else tflint --recursive; fi; \
	else \
		echo "tflint not installed"; exit 1; \
	fi

docs: ## Generate module documentation with terraform-docs
	@if command -v terraform-docs >/dev/null; then \
		for dir in */; do \
			[ -f "$$dir/main.tf" ] || continue; \
			echo "Generating docs for $$dir..."; \
			(cd "$$dir" && terraform-docs markdown --output-file README.md --output-mode inject --sort-by name .) || true; \
		done; \
	else \
		echo "terraform-docs not installed"; exit 1; \
	fi

list-modules: ## List modules
	@ls -d */ 2>/dev/null | sed 's|/||' | while read dir; do [ -f "$$dir/main.tf" ] && echo "$$dir"; done

list-examples: ## List examples
	@find . -type f -name '*.tf' -path '*/examples/*' -not -path '*/.terraform/*' 2>/dev/null | sed 's|/[^/]*$$||' | sort -u

clean: ## Remove Terraform local state/cache
	@find . -type d -name ".terraform" -exec rm -rf {} + 2>/dev/null || true
	@find . -type f \( -name "*.tfstate" -o -name "*.tfstate.*" -o -name ".terraform.lock.hcl" -o -name "crash.log" \) -delete 2>/dev/null || true

install-tools: ## Install recommended tools (macOS Homebrew)
	@command -v terraform-docs >/dev/null || brew install terraform-docs
	@command -v tflint >/dev/null || brew install tflint
	@command -v tfsec >/dev/null || brew install tfsec
	@command -v terragrunt >/dev/null || brew install terragrunt

pre-commit: fmt-check validate ## Run pre-commit checks

ci: fmt-check validate ## Run CI checks
