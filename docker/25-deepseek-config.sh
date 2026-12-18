#!/bin/sh
set -eu

if [ -z "${DEEPSEEK_API_KEY:-}" ]; then
  echo "ERROR: DEEPSEEK_API_KEY environment variable is required." >&2
  exit 1
fi

DEEPSEEK_API_ORIGIN="${DEEPSEEK_API_ORIGIN:-https://api.deepseek.com}"
DEEPSEEK_API_ORIGIN="$(printf '%s' "$DEEPSEEK_API_ORIGIN" | sed 's:/*$::')"

for val in "$DEEPSEEK_API_KEY" "$DEEPSEEK_API_ORIGIN"; do
  case "$val" in
    *'"'*|*';'*|*'
'*)
      echo "ERROR: Environment variable contains unsupported characters." >&2
      exit 1
      ;;
  esac
done

DEEPSEEK_API_HOST="$(printf '%s' "$DEEPSEEK_API_ORIGIN" | sed -E 's#^[a-zA-Z][a-zA-Z0-9+.-]*://([^/]+).*#\1#')"
DEEPSEEK_SSL_NAME="$(printf '%s' "$DEEPSEEK_API_HOST" | sed -E 's#:[0-9]+$##')"

if [ -z "$DEEPSEEK_API_HOST" ] || [ "$DEEPSEEK_API_HOST" = "$DEEPSEEK_API_ORIGIN" ]; then
  echo "ERROR: DEEPSEEK_API_ORIGIN must be a valid http(s) URL." >&2
  exit 1
fi

NAMESERVERS="$(awk '/^nameserver[[:space:]]+/{print ($2 ~ /:/ ? "["$2"]" : $2)}' /etc/resolv.conf 2>/dev/null | tr '\n' ' ' | sed 's/[[:space:]]*$//')"
if [ -n "$NAMESERVERS" ]; then
  DEEPSEEK_RESOLVER_LINE="resolver ${NAMESERVERS} valid=60s;"
else
  DEEPSEEK_RESOLVER_LINE="resolver 1.1.1.1 8.8.8.8 valid=60s;"
fi

export DEEPSEEK_API_KEY DEEPSEEK_API_ORIGIN DEEPSEEK_API_HOST DEEPSEEK_SSL_NAME DEEPSEEK_RESOLVER_LINE

envsubst '${DEEPSEEK_API_KEY} ${DEEPSEEK_API_ORIGIN} ${DEEPSEEK_API_HOST} ${DEEPSEEK_SSL_NAME} ${DEEPSEEK_RESOLVER_LINE}' \
  < /etc/nginx/deepseek.conf.template \
  > /etc/nginx/conf.d/default.conf
