#!/usr/bin/env bash
# Builds a minimal Hugo site that imports this module from the working tree,
# using every partial, and checks what it publishes. CI runs it on the oldest
# and newest supported Hugo; run it locally with: .github/hugo-smoke.sh [hugo]
set -euo pipefail

hugo="${1:-hugo}"
theme="$(cd "$(dirname "$0")/.." && pwd)"
site="$(mktemp -d)"
trap 'rm -rf "$site"' EXIT

mkdir -p "$site/layouts" "$site/content"
cat > "$site/hugo.toml" <<'EOF'
baseURL = "https://example.org/"
title = "smoke"
disableKinds = ["taxonomy", "term", "RSS", "sitemap"]
[module]
  [[module.imports]]
    path = "github.com/ashahide/shell-theme"
[params.shellTheme]
  user = "andy"
  host = "smoke"
[menus]
  [[menus.main]]
    name = "Welcome"
    pageRef = "/"
EOF
printf '+++\ntitle = "Welcome"\n+++\nHello.\n' > "$site/content/_index.md"
cat > "$site/layouts/home.html" <<'EOF'
<!DOCTYPE html><html lang="en"><head><meta charset="utf-8">
{{ partial "shell-theme/head.html" . }}</head><body>
{{ partial "shell-theme/header.html" . }}
<div class="content"><main><h1>{{ .Title }}</h1><p>{{ partial "shell-theme/shell-path.html" . }}</p></main>
{{ partial "shell-theme/statusline.html" (dict "page" . "version" "1.0" "updated" .Lastmod) }}</div>
</body></html>
EOF
cat > "$site/layouts/404.html" <<'EOF'
<!DOCTYPE html><html lang="en"><head><meta charset="utf-8">
{{ partial "shell-theme/head.html" . }}</head><body>
{{ partial "shell-theme/header.html" . }}
<div class="content"><main>{{ partial "shell-theme/notfound.html" (dict "home" "welcome") }}</main></div>
</body></html>
EOF

HUGO_MODULE_REPLACEMENTS="github.com/ashahide/shell-theme -> $theme" \
  "$hugo" --source "$site" --gc --minify --panicOnWarning --quiet

out="$site/public"
for f in index.html 404.html favicon.svg fonts/JetBrainsMono-OFL.txt; do
  [ -e "$out/$f" ] || { echo "missing: $f" >&2; exit 1; }
done
ls "$out"/shell-theme/shell-theme.min.*.css "$out"/shell-theme/shell-theme.min.*.js >/dev/null
if find "$out" -name '*.test.mjs' | grep -q .; then echo "test files published" >&2; exit 1; fi
grep -q 'prompt-user>andy<' "$out/index.html" || { echo "prompt header missing" >&2; exit 1; }
echo "hugo smoke build ok ($("$hugo" version | cut -d' ' -f2))"
