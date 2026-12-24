#!/usr/bin/env bash
# 詰まり取り: 20分おきに実行。BEHIND を1本だけ更新、2時間過ぎた auto-merge 無しに付ける。
set -euo pipefail
now=$(date +%s); updated=0
gh pr list --state open --json number,isDraft,mergeStateStatus,autoMergeRequest,createdAt,labels |
jq -c '.[]' | while read -r pr; do
  n=$(jq -r .number <<<"$pr")
  [ "$(jq -r .isDraft <<<"$pr")" = true ] && continue
  jq -e '.labels[]|select(.name=="blocked")' <<<"$pr" >/dev/null && continue
  created=$(jq -r .createdAt <<<"$pr"); [ -z "$created" ] || [ "$created" = null ] && continue
  age=$(( now - $(date -d "$created" +%s) ))
  state=$(jq -r .mergeStateStatus <<<"$pr")
  if [ "$state" = DIRTY ]; then echo "CONFLICT: #$n (報告のみ)"; continue; fi
  if [ "$(jq -r .autoMergeRequest <<<"$pr")" = null ] && [ $age -gt 7200 ]; then
    gh pr merge "$n" --auto --squash && echo "auto-merge: #$n"
  fi
  if [ "$state" = BEHIND ] && [ $updated -eq 0 ]; then
    gh pr update-branch "$n" && echo "updated: #$n" && updated=1
  fi
done
