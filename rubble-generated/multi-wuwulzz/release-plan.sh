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

  'store/76/la/brk-76lao3bnpein6f4ggp4dwci7cdyywjnb5i7by4forhkbzf6lju6a-wasm-pack-0.15.0.brick'

  'store/jo/mf/brk-jomf52m6ijsokfau3fyyvgd7elhgiiavaic5tzdw6lhugeziyhna-wasm-pack-0.15.0.brick'

  'store/xk/pw/brk-xkpwht5j77al73t57tas35u6xacltjd3sdjh6edfidlq5jbuz4ga-wasm-bindgen-cli-0.2.130.brick'

  'store/tl/62/brk-tl62xl2nvhg5gvv673ub5jufiio7lgbu6zpmldsomyusnox2htta-rubble-src-checkout.brick'

  'store/od/qb/brk-odqbahexzejvph4rmduwzcwwacchcx6bzzqpejkb5lhhde5bkkua-rubble-canonical-script.brick'

  'store/ac/zi/brk-acziqgd67gkdt6k5utdbm2zpowmewxtrn6sdcs56y77qjfuczhza-patchelf.brick'

  'store/xf/wl/brk-xfwlu7rgoi5vymwakweginyj6fvqgqj3rncpc57cshwb5x7oj3xa-patchelf.brick'

  'store/wk/mp/brk-wkmpl2hwgob7qvcfpgzvx56hogur3qhmor7od77tv6hr4gd7eurq-ld-musl.so.brick'

  'store/x6/m3/brk-x6m3rqymxcy5i664gnpmwk7ucihlqh6ycfty4kbsjtg7mmfvb6eq-ld-musl.so.brick'

  'store/pu/to/brk-putonex57eait3pvkywb2w6pjyxrnaoo7ys57ezmjk6h6p5zc37q-git-lfs-3.8.1.brick'

  'store/ew/ox/brk-ewoxkzq2i2dcmgcupsgtdtk7avfsgclq5fpm2p25kuipndmmv3da-git-lfs-3.8.1.brick'

  'store/54/2g/brk-542g5er5gfmwlas6lbmnq4oretozbnpbj7j4z6pv33y3q7whji3q-ca-certificates.pem.brick'

  'store/2b/di/brk-2bdie3svbsirqufaatdxlufartcyeh4abshdtks6ad6d5piy27la-ca-certificates.pem.brick'

  'store/ta/cn/brk-tacnuufbmsgvjjdv35jnlei72ofv46gglzsjzt76wnp6nf7qphdq-binaryen-117.brick'

  'store/ja/26/brk-ja26s6rmlm22mwviv4hkae3mfkzkcq4tumc55qstm3p444zqmfzq-binaryen-117.brick'

  'store/t2/mw/brk-t2mw5cfzsktfcv7gje44e4diom4fouzjgzmv6ezzrsxarx4iibra-bash.brick'

  'store/3w/wt/brk-3wwtx5ixdnmczqwlkgbexseadypsbpii62qqhxzwqnl3ldgitcrq-zstd.brick'

  'store/gf/k6/brk-gfk6b4t2ictu5ro45elzhh63qcbjou4lb77cgyztakiundyxugna-xz.brick'

  'store/gc/iq/brk-gciqrtwdzrpzjw7n7mdzs4sbxq27dulxkvmq47me56ixsnwp2xla-unzip.brick'

  'store/ve/tb/brk-vetbflwsfh5beeohyuqjy3lvbv5eydxrlsngocrgc24bnargexla-gzip.brick'

  'store/tm/6c/brk-tm6cslkjarmip2xnepesrvpjvbnamlpwqgg72ii3mt3ssulggtzq-gpatch.brick'

  'store/hc/2q/brk-hc2quun2njl5gnixxxoyv5aeo3f6bn3jbpu3lm6torgbz5kqtawq-gnu-sed.brick'

  'store/gt/2q/brk-gt2qmyvly6lcwvui6rbhl2xyfe4exupn2cjuzufw2w5cxpvfipiq-gnu-make.brick'

  'store/lv/l3/brk-lvl3nn7fztrnxnpilsafcxddh2xuju3726dpsmtedu5a4tiul4eq-gawk.brick'

  'store/fl/hv/brk-flhvzthcjxmlee462kxxkb26vswbt3dxokomclkyndvzwrsmp2tq-findutils.brick'

  'store/fq/nx/brk-fqnx3mgrwt44ruhksf6gg6ads5sdxrunvht5pdy5pzm7zxnawoma-curl.brick'

  'store/v7/xm/brk-v7xmgau7efinec2g27hla24juh24guifoirlq5cixpescszhnfca-perl.brick'

  'store/5a/qz/brk-5aqzr5pukbupaigpcwa5yquqaq2utht5e2tbj3cjwse6udcdceuq-grep.brick'

  'store/3y/4a/brk-3y4a5k6gut6khh7effid4fnsoa56lkzzeunw4ee46rsfz6gfbxrq-binutils.brick'

  'store/f5/na/brk-f5nai5ylzw7tmy3ssx3awpnz5hhzuuksulfofdgwgav3frypbpea-bash.brick'

  'store/3l/25/brk-3l25kr6t3knqyp5bzisxkzfa4whmguvrimgrilr7sjybt4vy6deq-zstd.brick'

  'store/fd/fm/brk-fdfmhtyr73ijlfpulvv43yztvkq7amophxavdxmmctny56zxpwxq-xz.brick'

  'store/oy/ie/brk-oyien4rcijgiojjqscdktp6lvaidb5i7s53krl7dbpsvn7lpsmlq-unzip.brick'

  'store/i4/ce/brk-i4ce2yfsfbdvjsuulcs4q436m74juyoupiatcajwxhnomgov6x4a-gzip.brick'

  'store/6f/yt/brk-6fytfd3cr7bj32doz4drtzrcjyoud3cfprkqeqmwr6jmzqcu72wq-gpatch.brick'

  'store/nc/52/brk-nc524l4omesclvzi2qgqepfcx5egmhzzqmd7voxabojmwur2x2kq-gnu-sed.brick'

  'store/xn/ei/brk-xnei5lkoec74s6irpultomab5c7bep63wahuhjpgetnd5fzzlwdq-gnu-make.brick'

  'store/ot/jr/brk-otjrznjkbe25casyfp4qmylmfjbgdmj6kbqx6y4rzvjetydcysaq-gawk.brick'

  'store/lr/s6/brk-lrs6kkmpkg3r4k3q2a2nqadc7g3pzdldfufejbdfl2lx3sxjr54q-findutils.brick'

  'store/st/st/brk-ststutvas3izfkatpon273umubpebbuiwe52kl4iy6p554l65lha-curl.brick'

  'store/5d/r6/brk-5dr6fgfty3pyi3tad3tsv3sbn2icaih55vo3vvct4ebdf57jy7fa-perl.brick'

  'store/nw/7c/brk-nw7cnwrfrdoxbhraauuusxdupwrvlspj3wmb4qzys7oogydfi3wq-grep.brick'

  'store/we/kj/brk-wekjw6joh2vyzilxpjq7nlsjcwtd73wt57irawpafnuvmy4jooaq-binutils.brick'

  'store/lu/2m/brk-lu2mnz4lu76ft57c7rfrogjuwqz5cimdbxyjh6t55fs4uafswtza-gnu-tar.brick'

  'store/7e/ur/brk-7eur3qzwergd63j3oqwjgqx227qh7s2nxvg3vynqulpeejh4mpfq-coreutils.brick'

  'store/fu/a5/brk-fua56ufq3q7hdba3wnlbb4qnn7gbtvnzxnklsgfdtjsi43g5j47q-stdenv.brick'

  'store/z6/he/brk-z6hehotnzookswinzim3w725gpmpl6hu5yslrimw7q4e6bvpqkta-python3.brick'

  'store/if/le/brk-ifletziumawfpsguduvrbjzf2fezpco6qipylryvudyima3d4stq-glibc-runtime-audit.brick'

  'store/ji/3i/brk-ji3ibet3olcz34rhvo2754kyty76pah3c4taxup7bhqag6oujxgq-git.brick'

  'store/n3/u4/brk-n3u4tioz37ephq2uc3qyi5gesteeub25acxvfup2vuzu5o5uatwq-rubble-runtime-env.brick'

  'store/un/rk/brk-unrk7jxqalodiwptrk2fyk6woqo5ryoazogarjdfsdgj7h2s7qlq-gcc-glibc.brick'

  'store/6o/ba/brk-6obaeh7fnmsnmujpmrwmh2hleuuctjzknq6tek4ycrkx4gfgozga-rustc-1.99.1.brick'

  'store/i4/wp/brk-i4wpuodlxivtjs5t3ewsyvasjtklgscpc6bctsdqfosuw7v75x4a-rubble-elf-runtime.brick'

  'store/gw/sl/brk-gwsletnyrgrrfh6dxvlejqhioyl37vdwb2w3hexndf3ti6arwjta-nodejs-runtime.brick'

  'store/cl/jj/brk-cljjxfsmmljcf7pcvz4p2zmv2eg32xu34gpbaq5kmhipprijkcwa-nodejs.brick'

  'store/7t/4f/brk-7t4f5lfjijdfnppqvzpkayc3cvrtykk7udgsavyhj7jw3dpqhxsa-llvm-tools-1.99.1.brick'

  'store/e2/ju/brk-e2jupouaq4gc3o5pfcgjxkwljkykgyf54cmt7s6igpnibettavfa-linux-native-toolchain.brick'

  'store/4x/zr/brk-4xzrh6aqbrbyvu7c24cnbuigeros6rq5f7owhnpzftakrqmn2slq-cargo-1.99.1.brick'

  'store/z7/sv/brk-z7svkczejqxjilfvaajpihvfeagle6oqgafdkfs64g2ggh7avrsa-rust-web-wasm-toolchain.brick'

  'store/yv/5d/brk-yv5d5hnafbudhfci3cmxckezjiezqh63wh35solrubbberks5rxq-rust-toolchain.brick'

  'store/oe/mw/brk-oemwaek3cigm52576kb4miozaoo3qr5g3rvungh7t4pewigm7hlq-bun-1.4.3.brick'

  'store/xg/s7/brk-xgs7y4vkf5h7kxxvoaauk5y6wxu2sqq2jads2dd2ywn5ea3r2gga-gnu-tar.brick'

  'store/cx/5x/brk-cx5xtretsfmabispnehsapnefcjoglsrp5n65dsetfqr6bqfz7ua-coreutils.brick'

  'store/zt/7f/brk-zt7f3pe7qllylmenhsmq3ba3u3gc7uabydmgzz75dgflytqhyv5a-stdenv.brick'

  'store/fe/ym/brk-feymlwnro23sjlcs37ekdgnde2koettcvpkbrhvyomyg5yw4gbla-python3.brick'

  'store/k4/oz/brk-k4ozpaknnhxuaupylyhx5fs7y3orb2js5yn2jpeuhh6qusg5aldq-glibc-runtime-audit.brick'

  'store/xo/3g/brk-xo3gbkjfsuc2lpadl5wqcg6tbsbtrpo5uaom5ncxwmvrckjkscza-git.brick'

  'store/j6/5l/brk-j65l3ekt4jbcilxomyhmfqcz4ve2y5huyigylo7dfjxujxo3tz5a-rubble-runtime-env.brick'

  'store/p7/ot/brk-p7otuw4epggsazgy5fdcpxd5l7dblbsl4dybknaufzjqrosnxvja-gcc-glibc.brick'

  'store/5r/q7/brk-5rq7vhcivn5xunoti2ejf57qavi2eqmcmfun7y2utyeh7gqqpgha-rustc-1.99.1.brick'

  'store/7b/wf/brk-7bwfyzmekurjfdsrrvfiwok7t7c6uuyjcxcojhq7aqyu4mqshifa-rubble-elf-runtime.brick'

  'store/73/fx/brk-73fxhnbh3cad2vxpeaymfzydwvvv77zo6jpgessg2kbkd4kjcgsa-wasm-bindgen-cli-0.2.130.brick'

  'store/wa/z7/brk-waz7uawwd4tdfgmxgipylgdhj5pck23i2mlo2xevjvxn7gs47cua-nodejs-runtime.brick'

  'store/fz/4m/brk-fz4mlhdy25woz37zl2tqrdzldmqqfzvbf5fgwiejr7ffb625jgeq-nodejs.brick'

  'store/g5/4w/brk-g54wphi64rp2qk7c57lgghpam7w6fvkksdcnweup5zo2zod4c34q-llvm-tools-1.99.1.brick'

  'store/vl/jj/brk-vljj3nlahbihuwx4yq7vyixpet7pjw6pk4jksb566z25z3dwzyjq-linux-native-toolchain.brick'

  'store/jw/2p/brk-jw2pmrfbscsz5cxc7tvx4oqjiz3olj4mcl77bqe7423m2uukgi7q-cargo-1.99.1.brick'

  'store/yu/oj/brk-yuojtx4ndua2nqhu7uxqriarwk5ndopfa7naaoxbaeg4jlvl3qka-rust-web-wasm-toolchain.brick'

  'store/fw/e6/brk-fwe6sq4gdz2wmfwcimosb5eouh7rh3fgsxwbg7qjp4p4hqyktk6q-rust-toolchain.brick'

  'store/li/5c/brk-li5cnihlfnmojobradseuio3gy56nlpvrhxlenx4ypplnqkbheoa-bun-1.4.3.brick'

  'store/qt/dw/brk-qtdw4yvfhite4sjlwlpwjzqhw3j4huv5h2y6kpzmnflk56bidzna-rubble-deps-cache.brick'

  'store/7k/4t/brk-7k4t7twepm7j2qrl7tgmlup2qtudiur4yotzzspootlor6sa7hua-rubble-deps-cache.brick'

  'store/ma/ej/brk-maeji6jyyqpkxsmz542ckharu6thek5wvlu7fcqraglzccltbgjq-rubble-web-node-modules.brick'

  'store/7s/hz/brk-7shzcrqsgvknzfpgrgx25w5gr26ongrsjaekfbktprxrsw5rji6a-rubble-web-node-modules.brick'

  'store/m3/dm/brk-m3dmhxkxbxxfo4sf36lcf5laz347id2e36zgkvaet46qr2geayqa-RubbleR.git.partial.brick'

  'store/gn/5t/brk-gn5twuovgnt24nx6ewe6jxsd43nngdg24ppwqjq3pyna2oda545a-rubble-web-assets.brick'

  'store/pu/mw/brk-pumw4bsms33xt6qd7zrbaaqgnx4ngfwfb4ghyavzxnfyhf7r4asa-rubble-web-assets.brick'

  'store/6k/7k/brk-6k7kkjy6hyy4y3wzi2ykqxon6xiqlpysqklfg2ri37bnzdb2uwsq-RubbleR.git.brick'

  'store/rd/5p/brk-rd5pmvkmubrrpnpqpgaxnjlf6bwguvholoru255tbtifz63iikhq-rubble.brick'

  'store/pk/7b/brk-pk7bpzoleyhwo62lchkpy24d3nc55tbzpjttsc3a34xba4gdcoua-rubble.brick'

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