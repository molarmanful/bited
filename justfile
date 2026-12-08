[working-directory: 'godot']
run *ARGS: build-rs
  godot {{ARGS}}

[working-directory: 'rust']
build-rs *ARGS:
  cargo build {{ARGS}}

[working-directory: 'godot']
ed *ARGS: build-rs
  godot -e {{ARGS}}

[working-directory: 'godot']
test *ARGS="-a test": build-rs
  GODOT_BIN="$(command -v godot)" addons/gdUnit4/runtest.sh {{ARGS}}

[script]
ver VER:
  perl -0pi -se '
    if ($v !~ /-/) {
      s/^## \[Unreleased\]$/$&\n\n## [$v] - $d/m or die;
      s{^\[unreleased\]: (.*)/compare/(.*)\.\.\.HEAD$}
       {[unreleased]: $1/compare/v$v...HEAD\n[$v]: $1/compare/$2...v$v}m or die;
    }
  ' -- -v='{{VER}}' -d="$(date +%F)" CHANGELOG.md
  printf '%s' '{{VER}}' > VERSION
  nix fmt CHANGELOG.md
  nix build .#build-check
  git commit -m 'chore: release v{{VER}}' VERSION CHANGELOG.md
  git tag -m 'v{{VER}}' 'v{{VER}}'
  git push --atomic origin HEAD 'v{{VER}}'

docs:
  uv run zensical serve
