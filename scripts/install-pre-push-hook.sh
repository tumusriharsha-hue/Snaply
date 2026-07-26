#!/bin/sh

# Installs Snaply's checked-in pre-push check without overwriting an existing hook.
set -u

repo_root=$(git rev-parse --show-toplevel 2>/dev/null) || {
  echo "ERROR: Run this script from inside the Snaply repository."
  exit 2
}
hook_path="$repo_root/.git/hooks/pre-push"

if [ -e "$hook_path" ]; then
  echo "ERROR: Existing pre-push hook found at $hook_path; it was not changed."
  echo "Move it aside or merge it with scripts/pre-push-check.sh manually."
  exit 1
fi

cat > "$hook_path" <<'EOF'
#!/bin/sh
exec "$(git rev-parse --show-toplevel)/scripts/pre-push-check.sh"
EOF
chmod +x "$hook_path"
echo "Installed Snaply pre-push hook."
