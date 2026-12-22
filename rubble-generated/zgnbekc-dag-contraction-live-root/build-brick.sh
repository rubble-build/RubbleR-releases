#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

__rubble_remote_failed=0

log() {
  printf '[remote-build] %s\n' "$1" >&2
}

fail() {
  __rubble_remote_failed=1
  if builtin declare -F __rubble_fold_close >/dev/null 2>&1; then
    __rubble_fold_close
  fi
  log "ERROR: $1"
  exit 1
}

required_env() {
  local __rubble_target="$1"
  local __rubble_name="$2"
  local __rubble_value="${!__rubble_name:-}"
  [[ -n "${__rubble_value}" ]] || fail "${__rubble_name} is required"
  printf -v "${__rubble_target}" '%s' "${__rubble_value}"
}

absolute_payload() {
  local __rubble_target="$1"
  local __rubble_payload="$2"
  [[ -f "${__rubble_payload}" ]] || fail "Brick file not found: ${__rubble_payload}"
  local __rubble_dir __rubble_base
  __rubble_dir="$(builtin cd -- "$(dirname -- "${__rubble_payload}")" && builtin pwd)"
  __rubble_base="$(basename -- "${__rubble_payload}")"
  printf -v "${__rubble_target}" '%s/%s' "${__rubble_dir}" "${__rubble_base}"
}

download_file() {
  local description="$1"
  local source_url="$2"
  local destination="$3"
  local partial="${destination}.part"
  local attempt=1
  local max_attempts=6
  local retry_delay=1

  rm -f -- "${destination}" "${partial}"
  while ((attempt <= max_attempts)); do
    log "downloading ${description} (attempt ${attempt}/${max_attempts})"
    if curl --fail --location --output "${partial}" "${source_url}"; then
      mv -- "${partial}" "${destination}"
      log "downloaded ${description}"
      return 0
    fi

    rm -f -- "${partial}"
    if ((attempt >= max_attempts)); then
      fail "failed to download ${description} after ${max_attempts} attempts"
    fi
    log "download of ${description} failed on attempt ${attempt}; retrying in ${retry_delay}s"
    sleep "${retry_delay}"
    attempt=$((attempt + 1))
    retry_delay=$((retry_delay * 2))
  done
}

script_dir="$(builtin cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && builtin pwd)"
required_env job_temp RUBBLE_JOB_TEMP
context_file="${job_temp}/context.sh"

save_context() {
  mkdir -p -- "${job_temp}"
  local name
  for name in RUBBLE_EXECUTABLE RUBBLE_HOME RUBBLE_JOB_BUILD_DIR RUBBLE_CONFIG RUBBLE_CREDENTIALS RUBBLE_CI_RUNTIME RUBBLE_AUTH_OWNED_DIR; do
    if [[ "${!name+x}" == x ]]; then
      printf 'export %s=%q\n' "${name}" "${!name}"
    else
      printf 'unset %s\n' "${name}"
    fi
  done > "${context_file}"
}

case "${1:-}" in
  cleanup)
    [[ -f "${context_file}" ]] || exit 0
    source "${context_file}"
    if [[ -n "${RUBBLE_AUTH_OWNED_DIR:-}" && -d "${RUBBLE_AUTH_OWNED_DIR}" ]]; then
      cleanup_relative='cleanup-auth.sh'
      (unset RUBBLE_CONFIG RUBBLE_CREDENTIALS
       "${RUBBLE_EXECUTABLE}" script --inherit-env --language bash "${script_dir}/${cleanup_relative}" "${RUBBLE_AUTH_OWNED_DIR}")
    fi
    rm -f -- "${context_file}"
    exit 0
    ;;
  --run-job)
    shift
    job_kind="$1"
    shift
    run_phase=job
    ;;
  build|release)
    job_kind="$1"
    shift
    run_phase=bootstrap
    ;;
  *)
    job_kind=build
    run_phase=bootstrap
    ;;
esac

# Phase 1 (bootstrap) runs on the host shell (Bash 3.2+) before Rubble's managed
# runtime is available. CI log folding requires the managed Bash 4.3+ runtime
# and is initialized only after re-exec into Phase 2 (--run-job).
if [[ "${run_phase}" == bootstrap ]]; then
if [[ "${job_kind}" == build ]]; then
  case "${RUBBLE_CI_LOG_FOLDING:-}" in
    ''|gitlab|github) ;;
    *)
      printf '[remote-build] ERROR: invalid RUBBLE_CI_LOG_FOLDING=%q; expected gitlab or github\n' "${RUBBLE_CI_LOG_FOLDING}" >&2
      exit 2
      ;;
  esac
fi
payloads=()
if [[ "${job_kind}" == build ]]; then
  [[ "$#" -ge 1 ]] || fail "build requires a Brick file"
  if [[ "$1" == "--targets" ]]; then
    payloads+=("--targets")
    shift
    section="targets"
    seen_target=0
    seen_prerequisites=0
    seen_prefetch=0
    for payload in "$@"; do
      case "${payload}" in
        --targets)
          fail "duplicate --targets option"
          ;;
        --prerequisites)
          [[ "${seen_prerequisites}" -eq 0 ]] || fail "duplicate --prerequisites option"
          seen_prerequisites=1
          section="prerequisites"
          payloads+=("--prerequisites")
          ;;
        --prefetch)
          [[ "${seen_prefetch}" -eq 0 ]] || fail "duplicate --prefetch option"
          seen_prefetch=1
          section="prefetch"
          payloads+=("--prefetch")
          ;;
        *)
          absolute_payload resolved_payload "${payload}"
          payloads+=("${resolved_payload}")
          if [[ "${section}" == targets ]]; then
            seen_target=1
          fi
          ;;
      esac
    done
    [[ "${seen_target}" -eq 1 ]] || fail "build --targets requires at least one Brick file"
  else
    for payload in "$@"; do
      absolute_payload resolved_payload "${payload}"
      payloads+=("${resolved_payload}")
    done
  fi
fi

required_env runner_os RUBBLE_RUNNER_OS
required_env runner_arch RUBBLE_RUNNER_ARCH
case "${runner_os}" in Linux) os=linux ;; Darwin|macOS) os=macos ;; Windows|MINGW*|MSYS*) os=windows ;; *) fail "unknown runner OS: ${runner_os}" ;; esac
case "${runner_arch}" in x86_64|X64|AMD64) arch=x86_64 ;; aarch64|arm64|ARM64) arch=aarch64 ;; *) fail "unknown runner architecture: ${runner_arch}" ;; esac
[[ "${arch}-${os}" == "${RUBBLE_BUILD_PLATFORM:?}" ]] || fail "runner platform mismatch: expected ${RUBBLE_BUILD_PLATFORM}, got ${arch}-${os}"
log "runner capability verified: os=${runner_os} arch=${runner_arch}"
# Platform bootstrapping is separate from the neutral job lifecycle. Linux is the first implementation.
[[ "${os}" == linux ]] || fail "bundle bootstrap for ${RUBBLE_BUILD_PLATFORM} is not implemented yet"
required_env rubble_bundle_url RUBBLE_BUNDLE_URL
runner_temp="${job_temp}"

bootstrap_dir="${runner_temp}/rubble-bootstrap"
bootstrap_home="${runner_temp}/rubble-bootstrap-home"
rubble_home="${runner_temp}/home"
build_dir="${runner_temp}/build"
auth_dir="${runner_temp}/authentication"
importer="${bootstrap_dir}/rubble-inventory-bundle-import"
bundle="${bootstrap_dir}/rubble.tar"
mkdir -p "${bootstrap_dir}"

# Both VM and container jobs use the same trusted PATH lookup.
rubble=''
expected_runtime_id="${RUBBLE_EXPECTED_RUNTIME_ID:-}"
if [[ -n "${expected_runtime_id}" ]] && candidate="$(command -v rubble)"; then
  candidate="$(readlink -f -- "${candidate}")"
  candidate_name="${candidate##*/}"
  candidate_id="${candidate_name#out-}"
  candidate_short="${candidate_id:0:7}-${candidate_id#*-}"
  if [[ "${candidate_id}" == "${expected_runtime_id}" || "${candidate_short}" == "${expected_runtime_id}" ]]; then
    rubble="${candidate}"
    log "reusing PATH Rubble ${candidate_id}"
  fi
fi

if [[ -z "${rubble}" ]]; then
download_file "Rubble bundle" "${rubble_bundle_url}" "${bundle}"
[[ -s "${bundle}" ]] || fail "downloaded Rubble bundle is empty"

manifest="$(tar -xOf "${bundle}" manifest.rbm)"
root_short="$(awk -F '\t' '$1 == "root" { print $2; exit }' <<<"${manifest}")"
root_full="$(awk -F '\t' -v root="${root_short}" '$1 == "brick" && $3 == root { print $4; exit }' <<<"${manifest}")"
[[ -n "${root_short}" && -n "${root_full}" ]] || fail "Rubble bundle manifest has no resolvable root"
root_hash="${root_full%%-*}"
[[ "${#root_hash}" -eq 52 ]] || fail "Rubble bundle root has an invalid hash: ${root_full}"
rubble="/var/lib/rubble/store/${root_hash:0:2}/${root_hash:2:2}/out-${root_full}"

# Different runtime bundles can contain the same artifacts, so coordinate on the
# shared store. The descriptor lock is released on exit, including failed imports.
command -v flock >/dev/null 2>&1 || fail "Linux bootstrap requires util-linux flock"
mkdir -p /var/lib/rubble/store
{
flock --exclusive --timeout 300 9 || fail "could not acquire the shared bootstrap lock within 300 seconds"
if [[ -x "${rubble}" ]]; then
  log "reusing installed Rubble ${root_full}"
else
  required_env importer_url RUBBLE_IMPORTER_URL
  log "Rubble ${root_full} is not installed"
  download_file "Rubble importer" "${importer_url}" "${importer}"
  [[ -s "${importer}" ]] || fail "downloaded importer is empty"
  log "importing Rubble bundle root ${root_short}"
  RUBBLE_HOME="${bootstrap_home}" \
  RUBBLE_INVENTORY_BUNDLE_USE_ORIGINAL=1 \
    /bin/sh "${importer}" import "${bundle}"
fi
[[ -x "${rubble}" ]] || fail "imported Rubble executable not found: ${rubble}"
} 9>/var/lib/rubble/store/.rubble-bootstrap.lock

fi

export RUBBLE_EXECUTABLE="${rubble}"
export RUBBLE_HOME="${rubble_home}"
export RUBBLE_JOB_BUILD_DIR="${build_dir}"
exec "${rubble}" script --inherit-env --language bash "${BASH_SOURCE[0]}" \
  --run-job "${job_kind}" ${payloads[@]+"${payloads[@]}"}
fi

if [[ "${job_kind}" == build ]]; then
  __rubble_step_fold_mode="${RUBBLE_CI_LOG_FOLDING:-}"
else
  __rubble_step_fold_mode=''
fi
unset RUBBLE_CI_LOG_FOLDING
__rubble_step_fold_prefix=rubble_remote_job
# Flat collapsible CI log section helpers (GitLab CI & GitHub Actions).
# Requires Bash 4.3+ (Rubble managed runtime). Callers set
# __rubble_step_fold_mode and __rubble_step_fold_prefix before including.
# Precondition: callers pass static/validated ASCII slugs ([a-z0-9_]+) and
# single-line ASCII titles without control characters.
# Never nests sections: opening a new section closes any active section first.
# Known trade-offs:
# - Marker emission uses a small subshell with `trap '' PIPE` so broken pipes
#   never trip `set -e` or alter the caller's PIPE trap.
# - `__rubble_step_fold_fd` duplicates stdout and is inherited by build commands
#   (Bash `exec {fd}>` has no FD_CLOEXEC); build actions should not leave
#   detached background daemons holding inherited descriptors.
# - `__rubble_fold_open` assumes prior non-folded output ended with a newline to
#   avoid inserting blank lines before every fold header.
__rubble_step_fold_active_id=''
__rubble_step_fold_active_title=''
__rubble_step_fold_ts=''
__rubble_step_fold_seq=0
__rubble_step_fold_fd=1

case "${__rubble_step_fold_mode:-}" in
  '') ;;
  gitlab|github)
    # Merge stderr into stdout at entry so fold markers, diagnostics, and
    # failure summaries stay strictly ordered on one stream.
    exec 2>&1
    if ! exec {__rubble_step_fold_fd}>&1; then
      __rubble_step_fold_fd=1
    fi
    ;;
  *)
    builtin printf '[ERROR] invalid RUBBLE_CI_LOG_FOLDING=%q; expected gitlab or github\n' "${__rubble_step_fold_mode}" >&2
    builtin exit 2
    ;;
esac

__rubble_fold_close() {
  { builtin local _xtrace=''; case "$-" in *x*) _xtrace=1; builtin set +x ;; esac; } 2>/dev/null 8>/dev/null
  if [[ -n "${__rubble_step_fold_mode}" && -n "${__rubble_step_fold_active_id}" ]]; then
    builtin local _id="${__rubble_step_fold_active_id}"
    __rubble_step_fold_active_id=''
    __rubble_step_fold_active_title=''
    if [[ "${__rubble_step_fold_mode}" == gitlab ]]; then
      builtin printf -v __rubble_step_fold_ts '%(%s)T' -1
    fi
    (
      builtin trap '' PIPE
      case "${__rubble_step_fold_mode}" in
        gitlab)
          builtin printf '\n\033[0Ksection_end:%s:%s\r\033[0K\n' "${__rubble_step_fold_ts}" "${_id}" >&"${__rubble_step_fold_fd}"
          ;;
        github)
          builtin printf '\n::endgroup::\n' >&"${__rubble_step_fold_fd}"
          ;;
      esac
    ) 2>/dev/null || builtin true
  fi
  { [[ -z "${_xtrace}" ]] || builtin set -x; } 2>/dev/null 8>/dev/null
}

__rubble_fold_open() {
  { builtin local _xtrace=''; case "$-" in *x*) _xtrace=1; builtin set +x ;; esac; } 2>/dev/null 8>/dev/null
  if [[ -n "${__rubble_step_fold_mode}" ]]; then
    __rubble_fold_close
    __rubble_step_fold_seq=$((__rubble_step_fold_seq + 1))
    __rubble_step_fold_active_id="${__rubble_step_fold_prefix:-rubble}_${__rubble_step_fold_seq}_$1"
    __rubble_step_fold_active_title="$2"
    if [[ "${__rubble_step_fold_mode}" == gitlab ]]; then
      builtin printf -v __rubble_step_fold_ts '%(%s)T' -1
    fi
    (
      builtin trap '' PIPE
      case "${__rubble_step_fold_mode}" in
        gitlab)
          builtin printf '\033[0Ksection_start:%s:%s[collapsed=true]\r\033[0K%s\n' \
            "${__rubble_step_fold_ts}" "${__rubble_step_fold_active_id}" "${__rubble_step_fold_active_title}" >&"${__rubble_step_fold_fd}"
          ;;
        github)
          builtin printf '::group::%s\n' "${__rubble_step_fold_active_title}" >&"${__rubble_step_fold_fd}"
          ;;
      esac
    ) 2>/dev/null || builtin true
  fi
  { [[ -z "${_xtrace}" ]] || builtin set -x; } 2>/dev/null 8>/dev/null
}

__rubble_fold_release_fd() {
  { builtin local _xtrace=''; case "$-" in *x*) _xtrace=1; builtin set +x ;; esac; } 2>/dev/null 8>/dev/null
  if [[ "${__rubble_step_fold_fd:-1}" != 1 ]]; then
    exec {__rubble_step_fold_fd}>&- || builtin true
    __rubble_step_fold_fd=1
  fi
  { [[ -z "${_xtrace}" ]] || builtin set -x; } 2>/dev/null 8>/dev/null
}

__rubble_remote_on_exit() {
  local _status="$1"
  local _phase="${__rubble_step_fold_active_title:-}"
  __rubble_fold_close
  __rubble_fold_release_fd
  if [[ -n "${__rubble_step_fold_mode}" && "${_status}" -ne 0 && "${__rubble_remote_failed}" -eq 0 ]]; then
    if [[ -n "${_phase}" ]]; then
      log "ERROR: ${_phase} failed with exit code ${_status}"
    else
      log "ERROR: remote ${job_kind} failed with exit code ${_status}"
    fi
  fi
}
trap '__rubble_remote_on_exit "$?"' EXIT

target_brick_files=()
prerequisite_brick_files=()
prefetch_brick_files=()
if [[ "${job_kind}" == build ]]; then
  if [[ "${1:-}" == "--targets" ]]; then
    shift
    section="targets"
    seen_prerequisites=0
    seen_prefetch=0
    for payload in "$@"; do
      case "${payload}" in
        --targets)
          fail "duplicate --targets option"
          ;;
        --prerequisites)
          [[ "${seen_prerequisites}" -eq 0 ]] || fail "duplicate --prerequisites option"
          seen_prerequisites=1
          section="prerequisites"
          ;;
        --prefetch)
          [[ "${seen_prefetch}" -eq 0 ]] || fail "duplicate --prefetch option"
          seen_prefetch=1
          section="prefetch"
          ;;
        *)
          case "${section}" in
            targets) target_brick_files+=("${payload}") ;;
            prerequisites) prerequisite_brick_files+=("${payload}") ;;
            prefetch) prefetch_brick_files+=("${payload}") ;;
          esac
          ;;
      esac
    done
    [[ "${#target_brick_files[@]}" -ge 1 ]] || fail "build --targets requires at least one Brick file"
  else
    target_brick_files=("${1:?Brick file is required}")
    shift
    prerequisite_brick_files=("$@")
  fi
  brick_file="${target_brick_files[${#target_brick_files[@]}-1]}"
  export RUBBLE_BRICK_FILE="${brick_file}"
else
  unset RUBBLE_BRICK_FILE RUBBLE_BRICK_ID RUBBLE_JOB_BUILD_ALLOWED
fi
export RUBBLE_CI_JOB_KIND="${job_kind}"
__rubble_fold_open auth "Authenticate & prepare job context"
lifecycle_relative='lifecycle.sh'
source "${script_dir}/${lifecycle_relative}"
runner_temp="${job_temp}"
required_env rubble_home RUBBLE_HOME
required_env build_dir RUBBLE_JOB_BUILD_DIR
auth_dir="${runner_temp}/authentication"
authentication_relative='authentication.sh'
source "${script_dir}/${authentication_relative}"
# Record the owned path before activation so orchestration cleanup also covers interruption.
export RUBBLE_AUTH_OWNED_DIR="${auth_dir}"
save_context
rubble_auth_activate "${rubble}" "${auth_dir}"
save_context
__rubble_fold_close

if [[ "${job_kind}" == release ]]; then
  trap - EXIT
  release_relative='release-plan.sh'
  exec "${rubble}" script --inherit-env --language bash "${script_dir}/${release_relative}"
fi

if rubble_hook_present pre-job; then
  __rubble_fold_open pre_job "Run pre-job hook"
  rubble_run_hook pre-job
  __rubble_fold_close
fi

__rubble_fold_open cache_check "Check remote cache"
if [[ "${#target_brick_files[@]}" -eq 1 ]]; then
  log "checking remote Brick outputs at depth 1"
else
  log "checking remote Brick outputs at depth 1 (${#target_brick_files[@]} targets)"
fi
all_targets_present=1
missing_target_brick_file=""
for target_brick_file in "${target_brick_files[@]}"; do
  if "${rubble}" --no-banner exists --fast --rubble-home "${rubble_home}" --depth 1 -r "${RUBBLE_REMOTE_STORE}" "${target_brick_file}"; then
    continue
  else
    exists_status=$?
    if [[ "${exists_status}" -ne 1 ]]; then
      __rubble_fold_close
      __rubble_remote_failed=1
      log "remote Brick output check failed with status ${exists_status}"
      exit "${exists_status}"
    fi
    all_targets_present=0
    missing_target_brick_file="${target_brick_file}"
    break
  fi
done
if [[ "${all_targets_present}" -eq 1 ]]; then
  log "Brick outputs are already present remotely; skipping pull, build and push"
  __rubble_fold_close
else
  __rubble_fold_close

  if [[ "${RUBBLE_JOB_BUILD_ALLOWED:-true}" != true ]]; then
    fail "required cached outputs are unavailable for preparation-only task ${missing_target_brick_file:-${brick_file}}; refresh the store and regenerate the plan"
  fi

  local_outputs_present_depth1() {
    local check_brick_file="$1"
    local inventory_file="${RUBBLE_JOB_TEMP:?}/local-inventory.sh"
    "${rubble}" --no-banner list --rubble-home "${rubble_home}" --depth 1 --format bash "${check_brick_file}" > "${inventory_file}" || return 2
    unset brick_inventory
    source "${inventory_file}" || return 2
    local found_status=0
    local inventory_key
    for inventory_key in "${!brick_inventory[@]}"; do
      if [[ "${inventory_key}" == *::status ]]; then
        found_status=1
        case "${brick_inventory[${inventory_key}]}" in
          present|present+packed) ;;
          *) return 1 ;;
        esac
      fi
    done
    [[ "${found_status}" -eq 1 ]] || return 2
    return 0
  }

  __rubble_fold_open pull "Pull prerequisites & cached outputs"
  for prerequisite_brick_file in ${prerequisite_brick_files[@]+"${prerequisite_brick_files[@]}"}; do
    log "pulling and unpacking prerequisite Brick outputs from remote store at depth 1: ${prerequisite_brick_file}"
    "${rubble}" --no-banner pull \
      --rubble-home "${rubble_home}" \
      --depth 1 \
      --unpack \
      -r "${RUBBLE_REMOTE_STORE}" \
      "${prerequisite_brick_file}"
    prereq_check_status=0
    local_outputs_present_depth1 "${prerequisite_brick_file}" || prereq_check_status=$?
    if [[ "${prereq_check_status}" -eq 1 ]]; then
      fail "required prerequisite outputs are unavailable: ${prerequisite_brick_file}; refusing to build excluded dependencies"
    elif [[ "${prereq_check_status}" -ne 0 ]]; then
      fail "failed to inspect local outputs for prerequisite ${prerequisite_brick_file} (status ${prereq_check_status})"
    fi
  done

  log "pulling and unpacking available Brick outputs from remote store at depth 1"
  for pull_brick_file in "${target_brick_files[@]}" ${prefetch_brick_files[@]+"${prefetch_brick_files[@]}"}; do
    "${rubble}" --no-banner pull --rubble-home "${rubble_home}" --depth 1 --unpack -r "${RUBBLE_REMOTE_STORE}" "${pull_brick_file}"
  done
  __rubble_fold_close

  if [[ "${#target_brick_files[@]}" -eq 1 ]]; then
    log "building missing outputs for ${brick_file} (builder=make, sandbox=soft)"
  else
    log "building missing outputs for ${#target_brick_files[@]} targets (primary: ${brick_file}; builder=make, sandbox=soft)"
  fi
  clean_args=()
  if [[ "${RUBBLE_CLEAN_ON_SUCCESS:-false}" == true ]]; then clean_args+=(--clean-on-success); fi
  run_make_build() {
    RUBBLE_BUILDER_MAKE_SANDBOX=soft \
    RUBBLE_INTERNAL_SKIP_BRICK_DETAILS_ID="${RUBBLE_BRICK_ID:-}" \
    RUBBLE_CI_LOG_FOLDING="${__rubble_step_fold_mode}" \
      "${rubble}" --no-banner build \
      --builder make \
      --rubble-home "${rubble_home}" \
      --build-dir "${build_dir}" \
      --build-scope missing \
      ${clean_args[@]+"${clean_args[@]}"} \
      "$@"
  }
  run_make_build "${target_brick_files[@]}"
  if [[ "${#target_brick_files[@]}" -gt 1 ]]; then
    for target_brick_file in "${target_brick_files[@]}"; do
      target_check_status=0
      local_outputs_present_depth1 "${target_brick_file}" || target_check_status=$?
      if [[ "${target_check_status}" -eq 1 ]]; then
        log "building shadowed target outputs for ${target_brick_file} (builder=make, sandbox=soft)"
        run_make_build "${target_brick_file}"
        target_recheck_status=0
        local_outputs_present_depth1 "${target_brick_file}" || target_recheck_status=$?
        if [[ "${target_recheck_status}" -eq 1 ]]; then
          fail "required target outputs are unavailable after build: ${target_brick_file}"
        elif [[ "${target_recheck_status}" -ne 0 ]]; then
          fail "failed to inspect local outputs for target ${target_brick_file} (status ${target_recheck_status})"
        fi
      elif [[ "${target_check_status}" -ne 0 ]]; then
        fail "failed to inspect local outputs for target ${target_brick_file} (status ${target_check_status})"
      fi
    done
  fi

  __rubble_fold_open push "Push outputs to remote store"
  log "pushing the complete Brick graph to remote store"
  "${rubble}" --no-banner push \
    --rubble-home "${rubble_home}" \
    --depth 0 \
    --expand-opaque \
    -r "${RUBBLE_REMOTE_STORE}" \
    "${target_brick_files[@]}"
  __rubble_fold_close
fi

if rubble_hook_present post-job; then
  __rubble_fold_open post_job "Run post-job hook"
  rubble_run_hook post-job
  __rubble_fold_close
fi

save_context