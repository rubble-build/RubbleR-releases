# Source with: RUNTIME TARGET CONFIG_FILE CREDENTIALS_FILE.
# This library defines metadata/functions and performs only local read-only queries.
# Public CONFIG/RESOURCES/PATH_OUTPUT/RUN_OUTPUT arguments are variable names.
# Helpers hold zero global state; every helper reads its context from caller-owned CONFIG.
# Helpers never install traps or change the caller's cwd or shell options.

_rubble_publish_error() { printf '[remote-publish] ERROR: %s\n' "$*" >&2; return 1; }
_rubble_publish_log() { printf '[remote-publish] %s\n' "$*" >&2; }

_rubble_publish_api() (
  local -n __rp_api_cfg="$1"
  shift
  [[ -n "${__rp_api_cfg[rubble]:-}" ]] || { _rubble_publish_error 'CONFIG[rubble] must be set'; return 1; }
  export RUBBLE_EXECUTABLE="${__rp_api_cfg[rubble]}"
  if [[ -n "${__rp_api_cfg[config]:-}" ]]; then export RUBBLE_CONFIG="${__rp_api_cfg[config]}"; else unset RUBBLE_CONFIG; fi
  if [[ -n "${__rp_api_cfg[credentials]:-}" ]]; then export RUBBLE_CREDENTIALS="${__rp_api_cfg[credentials]}"; else unset RUBBLE_CREDENTIALS; fi
  if [[ -n "${__rp_api_cfg[jenkins_url]:-}" ]]; then export RUBBLE_PUBLISH_CONFIG_JENKINS_URL="${__rp_api_cfg[jenkins_url]}"; else unset RUBBLE_PUBLISH_CONFIG_JENKINS_URL; fi
  unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR GIT_PREFIX GIT_IMPLICIT_WORK_TREE GIT_OBJECT_DIRECTORY GIT_ALTERNATE_OBJECT_DIRECTORIES GIT_SHALLOW_FILE GIT_GRAFT_FILE GIT_NAMESPACE
  "${__rp_api_cfg[rubble]}" -q api publish "$@"
)

_rubble_publish_policy_args() {
  local -n __rp_pa_cfg="$1" __rp_pa_out="$3"
  local __rp_include_polling="$2"
  __rp_pa_out=(
    --manifest "${__rp_pa_cfg[manifest]-}"
    --target "${__rp_pa_cfg[target]-}"
  )
  if [[ -n "${__rp_pa_cfg[repository]:-}" ]]; then
    __rp_pa_out+=(--repository "${__rp_pa_cfg[repository]}")
  fi
  if [[ "$__rp_include_polling" == 1 ]]; then
    __rp_pa_out+=(
      --registration-timeout "${__rp_pa_cfg[registration_timeout]-}"
      --registration-interval "${__rp_pa_cfg[registration_interval]-}"
      --build-timeout "${__rp_pa_cfg[build_timeout]-}"
      --status-interval "${__rp_pa_cfg[status_interval]-}"
    )
  fi
  if [[ -n "${__rp_pa_cfg[wait]+x}" ]]; then __rp_pa_out+=(--wait "${__rp_pa_cfg[wait]}"); fi
  if [[ -n "${__rp_pa_cfg[github_repository]:-}" ]]; then __rp_pa_out+=(--github-repository "${__rp_pa_cfg[github_repository]}"); fi
  if [[ -n "${__rp_pa_cfg[github_host]:-}" ]]; then __rp_pa_out+=(--github-host "${__rp_pa_cfg[github_host]}"); fi
  if [[ -n "${__rp_pa_cfg[gitlab_project]:-}" ]]; then __rp_pa_out+=(--gitlab-project "${__rp_pa_cfg[gitlab_project]}"); fi
  if [[ -n "${__rp_pa_cfg[service_url]:-}" ]]; then __rp_pa_out+=(--service-url "${__rp_pa_cfg[service_url]}"); fi
  if [[ -n "${__rp_pa_cfg[jenkins_user]:-}" ]]; then __rp_pa_out+=(--jenkins-user "${__rp_pa_cfg[jenkins_user]}"); fi
  if [[ -n "${__rp_pa_cfg[jenkins_token_file]:-}" ]]; then __rp_pa_out+=(--jenkins-token-file "${__rp_pa_cfg[jenkins_token_file]}"); fi
  if [[ -n "${__rp_pa_cfg[pipeline_name]:-}" ]]; then __rp_pa_out+=(--pipeline-name "${__rp_pa_cfg[pipeline_name]}"); fi
}

rubble_git() {
  [[ $# -ge 2 ]] || { _rubble_publish_error 'rubble_git requires CONFIG SUBCOMMAND [ARGS...]'; return 1; }
  local -n __rp_git_cfg="$1"
  local __rp_git_name="$1"
  shift
  _rubble_publish_api "$__rp_git_name" git --repository "${__rp_git_cfg[repository]-}" -- "$@"
}

rubble_publish_check_worktree() {
  [[ $# -ge 1 ]] || { _rubble_publish_error 'check_worktree requires CONFIG [MANAGED_PATHS...]'; return 1; }
  local -n __rp_cw_cfg="$1"
  local __rp_cw_name="$1"
  shift
  local -a __rp_cw_args=(--manifest "${__rp_cw_cfg[manifest]-}" --target "${__rp_cw_cfg[target]-}")
  if [[ -n "${__rp_cw_cfg[repository]:-}" ]]; then __rp_cw_args+=(--repository "${__rp_cw_cfg[repository]}"); fi
  _rubble_publish_api "$__rp_cw_name" check-worktree "${__rp_cw_args[@]}" -- "$@"
}

rubble_publish_check_identity() {
  [[ $# -eq 1 ]] || { _rubble_publish_error 'check_identity requires CONFIG'; return 1; }
  local -n __rp_ci_cfg="$1"
  local -a __rp_ci_args=(--manifest "${__rp_ci_cfg[manifest]-}" --target "${__rp_ci_cfg[target]-}")
  if [[ -n "${__rp_ci_cfg[repository]:-}" ]]; then __rp_ci_args+=(--repository "${__rp_ci_cfg[repository]}"); fi
  _rubble_publish_api "$1" check-identity "${__rp_ci_args[@]}"
}

rubble_publish_prepare() {
  [[ $# -ge 4 ]] || { _rubble_publish_error 'prepare requires CONFIG RESOURCES PATH_OUTPUT BRANCH [MANAGED_PATHS...]'; return 1; }
  local -n __rp_prep_cfg="$1" __rp_prep_res="$2" __rp_prep_paths="$3"
  local __rp_prep_name="$1" __rp_prep_branch="$4"
  shift 4
  local -a __rp_prep_args=()
  _rubble_publish_policy_args "$__rp_prep_name" 1 __rp_prep_args
  __rp_prep_args+=(--branch "$__rp_prep_branch")
  local __rp_tmp_dir
  case "${OSTYPE:-}" in
    msys*|cygwin*|win32*) __rp_tmp_dir="${TEMP:-${TMP:-${TMPDIR:-/tmp}}}" ;;
    *) __rp_tmp_dir="${TMPDIR:-/tmp}" ;;
  esac
  while [[ "${#__rp_tmp_dir}" -gt 1 && ( "$__rp_tmp_dir" == */ || "$__rp_tmp_dir" == *\\ ) ]]; do
    __rp_tmp_dir="${__rp_tmp_dir%?}"
  done
  if [[ "${__rp_prep_cfg[local_files]:-false}" == true ]]; then
    if [[ -z "${__rp_prep_res[state_file]:-}" ]]; then
      __rp_prep_res[state_file]="$(mktemp "${__rp_tmp_dir}/rubble-publish-state-XXXXXX")" || return $?
    fi
    __rp_prep_args+=(--state-file "${__rp_prep_res[state_file]}")
  fi
  local __rp_paths_file
  __rp_paths_file="$(mktemp "${__rp_tmp_dir}/rubble-publish-paths-XXXXXX")" || return $?
  __rp_prep_args+=(--paths-file "$__rp_paths_file")
  local __rp_rc=0
  _rubble_publish_api "$__rp_prep_name" prepare "${__rp_prep_args[@]}" -- "$@" || __rp_rc=$?
  if [[ "$__rp_rc" -ne 0 ]]; then
    rm -f -- "$__rp_paths_file" 2>/dev/null || true
    return "$__rp_rc"
  fi
  __rp_prep_paths=()
  if [[ -s "$__rp_paths_file" ]]; then
    mapfile -t __rp_prep_paths <"$__rp_paths_file"
  fi
  rm -f -- "$__rp_paths_file" 2>/dev/null || true
}

rubble_publish_trigger() {
  [[ $# -eq 5 ]] || { _rubble_publish_error 'trigger requires CONFIG RESOURCES RUN_OUTPUT BRANCH COMMIT'; return 1; }
  local -n __rp_trig_out="$3"
  local -a __rp_trig_args=()
  _rubble_publish_policy_args "$1" 1 __rp_trig_args
  __rp_trig_args+=(--branch "$4" --commit "$5")
  local __rp_out
  __rp_out="$(_rubble_publish_api "$1" trigger "${__rp_trig_args[@]}")" || return $?
  __rp_trig_out="$__rp_out"
}

rubble_publish_find_run() {
  [[ $# -eq 4 ]] || { _rubble_publish_error 'find_run requires CONFIG BRANCH COMMIT RUN_HINT'; return 1; }
  local -a __rp_find_args=()
  _rubble_publish_policy_args "$1" 1 __rp_find_args
  __rp_find_args+=(--branch "$2" --commit "$3" --run-hint "$4")
  _rubble_publish_api "$1" find-run "${__rp_find_args[@]}"
}

rubble_publish_wait() {
  [[ $# -eq 2 && -n "$2" ]] || { _rubble_publish_error 'wait requires CONFIG RUN_URL'; return 1; }
  local -a __rp_wait_args=()
  _rubble_publish_policy_args "$1" 1 __rp_wait_args
  __rp_wait_args+=(--run-url "$2")
  _rubble_publish_api "$1" wait "${__rp_wait_args[@]}"
}

# Clean owned resources first; always attempt the explicitly supplied next command.
rubble_publish_cleanup() {
  [[ $# -ge 4 && "$4" == -- ]] || { _rubble_publish_error 'cleanup requires STATUS CONFIG RESOURCES -- [COMMAND ARGS...]'; return 1; }
  local __rp_status="$1" __rp_cfg_name="$2" __rp_cleanup_status=0 __rp_followup_status=0
  local -n __rp_clean_res="$3"
  shift 4
  if [[ -n "${__rp_clean_res[state_file]:-}" ]]; then
    local -a __rp_clean_args=()
    _rubble_publish_policy_args "$__rp_cfg_name" 0 __rp_clean_args
    __rp_clean_args+=(--state-file "${__rp_clean_res[state_file]}")
    _rubble_publish_api "$__rp_cfg_name" cleanup "${__rp_clean_args[@]}" || __rp_cleanup_status=$?
    if [[ "$__rp_cleanup_status" -eq 0 ]]; then
      unset '__rp_clean_res[state_file]'
    fi
  fi
  if [[ $# -gt 0 ]]; then
    "$@" || __rp_followup_status=$?
    if [[ "$__rp_followup_status" -ne 0 ]]; then
      _rubble_publish_log "ERROR: cleanup follow-up command failed (exit $__rp_followup_status)"
    fi
  fi
  if [[ "$__rp_status" -ne 0 ]]; then return "$__rp_status"; fi
  if [[ "$__rp_cleanup_status" -ne 0 ]]; then return "$__rp_cleanup_status"; fi
  return "$__rp_followup_status"
}

_rubble_publish_initialize() {
  [[ $# -eq 4 && -n "$1" && -n "$2" ]] || {
    _rubble_publish_error 'source the publication library with RUNTIME TARGET CONFIG_FILE CREDENTIALS_FILE'
    return 1
  }
  local __rp_dir __rp_manifest __rp_env
  __rp_dir="$(builtin cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && builtin pwd)" || return $?
  __rp_manifest="$__rp_dir/"'publish-manifest.json'
  __rp_env="$(
    export RUBBLE_EXECUTABLE="$1"
    if [[ -n "$3" ]]; then export RUBBLE_CONFIG="$3"; else unset RUBBLE_CONFIG; fi
    if [[ -n "$4" ]]; then export RUBBLE_CREDENTIALS="$4"; else unset RUBBLE_CREDENTIALS; fi
    unset RUBBLE_PUBLISH_CONFIG_JENKINS_URL
    unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR GIT_PREFIX GIT_IMPLICIT_WORK_TREE GIT_OBJECT_DIRECTORY GIT_ALTERNATE_OBJECT_DIRECTORIES GIT_SHALLOW_FILE GIT_GRAFT_FILE GIT_NAMESPACE
    "$1" -q api publish init-env \
      --manifest "$__rp_manifest" \
      --target "$2" \
      --rubble "$1" \
      --config-path "$3" \
      --credentials-path "$4"
  )" || return $?
  eval "$__rp_env"
}
_rubble_publish_initialize "$@"