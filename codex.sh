#!/bin/bash
# Codex のクラウドは管理者権限が無く、Docker の保存も容量を食うので、PHP は 1 ファイルの配布物を使う
set -euo pipefail
src=$(cd "$(dirname "$0")" && pwd)
mkdir -p ~/.codex ~/.agents/skills ~/.local/bin
cp "$src/home/CLAUDE.md" ~/.codex/AGENTS.md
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

curl -fsSL https://dl.static-php.dev/static-php-cli/bulk/php-8.5.8-cli-linux-x86_64.tar.gz | tar -xz -C ~/.local/bin php
curl -fsSL https://github.com/composer/composer/releases/latest/download/composer.phar -o ~/.local/bin/composer
chmod +x ~/.local/bin/php ~/.local/bin/composer
