#!/bin/bash
# Codex のクラウドは管理者権限が無く、Docker の保存も容量を食うので、PHP は 1 ファイルの配布物を使う
set -euo pipefail
src=$(cd "$(dirname "$0")" && pwd)
mkdir -p ~/.codex ~/.agents/skills ~/.local/bin ~/.cache
{ grep -vE '^- (PHP、Node、DB は|Docker は)' "$src/home/CLAUDE.md"; echo '- リポジトリ内の検査は `dev <コマンド>` で実行する'; } > ~/.codex/AGENTS.md
cp -R "$src/home/skills/." ~/.agents/skills/

cat > ~/.local/bin/dev <<'CMD'
#!/bin/bash
# 使い方: リポジトリの中で dev <コマンド>   例: dev composer ci:check / dev npm test
set -euo pipefail
export PATH="$HOME/.local/bin:$PATH"
exec 9>"$HOME/.cache/dev.lock"; flock 9   # 同時に実行されても準備は1回だけにする
cwd=$PWD; cd "$(git rev-parse --show-toplevel)"
php_deps() {
    [ -f composer.lock ] || return 0
    cmp -s composer.lock vendor/.lock && return 0
    composer install --no-interaction --no-progress >&2 && cp composer.lock vendor/.lock
}
node_deps() {
    [ -f package-lock.json ] || return 0
    cmp -s package-lock.json node_modules/.lock && return 0
    npm ci --prefer-offline --no-audit --no-fund >&2 && cp package-lock.json node_modules/.lock
}
php_deps & node_deps; wait $!
if [ -f artisan ] && [ ! -f .env ]; then cp .env.example .env; php artisan key:generate >&2; fi
flock -u 9
cd "$cwd"; exec "$@"
CMD
chmod +x ~/.local/bin/dev

tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
fetch() {   # fetch <URL> <SHA-256> <保存名>
    curl -fsSL "$1" -o "$tmp/$3"
    echo "$2  $tmp/$3" | sha256sum -c - >&2
}
fetch https://dl.static-php.dev/static-php-cli/bulk/php-8.5.8-cli-linux-x86_64.tar.gz \
    bfaa12e0f6f5788259bc20d0d3f08e1e851bce7f05d43e38fb77041e12a32663 php.tar.gz
fetch https://github.com/composer/composer/releases/download/2.11.4/composer.phar \
    564e8ef1c09f08d3e3244b652e61379ee5153a8ea014debce0490ac9f81ec8de composer
tar -xzf "$tmp/php.tar.gz" -C ~/.local/bin php
install -m 755 "$tmp/composer" ~/.local/bin/composer
chmod +x ~/.local/bin/php
