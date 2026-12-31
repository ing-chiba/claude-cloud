#!/bin/bash
mkdir -p ~/.claude && cp -R "$(dirname "$0")/home/." ~/.claude/

# 結果は環境ごとに1つだけ保存されるので、リポジトリの有無で準備の中身を変えない
cat > /usr/local/bin/dev <<'CMD'
#!/bin/bash
# 使い方: リポジトリの中で dev <コマンド>   例: dev composer ci:check / dev npm test
set -euo pipefail
exec 9>/var/lock/dev; flock 9   # 同時に実行されても準備は1回だけにする

if ! docker info >/dev/null 2>&1; then
    pgrep -x dockerd >/dev/null || { rm -f /var/run/docker.pid; setsid dockerd >/var/log/dockerd.log 2>&1 </dev/null 9>&- & }
    for _ in {1..60}; do docker info >/dev/null 2>&1 && break; sleep 0.5; done
    docker info >/dev/null 2>&1 || { tail -n 20 /var/log/dockerd.log >&2; exit 1; }
fi

docker image inspect dev >/dev/null 2>&1 || docker build --network host -t dev - >&2 <<'DOCKERFILE'
FROM ubuntu:26.04
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    git unzip php8.5-cli php8.5-bcmath php8.5-curl php8.5-gd php8.5-intl php8.5-mbstring \
    php8.5-mysql php8.5-pgsql php8.5-sqlite3 php8.5-xml php8.5-zip && rm -rf /var/lib/apt/lists/*
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/
COPY --from=node:24-slim /usr/local/bin/node /usr/local/bin/
COPY --from=node:24-slim /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx
DOCKERFILE
[ $# -gt 0 ] || exit 0

# 証明書とプロキシは実行時に渡す（無ければ OS の証明書だけで動く）
ca=/root/.ccr/ca-bundle.crt; [ -f "$ca" ] || ca=/etc/ssl/certs/ca-certificates.crt
repo=$(git rev-parse --show-toplevel)
run() {
    docker run --rm --init --network host -v "$repo:$repo" -v /var/cache/dev:/root/.cache \
        -v "$ca:/etc/ssl/certs/ca-certificates.crt:ro" \
        -e SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt -e NODE_EXTRA_CA_CERTS=/etc/ssl/certs/ca-certificates.crt \
        -e HTTPS_PROXY -e https_proxy -e NO_PROXY -e no_proxy \
        -e COMPOSER_ALLOW_SUPERUSER=1 -e npm_config_cache=/root/.cache/npm -w "$1" dev "${@:2}"
}

# 依存は lock が変わったとき（と無いとき）だけ入れ直す
cwd=$PWD; cd "$repo"
php_deps() {
    [ -f composer.lock ] || return 0
    cmp -s composer.lock vendor/.lock && return 0
    run "$repo" composer install --no-interaction --no-progress >&2 && cp composer.lock vendor/.lock
}
node_deps() {
    [ -f package-lock.json ] || return 0
    cmp -s package-lock.json node_modules/.lock && return 0
    run "$repo" npm ci --prefer-offline --no-audit --no-fund >&2 && cp package-lock.json node_modules/.lock
}
php_deps & node_deps; wait $!
if [ -f artisan ] && [ ! -f .env ]; then cp .env.example .env; run "$repo" php artisan key:generate >&2; fi
flock -u 9
run "$cwd" "$@"
CMD
chmod +x /usr/local/bin/dev

# 失敗してもセッションは始められるようにする（次の dev 実行時にやり直す）
dev || echo 'dev: 準備に失敗。セッション内の dev 実行時にやり直します' >&2

# 保存されるファイルが壊れないよう dockerd を正しく止める
pkill -x dockerd && while pgrep -x dockerd >/dev/null; do sleep 0.2; done
exit 0
