#!/bin/bash
# PHP や Node はここに入れず、各リポジトリの compose で動かす
mkdir -p ~/.claude && cp -R "$(dirname "$0")/home/." ~/.claude/

# クラウドの通信は独自の CA を通るので、build・run・exec の全コンテナにホストの CA を渡す。
# Docker の設定では build と exec に渡せないため、runc を包む
cat > /usr/local/bin/runc <<'RUNC'
#!/bin/bash
set -euo pipefail
ca=/run/host-ca.crt
pear=/usr/local/lib/php/PEAR/Downloader.php

edit() { local file=$1; shift; jq --arg ca "$ca" "$@" "$file" > "$file.new" && mv "$file.new" "$file"; }
add_env='. as $old | . + (["SSL_CERT_FILE", "CURL_CA_BUNDLE", "GIT_SSL_CAINFO", "NODE_EXTRA_CA_CERTS"]
    | map(select(. as $k | $old | all(startswith($k + "=") | not)) + "=" + $ca))'
mount='.mounts += [{destination: $to, source: $from, type: "bind", options: ["rbind", "ro"]}]'

args=("$@") cmd= bundle=$PWD process=
for i in "${!args[@]}"; do
    case ${args[i]} in
        create | run | exec) cmd=${cmd:-${args[i]}} ;;
        --bundle | -b) bundle=${args[i + 1]} ;;
        --process | -p) process=${args[i + 1]} ;;
    esac
done

config=$bundle/config.json
if [[ $cmd == exec && -f $process ]]; then
    edit "$process" ".env |= ($add_env)"
elif [[ $cmd =~ ^(create|run)$ && -f $config ]]; then
    edit "$config" --arg from /etc/ssl/certs/ca-certificates.crt --arg to "$ca" ".process.env |= ($add_env) | $mount"
    # pecl は HTTP/1.0 で取りに行くが、クラウドの出口は 1.1 しか受け付けない
    root=$(jq -r .root.path "$config"); [[ $root == /* ]] || root=$bundle/$root
    # イメージ内のリンクをたどってホストのファイルを読まないよう、実体がその場所にあるときだけ扱う
    if [[ -f $root$pear && $(realpath -e "$root$pear" 2>/dev/null) == "$(realpath -e "$root")$pear" ]]; then
        sed 's|HTTP/1\.0\\r\\n|HTTP/1.1\\r\\n|' "$root$pear" > "$bundle/Downloader.php"
        edit "$config" --arg from "$bundle/Downloader.php" --arg to "$pear" "$mount"
    fi
fi
exec /usr/bin/runc "$@"
RUNC
chmod +x /usr/local/bin/runc
exit 0
