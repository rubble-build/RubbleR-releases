#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

source "${RUBBLE_CI_RUNTIME:?}"
if ! rubble_hook_present prepare-release; then
  printf '[remote-release] prepare-release hook is absent or empty; skipping\n' >&2
  exit 0
fi

release_dir="$(rubble-exec mktemp -d "${RUBBLE_JOB_TEMP:?}/rubble-release.XXXXXXXX")"
export RUBBLE_RELEASE_DIR="${release_dir}"
release_stage=initializing
stage_started=${SECONDS}
cleanup_release() {
  local status=$?
  trap - EXIT
  if ((status != 0)); then
    printf '[remote-release] %s failed (exit %s) after %ss\n' "${release_stage}" "${status}" "$((SECONDS - stage_started))" >&2
  fi
  if ! rubble-exec rm -rf -- "${release_dir}"; then
    ((status != 0)) || status=1
  fi
  exit "${status}"
}
trap cleanup_release EXIT
rubble-exec mkdir -p -- "${release_dir}/assets"

script_dir="$(builtin cd -- "$(rubble-exec dirname -- "${BASH_SOURCE[0]}")" && builtin pwd)"
release_brick_files=(

  'store/4z/kz/brk-4zkzn2ytorf4seiuk64ffjrwj4h3pgh4yowwp7fm7fp5tukie34q-github-actions-stage2-seed.brick'

  'store/sb/jn/brk-sbjn5ne5aipisdez34nfayc6dugslc4vpoi6qwadczmasy5ye33a-github-actions-stage2-right-b.brick'

  'store/hr/ai/brk-hraiyasio6ddgyqxshuqn6lap2lfzq6k6q7zjy2du5rrlgik7oga-github-actions-stage2-right-a.brick'

  'store/j4/wv/brk-j4wv4qsmpu3hsuqo76rzfbhq3jqecxctxozpsg2rtmvmg3b7wz5a-github-actions-stage2-merge-right.brick'

  'store/oi/ca/brk-oicaztyov6bcrlwvmc3yfhcuugwfto5kedqdyzim26jne6lsrwcq-github-actions-stage2-left-b.brick'

  'store/rq/7i/brk-rq7iw4p3emrempwpfy46stukzu6fpk7ia5nxgaroed4j5r7heirq-github-actions-stage2-left-a.brick'

  'store/vv/id/brk-vvidum5gqlzozgzt3m23oadbyvfnvq6klg64zjvxhzh5bsw5fdcq-github-actions-stage2-merge-left.brick'

  'store/5s/pg/brk-5spg5jsxjdotb5mswro3qxm2kbcmepajlsvrnytvz4oxys7pu57a-github-actions-stage2-root.brick'

)
release_started=${SECONDS}
release_total=${#release_brick_files[@]}
release_index=0
printf '[remote-release] pulling %s inventory entries before prepare-release\n' "${release_total}" >&2
for relative in "${release_brick_files[@]}"; do
  release_index=$((release_index + 1))
  item_started=${SECONDS}
  release_stage="pull ${release_index}/${release_total}"
  stage_started=${SECONDS}
  printf '[remote-release] pull %s/%s started: %s\n' "${release_index}" "${release_total}" "${relative}" >&2
  if "${rubble}" --no-banner pull --depth 1 --unpack -r "${RUBBLE_REMOTE_STORE}" "${script_dir}/${relative}"; then
    printf '[remote-release] pull %s/%s completed in %ss: %s\n' "${release_index}" "${release_total}" "$((SECONDS - item_started))" "${relative}" >&2
  else
    status=$?
    printf '[remote-release] pull %s/%s failed (exit %s) after %ss: %s\n' "${release_index}" "${release_total}" "${status}" "$((SECONDS - item_started))" "${relative}" >&2
    exit "${status}"
  fi
done
printf '[remote-release] inventory pulls completed in %ss; prepare-release hook started\n' "$((SECONDS - release_started))" >&2
hook_started=${SECONDS}
release_stage=prepare-release
stage_started=${SECONDS}
rubble_run_hook prepare-release
printf '[remote-release] prepare-release hook completed in %ss\n' "$((SECONDS - hook_started))" >&2

shopt -s nullglob dotglob
assets=()
for asset in "${release_dir}/assets/"*; do
  [[ -f "${asset}" && ! -L "${asset}" ]] && assets+=("${asset}")
done
if ((${#assets[@]} == 0)); then
  printf '[remote-release] no prepared assets; skipping\n' >&2
  exit 0
fi

user_release_relative='../../.rubble/release.sh'
if [[ -s "${script_dir}/${user_release_relative}" ]]; then
  printf '[remote-release] publishing %s prepared assets\n' "${#assets[@]}" >&2
  publish_started=${SECONDS}
  release_stage=publish
  stage_started=${SECONDS}
  "${rubble}" script --inherit-env "${script_dir}/${user_release_relative}"
  printf '[remote-release] publish completed in %ss (total %ss)\n' "$((SECONDS - publish_started))" "$((SECONDS - release_started))" >&2
fi