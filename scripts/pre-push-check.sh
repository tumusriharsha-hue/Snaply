#!/bin/sh

# Read-only pre-push safety checks for Snaply. This script never stages, deletes, or rewrites files.
set -u

repo_root=$(git rev-parse --show-toplevel 2>/dev/null) || {
  echo "ERROR: Run this script from inside a Git repository."
  exit 2
}
cd "$repo_root" || exit 2

errors=0
warnings=0

error() {
  printf 'ERROR: %s\n' "$1"
  errors=$((errors + 1))
}

warning() {
  printf 'WARNING: %s\n' "$1"
  warnings=$((warnings + 1))
}

section() {
  printf '\n== %s ==\n' "$1"
}

secret_pattern='(API[_-]?KEY|SECRET|TOKEN|PASSWORD|PRIVATE[_-]?KEY|CLIENT[_-]?SECRET|DATABASE_URL)[[:space:]]*[:=][[:space:]]*[^[:space:]]+|Authorization:[[:space:]]*Bearer|Bearer[[:space:]]+[A-Za-z0-9._-]{12,}|sk-[A-Za-z0-9_-]{12,}|ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|AIza[A-Za-z0-9_-]{20,}|eyJ[A-Za-z0-9._-]{20,}'

section "Git state"
if ! git diff --quiet || ! git diff --cached --quiet; then
  warning "Working tree or index is not clean; review git status before pushing."
fi

section "Tracked sensitive files"
tracked_sensitive=$(git ls-files | grep -Ei '(^|/)(\.env(\..*)?|.*\.(p12|cer|mobileprovision|pem|key|ipa|xcarchive|dSYM|sqlite|db)|Secrets\.xcconfig|Local\.xcconfig)$' || true)
if [ -n "$tracked_sensitive" ]; then
  error "Sensitive or generated files are tracked: $(printf '%s' "$tracked_sensitive" | tr '\n' ' ')"
fi

tracked_private_data=$(git ls-files | grep -E '(^|/)(Screenshots|ImportedScreenshots|TestUserData|LocalData)/' || true)
if [ -n "$tracked_private_data" ]; then
  error "Potential private runtime data is tracked: $(printf '%s' "$tracked_private_data" | tr '\n' ' ')"
fi

section "Secret-like patterns"
# Print filenames only, never matching content.
secret_files=$(git grep -lE "$secret_pattern" -- ':!*.png' ':!*.jpg' ':!*.jpeg' 2>/dev/null || true)
if [ -n "$secret_files" ]; then
  warning "Review secret-like pattern matches (filenames only): $(printf '%s' "$secret_files" | tr '\n' ' ')"
fi

section "Repository hygiene"
machine_files=$(git ls-files | grep -E '(^|/)(xcuserdata|DerivedData|build)/|\.xcuserstate$|\.xccheckout$|\.xcscmblueprint$' || true)
if [ -n "$machine_files" ]; then
  error "Machine-specific files are tracked: $(printf '%s' "$machine_files" | tr '\n' ' ')"
fi

conflict_files=$(git grep -lE '^(<<<<<<<|=======|>>>>>>>)' 2>/dev/null || true)
if [ -n "$conflict_files" ]; then
  error "Merge-conflict markers found in: $(printf '%s' "$conflict_files" | tr '\n' ' ')"
fi

todo_files=$(git grep -lE 'TODO.*(security|privacy)|FIXME.*(security|privacy)' -- ':!scripts/pre-push-check.sh' 2>/dev/null || true)
if [ -n "$todo_files" ]; then
  warning "Security/privacy TODO markers need review: $(printf '%s' "$todo_files" | tr '\n' ' ')"
fi

large_files=''
while IFS= read -r file; do
  [ -f "$file" ] || continue
  size=$(stat -f '%z' "$file" 2>/dev/null || printf '0')
  if [ "$size" -gt 5242880 ]; then
    large_files="$large_files$file ($size bytes)\n"
  fi
done <<EOF
$(git ls-files)
EOF
if [ -n "$large_files" ]; then
  warning "Tracked files larger than 5 MB: $(printf '%b' "$large_files" | tr '\n' ' ')"
fi

section "Logging"
log_files=$(git grep -lE 'print\(|debugPrint\(|NSLog\(|os_log\(|Logger\(' -- '*.swift' 2>/dev/null || true)
if [ -n "$log_files" ]; then
  warning "Review logging to ensure it remains DEBUG-only and sanitized: $(printf '%s' "$log_files" | tr '\n' ' ')"
fi

section "Optional Xcode checks"
if ! command -v xcodebuild >/dev/null 2>&1; then
  warning "xcodebuild is unavailable; build and tests were skipped."
elif [ "${SNAPLY_RUN_XCODE_CHECKS:-0}" != "1" ]; then
  warning "Xcode checks skipped. Run SNAPLY_RUN_XCODE_CHECKS=1 scripts/pre-push-check.sh before a release push."
else
  if xcodebuild -project Snaply.xcodeproj -scheme Snaply -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' build; then
    echo "Xcode Debug build passed."
  else
    error "Xcode Debug build failed."
  fi
fi

section "Result"
if [ "$errors" -gt 0 ]; then
  printf 'FAILED: %s error(s), %s warning(s).\n' "$errors" "$warnings"
  exit 1
fi
printf 'PASSED WITH %s warning(s).\n' "$warnings"
