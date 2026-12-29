#!/usr/bin/env bash
# Checks the types of the OmniWM config, on Linux as well: unknown settings,
# commands and properties, which OmniWM would reject. Takes the version of
# OmniWM to check against, or uses the one from flake.lock.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
repo=$(git rev-parse --show-toplevel)

nix() { command nix --extra-experimental-features 'nix-command flakes' "$@"; }
nixpkgs=$(nix eval --impure --raw --expr "(builtins.getFlake \"$repo\").inputs.nixpkgs.outPath")
version=${1:-$(nix eval --impure --raw --expr "(import $nixpkgs { system = \"aarch64-darwin\"; }).omniwm.version")}
lsp=$(nix build --no-link --print-out-paths "$nixpkgs#luau-lsp")/bin/luau-lsp

work=$(mktemp -d)
trap 'rm -rf "${work:?}"' EXIT
for file in omniwm omniwm-config; do
    curl -fsSL -o "$work/$file.d.luau" \
        "https://raw.githubusercontent.com/OmniNull/OmniWM/v$version/Sources/OmniWM/Resources/$file.d.luau"
done

# omniwm.nix writes the real one.
# The checker would look for the modules of a file called init one folder up.
cp settings.luau "$work/"
cp init.luau "$work/bindings.luau"
cat > "$work/apps.luau" <<'EOF'
return {
    firefox = "/firefox", kitty = "/kitty", tmux = "/tmux", btop = "/btop", wallpaper = "/wallpaper",
    agent = "omniwm", modifierDrag = true,
}
EOF

echo "Checking against OmniWM $version"
check() { "$lsp" analyze --platform=standard --flag:LuauSolverV2=true "$@"; }
failed=0
(cd "$work" && check --definitions=@omniwm=omniwm-config.d.luau settings.luau bindings.luau) || failed=1
# lib/look.luau extends a file that only OmniWM has.
# OmniWM calls render and trigger, which the checker takes for unused.
find shell/desktop \( -path '*/lib/*' -o -name init.luau \) -name '*.luau' ! -name look.luau -print0 |
    xargs -0 "$lsp" analyze --platform=standard --flag:LuauSolverV2=true --definitions=@omniwm="$work/omniwm.d.luau" 2>&1 |
    { ! grep -vE '^\[INFO\]|FunctionUnused'; } || failed=1
[[ $failed == 0 ]] && echo "All fine"
exit "$failed"
