# philosophy - Makefile

# --- Python (only for the filesdump tool; the system Python, no venv) ---
PYTHON ?= python3

# --- Tree (folders not shown in the project tree) ---
TREE_IGNORE = node_modules|dist|build|.git|.idea|.vscode|.venv|__pycache__|.pytest_cache|tmp

# --- Phony targets ---
.PHONY: patch commit-hash
.PHONY: showtree gentree filesdump filesdump-detailed
.PHONY: help

# --- Collaboration ---
patch: ## Apply all *.patch files in the repo root, then move them to tmp/applied-patches/
	@ls *.patch >/dev/null 2>&1 || { echo "No *.patch files in the repo root"; exit 1; }
	git apply --check *.patch
	git apply *.patch
	@mkdir -p tmp/applied-patches
	mv *.patch tmp/applied-patches/

commit-hash: ## Copy the current commit hash to the clipboard, for the start of a session
	@printf 'Commit hash: `%s`' "$$(git rev-parse --short HEAD)" | pbcopy
	@echo "Commit hash copied to clipboard"

# --- Project Documentation ---
showtree: ## Display the project structure
	@tree --dirsfirst -I "$(TREE_IGNORE)" -L 3

gentree: ## Save the project structure to tmp/project_tree.txt
	@mkdir -p tmp
	@tree --dirsfirst -I "$(TREE_IGNORE)" > tmp/project_tree.txt
	@echo "Project tree saved to tmp/project_tree.txt"

filesdump: gentree ## Create a context dump for LLMs from manifest.lst
	@test -f manifest.lst || { echo "Error: manifest.lst not found"; exit 1; }
	$(PYTHON) tools/concat_files.py manifest.lst > tmp/filesdump.txt
	@echo "Filesdump created at tmp/filesdump.txt"

filesdump-detailed: gentree ## Create a context dump for LLMs, with per-file size details
	@test -f manifest.lst || { echo "Error: manifest.lst not found"; exit 1; }
	$(PYTHON) tools/concat_files.py --detailed --sort manifest.lst > tmp/filesdump.txt
	@echo "Filesdump created at tmp/filesdump.txt"

# --- Help ---
help: ## Show this help message
	@echo "philosophy - Available targets:"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2}'
	@echo ""
	@echo "Common workflows:"
	@echo "  make commit-hash       - Start of a session: commit hash to the clipboard"
	@echo "  make patch             - Apply the patches from a session"
