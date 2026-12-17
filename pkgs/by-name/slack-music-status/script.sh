#!/usr/bin/env bash

set -euo pipefail

perr() { printf "%s\n" "$*" >&2; }

# Reads a secret from the file named by "${name}_FILE" if set, otherwise
# from the "$name" environment variable. Trailing newlines are stripped.
read_secret() {
  local name=$1 required=$2
  local file_var="${name}_FILE"
  local value=''

  if [[ -n "${!file_var:-}" ]]; then
    if [[ ! -r "${!file_var}" ]]; then
      perr "Cannot read $file_var: ${!file_var}"
      exit 1
    fi
    value=$(<"${!file_var}")
  else
    value="${!name:-}"
  fi

  if [[ "$required" == required && -z "$value" ]]; then
    perr "Missing $name (set $name or $file_var)"
    exit 1
  fi

  printf '%s' "$value"
}

EMOJI=':musical_note:'
UA='User-Agent: Slack music status/1.0 ( sharparam@sharparam.com )'

LB_USERNAME=$(read_secret LB_USERNAME required)
LB_URL="https://api.listenbrainz.org/1/user/$LB_USERNAME/playing-now"
# $-expressions are interpreted by jq
# shellcheck disable=SC2016
LB_JQ_QUERY='.payload.listens[] | select(.playing_now == true) | .track_metadata | .additional_info as $i | {
  artist: .artist_name,
  album: .release_name,
  title: .track_name,
  duration: (
    if ($i.duration | type) == "number" then $i.duration
    elif ($i.duration_ms | type) == "number" then $i.duration_ms / 1000
    else null end | if . then floor else . end
  ),
  played: (if ($i.duration_played | type) == "number" then $i.duration_played | floor else null end)
}'

DEFAULT_EXPIRE=900
EXPIRE_BUFFER=30
MIN_EXPIRE=60

SLACK_TOKEN=$(read_secret SLACK_TOKEN required)
# When SLACK_TOKEN is a user token, the cookie is required as well
SLACK_COOKIE=$(read_secret SLACK_COOKIE optional)
SLACK_STATUS_GET='https://slack.com/api/users.profile.get'
SLACK_STATUS_SET='https://slack.com/api/users.profile.set'
SLACK_CT='Content-Type: application/json; charset=utf-8'

slack_curl() {
  curl -H "$UA" -H @<(
    printf 'Authorization: Bearer %s\n' "$SLACK_TOKEN"
    if [[ -n "$SLACK_COOKIE" ]]; then
      printf 'Cookie: %s\n' "$SLACK_COOKIE"
    fi
  ) "$@"
}

slack_status=$(slack_curl -sS "$SLACK_STATUS_GET" | jq -c '{ text: .profile.status_text, emoji: .profile.status_emoji }')
slack_emoji=$(jq -r .emoji <<<"$slack_status")

if [[ -n "$slack_emoji" && "$slack_emoji" != "$EMOJI" ]]; then
  perr "Slack status customized, not overriding"
  exit 0
fi

nowplaying=$(curl -sS -H "$UA" "$LB_URL" | jq -c "$LB_JQ_QUERY")

new_status_text=''
new_status_emoji=''
payload='{ "profile": { "status_text": "", "status_emoji": "" } }'

if [[ -n "$nowplaying" ]]; then
  artist=$(jq -r .artist <<<"$nowplaying")
  title=$(jq -r .title <<<"$nowplaying")

  new_status_text="$title - $artist"
  new_status_text=${new_status_text//\"/\\\"}
  new_status_emoji="$EMOJI"

  duration=$(jq -r '.duration // empty' <<<"$nowplaying")
  played=$(jq -r '.played // 0' <<<"$nowplaying")
  if [[ -n "$duration" ]]; then
    remaining=$((duration - played + EXPIRE_BUFFER))
    ((remaining < MIN_EXPIRE)) && remaining=$MIN_EXPIRE
  else
    remaining=$DEFAULT_EXPIRE
  fi
  expire=$(($(date '+%s') + remaining))

  if ((${#new_status_text} > 100)); then
    new_status_text="${new_status_text:0:99}…"
  fi

  payload="{ \"profile\": { \"status_text\": \"$new_status_text\", \"status_emoji\": \"$new_status_emoji\", \"status_expiration\": $expire } }"
fi

if [[ -z "$new_status_text" && -z "$new_status_emoji" && -z "$slack_emoji" ]]; then
  perr "New status variables empty, aborting"
  exit 0
fi

slack_curl -sSf -H "$SLACK_CT" -X POST --data-raw "$payload" "$SLACK_STATUS_SET" >/dev/null
