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

  'store/pb/gx/brk-pbgxtcqlonizzeuf2xcbpssx4uw7x4fa6vfgistsrqzbkipocn6a-zstd-libs-1.6.0-r1.apk.brick'

  'store/2p/a3/brk-2pa3cnesxykkdjhhjrfpigzsgv7pcvnedovsswp3ebwaxnofi7bq-zstd-1.6.0-r1.apk.brick'

  'store/dk/ct/brk-dkctajvl2il4pypc32olxna3wh7rq2dnch3in6y6qkziz74prrka-zlib1g_1.3.dfsg_really1.3.1-1_b1_arm64.deb.brick'

  'store/2g/mb/brk-2gmbwm7hmynv7bo7toieqvwfon7d47sb5peqrimgmeapxwoeazla-zlib-1.4-r0.apk.brick'

  'store/26/us/brk-26usdrtsxslcuk33dt6uqeasrdrbu32fnsrtmbpilsslh5da6jgq-xz-libs-5.8.4-r0.apk.brick'

  'store/5f/6h/brk-5f6h42fvytrovpiqc6uef6hb35eujabalgjpgxeksmjvoxwthtca-wasm-pack-v0.15.0-aarch64-unknown-linux-musl.tar.gz.brick'

  'store/76/la/brk-76lao3bnpein6f4ggp4dwci7cdyywjnb5i7by4forhkbzf6lju6a-wasm-pack-0.15.0.brick'

  'store/jo/mf/brk-jomf52m6ijsokfau3fyyvgd7elhgiiavaic5tzdw6lhugeziyhna-wasm-pack-0.15.0.brick'

  'store/xk/pw/brk-xkpwht5j77al73t57tas35u6xacltjd3sdjh6edfidlq5jbuz4ga-wasm-bindgen-cli-0.2.130.brick'

  'store/6o/fb/brk-6ofbtcdyl2ncnjav3ntckdmw6efl7mfixfllsf2cs7377cl3pkkq-wasm-bindgen-0.2.130-aarch64-unknown-linux-gnu.tar.gz.brick'

  'store/ow/oy/brk-owoyhne4rlabd6ti2usbbxf5qm6px4edpaa2ixltmg55lde2ckuq-sqlite-libs-3.48.0-r4.apk.brick'

  'store/j6/az/brk-j6azokdcg4c72ggjyopfahoks5fxc5duku2fwhqxerrggqa4w4wq-rustc-1.99.1-aarch64-unknown-linux-gnu.tar.xz.brick'

  'store/j7/nd/brk-j7ndjrq7aixii7bqtdkm7kw7j6bkvkbekmoqefp3zaanznjiuitq-rust-std-1.99.1-wasm32-unknown-unknown.tar.xz.brick'

  'store/tl/62/brk-tl62xl2nvhg5gvv673ub5jufiio7lgbu6zpmldsomyusnox2htta-rubble-src-checkout.brick'

  'store/6o/4w/brk-6o4wm66qnadsqlllvxr5j7elb4cbrtze23xd2cjolcomfpvpmhcq-rubble-script-shebang.brick'

  'store/od/qb/brk-odqbahexzejvph4rmduwzcwwacchcx6bzzqpejkb5lhhde5bkkua-rubble-canonical-script.brick'

  'store/3b/lb/brk-3blbc3vt3hw6l2yenxtxlwpfnv7432fvq4xhhkr7lbtpk7msi3pq-readline-8.2.13-r0.apk.brick'

  'store/45/pp/brk-45ppndjvm7i5beghuemci3wjwojeswmc65z3ev4qumk53rap4l7q-python3-3.12.16-r0.apk.brick'

  'store/cm/da/brk-cmdaozrcvaymmdfw3jodg7rrc4qwmaqyx6q3jj6u6nsie32hvdxq-publish-output-directory.brick'

  'store/ma/ce/brk-macey2arela2oh55r33f2l5eana2whlqb3bzvi5vlkzpmqumk5ea-rust-std-1.99.1-wasm32-unknown-unknown.brick'

  'store/w6/64/brk-w664xv3i7l4c2vahfdto6wouwerljg7pgln6evk6d4icuwvi4xoa-rust-std-1.99.1.brick'

  'store/5z/qz/brk-5zqzbtecxd2bwjpypfrcgfmzvuqihlmabhg5jtqztyhjc656maja-perl-5.40.4-r0.apk.brick'

  'store/x7/pw/brk-x7pwlzkrrh3cqzsqlvdtwpqpny7mthxe75cr26axhvbzmfui6tra-pcre2-10.43-r1.apk.brick'

  'store/hd/qx/brk-hdqxqr4vfc2rgc3rj5ywrpaykxqly77eix55tldf7wd7nqimpqfa-patchelf.brick'

  'store/dh/zo/brk-dhzowymraqoa262lv45rzgrpjrqdedusoctmkao7qctbpck3qiva-patchelf.brick'

  'store/em/on/brk-emonumondcre3b5pnxo4hp5dzwkoobjp7fi6ofxmqudceo4dxjnq-node-v22.22.3-linux-arm64.tar.xz.brick'

  'store/2b/fw/brk-2bfwkovamqlgqawc2obxigc4yho4jgx6rrkc6tyhubog5tm2vhxa-nghttp2-libs-1.69.0-r0.apk.brick'

  'store/qw/d3/brk-qwd3quqioqiv5a7rm7s73nowdeq6xvvhyrzquhncrfn35xsh5msq-musl-dev-1.2.5-r12.apk.brick'

  'store/jw/hf/brk-jwhfx26nkv24vmnfckbvccnpwdkzwfvxcjty7dhntghaemjlpfxq-mpfr4-4.2.1-r0.apk.brick'

  'store/i6/rp/brk-i6rpnovdyaumnm4dbmqheqhnimae5nyro5b25ewahcsz4tksxefq-mpdecimal-4.0.0-r0.apk.brick'

  'store/fg/32/brk-fg32tsmkrioagedunckpr37qz35rn4b7obxt3wsbxx56ajpxviza-mpc1-1.3.1-r1.apk.brick'

  'store/el/li/brk-elli4da2njhcv4aap6f2a6tueyezrnrnd7hist2qro34ttjryw5a-llvm-tools-1.99.1-aarch64-unknown-linux-gnu.tar.xz.brick'

  'store/ea/y2/brk-eay2yd76jtq2n72kafauwkofupanezwq2muobm7bjlf6mfojk4ma-linux-libc-dev_6.12.86-1_all.deb.brick'

  'store/3e/xo/brk-3exo4yvcmu45p6oevi6u6v7fkppbt2fohg5gpkfvwhjykut7m3wa-linux-headers-6.6-r1.apk.brick'

  'store/kp/e7/brk-kpe7kma33nmt3mijbihbuzazuupuiq4ffqabvfgogzgs2rdp2rfa-libzstd1_1.5.7_dfsg-1_arm64.deb.brick'

  'store/fa/qk/brk-faqk22fjqryqxjx6pkufmb2mttau3gwuv2qu6roi3d4melszcu7q-libunistring-1.2-r0.apk.brick'

  'store/za/b7/brk-zab7x4pj4e4cmrnw753rp5hyl7jadtxtfddargzdbkkqoq2k7uwq-libubsan1_14.2.0-19_arm64.deb.brick'

  'store/qn/3l/brk-qn3lywhoc2dno3mvjvoq3mihzjcc6yz76oy3bvxnhgrsw5ewd7xq-libtsan2_14.2.0-19_arm64.deb.brick'

  'store/gb/4d/brk-gb4dlxkuu36d4olrckbxrdwlkvocpv2amucqerzpih2nv5w3uxuq-libstdc__6_14.2.0-19_arm64.deb.brick'

  'store/fz/so/brk-fzsocvqoawb6atzh5tfjxgahm2yualfjxwxicd55hjyf4gfjo5da-libstdc__-dev-14.2.0-r4.apk.brick'

  'store/hw/ud/brk-hwudtbqp6mtqd433zl777ixamegzf5s6pqjc3vbkw4yy7ca6rpzq-libstdc__-14.2.0-r4.apk.brick'

  'store/sl/7z/brk-sl7zsbzcfjdoz6ohe72ecirudxewciohnjumdqn7bkuunn2hp5lq-libstdc__-14-dev_14.2.0-19_arm64.deb.brick'

  'store/p6/eq/brk-p6eqluqrei7jxrpnr2nogcmndvhzkr37f2j47nrfkscrbtnpy64q-libssl3-3.3.7-r2.apk.brick'

  'store/e7/aw/brk-e7aw53vitgjqbosohujzxudnmbfqylyi27ehtmvbucoevvgocfoq-libsframe1_2.44-3_arm64.deb.brick'

  'store/77/pa/brk-77pafwgzhgk3kbtyd3i5bnikedwfoif6mfaibfesmfc655t35naq-libpsl-0.21.5-r3.apk.brick'

  'store/qm/dv/brk-qmdv4se7cy5zxuxhuq6la3h562eim3kyrj3eud44s2njzmqn3mlq-libpanelw-6.5_p20241006-r3.apk.brick'

  'store/ng/2y/brk-ng2yhab3txqyfgtnrgwttzyliczkrx52jeu7skkoaxeu5d752ynq-libncursesw-6.5_p20241006-r3.apk.brick'

  'store/mf/wk/brk-mfwkvtv3n6hvvrci2nxbilte5df2wpayqreolg3t5xnlwedydz2q-libmpfr6_4.2.2-1_arm64.deb.brick'

  'store/ex/wh/brk-exwhj5vebfaduvvhd7f6xtppocqwgqam7csyi3u5434k3ypqofpq-libmpc3_1.3.1-1_b3_arm64.deb.brick'

  'store/pj/6o/brk-pj6ok275ispcmivb4gpez2bzug46p2ge6a7pd3dncpfzelwebihq-liblsan0_14.2.0-19_arm64.deb.brick'

  'store/3o/ot/brk-3oothg4a44icdojzlibmxrxhn2xs6hase67u2pgy4z77l7gj6kgq-libjansson4_2.14-2_b3_arm64.deb.brick'

  'store/qx/xt/brk-qxxt6f726go3553r3bhxadzrgj637yghleeivlrsywklrpcr3pnq-libitm1_14.2.0-19_arm64.deb.brick'

  'store/3i/sl/brk-3isljfsdiufidx6nanfu323k7zozw2mkua3ht56d2dlnq6eideca-libisl23_0.27-1_arm64.deb.brick'

  'store/s3/pv/brk-s3pvvtqxrdzleije623ea64covxuywd4s6akx2d5lpxokyytr4ea-libidn2-2.3.7-r0.apk.brick'

  'store/hr/3g/brk-hr3gsmedt3iyx26xhety6rvbs2nzhv6o4oyscyt7qvuuixa7fbfa-libhwasan0_14.2.0-19_arm64.deb.brick'

  'store/ks/6e/brk-ks6e3u26mzxm5dwrtt4v2y5z6hltzyyoqnn5v36ctpuvq3z5ebga-libgomp1_14.2.0-19_arm64.deb.brick'

  'store/na/a2/brk-naa2ad3mxbwsl6syyyeikeu6srwar3mxn4lv6faf72kx6hjpq72q-libgomp-14.2.0-r4.apk.brick'

  'store/i3/vz/brk-i3vzwzq5ceekylzear5wrwz4teano37g32htjtcd4rma3zvjzz3a-libgmp10_6.3.0_dfsg-3_arm64.deb.brick'

  'store/3n/3b/brk-3n3bc5ncagillpn2mz3jicaeyjvq6myp5b2prh2kn6tllwded3qa-libgcc-s1_14.2.0-19_arm64.deb.brick'

  'store/bs/cz/brk-bsczck3itaibqqkhhwkkzdh3fv5i477527aika7gfcttdyn6chhq-libgcc-14.2.0-r4.apk.brick'

  'store/rm/4z/brk-rm4zxsn5qycajrfwexlu4perkspongbyp6ae77564am5knq453wa-libgcc-14-dev_14.2.0-19_arm64.deb.brick'

  'store/4r/5l/brk-4r5lcizlc6jpjwkaugnvgfcsclhi64ybjgcx4dipt7ndt2twge7q-libffi-3.8.2-r0.apk.brick'

  'store/ph/ka/brk-phkaufbxxi5ylylcey7t4tkcecqzhgsfzsdqp7p4pxjwgqdt3vsq-libexpat-2.11.0-r0.apk.brick'

  'store/p5/rx/brk-p5rxp6x26yjm6b5t2lf3kco5u2w2zko2k3ma5odcrnnmsixwhj6a-libcurl-8.14.1-r3.apk.brick'

  'store/xa/vn/brk-xavn33v6xwtxgf7j7snhvwd5urqxswa4c2d2hxtjxjza37nizg4a-libctf0_2.44-3_arm64.deb.brick'

  'store/vs/wq/brk-vswqqehwz73whpxezmbr7nf4anbs7slwoknh6pi76q7askntz5iq-libctf-nobfd0_2.44-3_arm64.deb.brick'

  'store/dv/rl/brk-dvrllqig4vloxhgyjrmpzimbvdcatflu5xsgnfnhez77trxhzbaa-libcrypto3-3.3.7-r2.apk.brick'

  'store/yb/6t/brk-yb6tefhslyriibghffdurwb2wvapj6x3xizoboao2doaj7v7xgda-libcc1-0_14.2.0-19_arm64.deb.brick'

  'store/od/lz/brk-odlzblejigvixnek4zw3qpf6kdmpduizlfdol6phkrwrrltm3kdq-libc6_2.41-12_deb13u3_arm64.deb.brick'

  'store/lb/7v/brk-lb7vuv6w3fr43o73swpjgwfuwdhyi7l2xskuuisw3eaekunxv3ia-libc6-dev_2.41-12_deb13u3_arm64.deb.brick'

  'store/kq/oa/brk-kqoaqdowlcmrluolokiygo33evr47gordg5y3gqjf4etscxnee2a-libbz2-1.0.8-r6.apk.brick'

  'store/3p/wy/brk-3pwyzin2s6znyulfwpta6mbiky3ksdwnmvi4k4oblrddcyccpbkq-libbinutils_2.44-3_arm64.deb.brick'

  'store/wx/52/brk-wx522xces6aeljkz5y55o6kdkgi6zgyvebi63xgqxclodxabs56q-libatomic1_14.2.0-19_arm64.deb.brick'

  'store/vq/3s/brk-vq3sirpitu5prsi2ig3ld3d7am7x6cxjxscc4qchsiecywgz3bfa-libatomic-14.2.0-r4.apk.brick'

  'store/fb/xg/brk-fbxgu4t24gr47iq2yhyaygays2hvcmyidx4tkwjmlx52pttyr6yq-libasan8_14.2.0-19_arm64.deb.brick'

  'store/wk/mp/brk-wkmpl2hwgob7qvcfpgzvx56hogur3qhmor7od77tv6hr4gd7eurq-ld-musl.so.brick'

  'store/x6/m3/brk-x6m3rqymxcy5i664gnpmwk7ucihlqh6ycfty4kbsjtg7mmfvb6eq-ld-musl.so.brick'

  'store/kt/bd/brk-ktbdwi3xid4ywlz6il2qlgx67aclu2t5gljy527g7vdnv6h7gaha-jansson-2.14-r4.apk.brick'

  'store/n6/vt/brk-n6vtqu3bxkksa6hlrwirri6entermnuofp2sdqcfcrzxarqrr3hq-isl26-0.26-r1.apk.brick'

  'store/ho/55/brk-ho552ymbr5wqlkbb7xckcvqfjs5fd4ytbrf5rjp3vaqnwocxhx5q-gmp-6.3.0-r2.apk.brick'

  'store/55/c4/brk-55c4dcemtv3uglhsxzgpuohz33hpcpgltpycp2ujpekaezq7327a-glibc-runtime-audit.git.brick'

  'store/nk/ye/brk-nkyeip4ggwqcz7yhvadv5fvx63ed7hlybg6vk3hwqvt33wzh2rka-glibc-gconv-initializer.brick'

  'store/k2/so/brk-k2so56x6aorcxm6l6lmby2ufi3rxlabjzqkugirjxfdlrvqyre3q-git-lfs-3.8.1.brick'

  'store/ja/vo/brk-javoygn44x5n6xgssaolh3my3q6wjibrwxlvctklwbz4i57ye6aa-git-lfs-3.8.1.brick'

  'store/qg/3g/brk-qg3g2dinqfibxj3dkbjqgp6q4vhezm2w5ayy7ibamcbqov7sunuq-git-2.47.3-r0.apk.brick'

  'store/e5/bi/brk-e5bidgxbvr5crgxvo3tckxld466txu5dxi674pplgncc4fifmkva-gdbm-1.24-r0.apk.brick'

  'store/sa/xd/brk-saxdsta5ltm7iomdgyx3f23uma6qmu7hz674djpkjgbgi76tsisa-gcc-14.2.0-r4.apk.brick'

  'store/rg/ds/brk-rgdskue4seruek4fxopdeftkm4uf7jxa7nxjyqkhkj5yak2ebc4a-gcc-14-base_14.2.0-19_arm64.deb.brick'

  'store/q6/6x/brk-q66xooc3uyetlxp6565oyihya5babf4sn3opal27qo6em5wjkuca-gcc-14-aarch64-linux-gnu_14.2.0-19_arm64.deb.brick'

  'store/fu/4g/brk-fu4gjf2vujnnxzbws5i2w57yneqm7tmgiqzxodte6s6rf74vchrq-g__-14.2.0-r4.apk.brick'

  'store/mg/vp/brk-mgvpjsbz7sujl5qdndfmqhtclpxfhlytkeyidejyjfez5jloit7a-g__-14-aarch64-linux-gnu_14.2.0-19_arm64.deb.brick'

  'store/fd/jo/brk-fdjot6csltdy7pfpendap6yybjo5niybzp6knbofokgq7mxbz6kq-curl.brick'

  'store/ov/g7/brk-ovg7cu6kkazcpj32mrk53yc3kb2z2mrl4yd5yzrj3uytgwcanawa-curl.brick'

  'store/nw/jn/brk-nwjntcya5bc7tfxrl5i22jo3v2rnlixwjc6ri3r4kwupxtwlaqsa-cpp-14-aarch64-linux-gnu_14.2.0-19_arm64.deb.brick'

  'store/oy/e2/brk-oye2ypgxbkwk5tvdjf7e2cmrsr7ituchdudsw2znzjzrokjzx5fq-cargo-1.99.1-aarch64-unknown-linux-gnu.tar.xz.brick'

  'store/2i/fu/brk-2ifucdhxoflj6anntvfsnjg5untghnzjvplj47aodaqkqpenxzyq-ca-certificates.pem.brick'

  'store/pv/vz/brk-pvvzoxgx7z6mmjnme5ravamtm5ce2mbexhvimkyopjclasv4dhpq-ca-certificates.pem.brick'

  'store/kc/xm/brk-kcxminepu2ywfwal6sveazxuz3b5emokjvaje5k6edxumr4ncr7q-c-ares-1.34.9-r0.apk.brick'

  'store/2b/to/brk-2btooo6cnofph3xjrdgy2dezt4y4xl47ygmhqslj24ropfoiscdq-bun-linux-aarch64.zip.brick'

  'store/cc/25/brk-cc25q3jglva6ayeaiegjq7f52i5fe3w3j2navr35izea4kmwayaq-brotli-libs-1.1.1-r0.apk.brick'

  'store/ys/rv/brk-ysrvjznwd73kp7ikl6ymcdrfrcuxlklubsx6wlnxzuqa7gwuxdxq-bison-3.8.2-r1.apk.brick'

  'store/4g/be/brk-4gbejr52ozzofmznelc52fgic4nsoasxjr6i4phtf6utztaoz6la-binutils-common_2.44-3_arm64.deb.brick'

  'store/ec/xk/brk-ecxkum7thkjwggmltz3jlz67amewczlvf6ybucueqawsamou6t4a-binutils-aarch64-linux-gnu_2.44-3_arm64.deb.brick'

  'store/sg/dy/brk-sgdyuezwsbzpgusurjxb7bvquikinj455qz7q5c2emyrynor4f3q-binutils-2.43.1-r3.apk.brick'

  'store/zq/h6/brk-zqh6lunhozithbpfnbwqg5j54lg5ze77yzuwedmjltfo45ghffuq-binaryen-version_117-aarch64-linux.tar.gz.brick'

  'store/ta/cn/brk-tacnuufbmsgvjjdv35jnlei72ofv46gglzsjzt76wnp6nf7qphdq-binaryen-117.brick'

  'store/ja/26/brk-ja26s6rmlm22mwviv4hkae3mfkzkcq4tumc55qstm3p444zqmfzq-binaryen-117.brick'

  'store/7g/ai/brk-7gaiswvomctprmbv5i6dhxav3urpsmceezmwy52qv42yok44lygq-bash.brick'

  'store/oc/a4/brk-oca4i4igup25hy7wsfzuzkug2rvvfu2h4d237d6syf33h4co2soq-write-native-toolchain-env.brick'

  'store/kr/tc/brk-krtc32gkhzcn3spc36a3ksbyjoykekcsx7bvmzj2mrxcmaxral2q-write-exec-wrappers.brick'

  'store/fc/jh/brk-fcjhtbtyxa5qk3xy5jhazosrdwgn6npaqbjmm7dmyoi756zrunca-normalize-python-runtime.brick'

  'store/zf/da/brk-zfdanpwpbs2u3ar5qijrkn7nnv3aijzahufatoxxurr4e4rru7xa-nodejs-build-tools.brick'

  'store/ty/qo/brk-tyqosp4fpdd7pjacveojot6m2g5ls3hqljfqp4qerplz2kuwcvua-musl-install-tools.brick'

  'store/ml/m6/brk-mlm6takyekiqm3suyupeytxyc67liky2mwqdeivhcopaoovh2c3q-zstd.brick'

  'store/4a/kp/brk-4akp4e4shmwjpgpj3n6qt7t5wwhltqioq5nihepguyvtwn2gumaq-xz.brick'

  'store/lm/bb/brk-lmbb6iujrwrlaoq65oxsi2yjh6qqs4focnkmlymfeshkdlzfosrq-unzip.brick'

  'store/5f/k2/brk-5fk2gsc2wvpikazwv7m2r2tymf23xnulpwld5ai2csmdkmwetqaa-m4.brick'

  'store/bp/yv/brk-bpyvwhm4bzve42im4kgvpmxekenmlobdxdyw65x5wz5yto3vpc3a-gzip.brick'

  'store/li/qe/brk-liqeef25kxd6agiohfvzkme75fbbkq5cs5m7ojfifiv5y3jlosua-gpatch.brick'

  'store/nq/ez/brk-nqezvr7gvu4qzj2ite3o6mk64b5foml47t6vrs2j37pggzdvnvgq-gnu-sed.brick'

  'store/mh/ux/brk-mhuxl3qogm466jjjfbxne7e5iun5rusy6qpp26aekt65vpamhjqa-gnu-make.brick'

  'store/dk/tq/brk-dktqjk57lvhld37htakm5472rljxvc3dte5plieqdipyxzze6plq-gawk.brick'

  'store/eg/27/brk-eg27735m75zx7aqioqpvqjluaojdeh2kmtsizlotnmpyrir4dvcq-findutils.brick'

  'store/yv/ay/brk-yvayrwqg5legw6u4uqvntspm3qgizvmdz7gen65dlwmy4mjfqk2q-diffutils.brick'

  'store/de/fm/brk-defmfedonkfkblaqtfzjs7kvoq2u5k53xo3zzl43it7q634ax7ja-collect-shared-libraries.brick'

  'store/bn/wq/brk-bnwqa6w363zd76l73ptm5u7wqthwzyxdygt5rnyztadje3hafe2a-perl.brick'

  'store/yy/rj/brk-yyrjximmxz5nsy5s2674rewp6hhbuhasydtpqkwdi43ymhl26tbq-grep.brick'

  'store/hm/wc/brk-hmwc4gikbzc26xhrzqg46mew4jwqtlcfugcqyjk2wyummnutacma-gcc.brick'

  'store/z3/zu/brk-z3zu7eym3hbr2r5k2thkthyci3xqsfz6hlzevuf2dhvj5w7sxfrq-bzip2.brick'

  'store/y3/6j/brk-y36jc6fqzle2ogxmk3yhwtqjohkbox44f7aavi5vxtvuxmstqh6a-bison.brick'

  'store/n7/qb/brk-n7qbevbly56oq5vdzjm2bzhl77wjewdp4k5gmoimlbiv62nbv7pa-bash.brick'

  'store/aj/er/brk-ajernqkf4eezpovbusff7mpicvtuwtshaf7hptls3znvjb56s2wq-zstd.brick'

  'store/yt/5n/brk-yt5noi5764mqbnvv6n6ce2dcsh7smajtviko4wfl4bjbw7x25bia-xz.brick'

  'store/gh/q4/brk-ghq46r5f4orvr6sszvuapmkyflimfvkwlb4hv3t3dsr4k4zwplta-unzip.brick'

  'store/nc/3b/brk-nc3b5fnwrjhizdtqakhrmgkntigd7tkzddqwknxrlyxe6oalqhpa-m4.brick'

  'store/ff/pp/brk-ffppl4gr2kqvvmwgncrxlllkh6z47u6wpzeiyatswpebhvwpbvua-gzip.brick'

  'store/xr/ab/brk-xrabzjajmehgka3yl2q5bx4rm524tarj7rngb7myx5cl4wzjtama-gpatch.brick'

  'store/zc/bn/brk-zcbnhzsvsrb2ugrvykackedb4zet6pjg7txbszo4tgwdkjokandq-gnu-sed.brick'

  'store/g5/zs/brk-g5zshxvbu3styhzy6s7rga2yoofniwkfdlasmxfnt4jnls3bl3oq-gnu-make.brick'

  'store/hi/gq/brk-higqpv2dmyiorfd43aypr6zeuad53wdrig2qr4q3zzgtlwhy42bq-gawk.brick'

  'store/fq/ac/brk-fqacbxvzkp7aqbu5x5ibzixghwcxbmvzfqzhvgxdnq4tm7yoiavq-findutils.brick'

  'store/og/3u/brk-og3uxejhmzd6gzyfx5ggid4dzkwzet7lsi5k7rhpxf5svupsrpva-diffutils.brick'

  'store/re/2a/brk-re2ath5bmiz7epyqk2vw6bysa6bb3jg47ftqitvrah4dsmvxzlpq-perl.brick'

  'store/tb/fs/brk-tbfsz6yscqgyjhqi2s6uzd2vam65e2d2gcrfe6lnzyevowdrb5ja-grep.brick'

  'store/7n/bl/brk-7nbln7t257vqaoc3ds2ksstwso3dmtgkmqprqablxzdwhrxujaoq-gcc.brick'

  'store/a7/yy/brk-a7yytixghyt2s63uxdft2bot7z5bpaqvjhhyrbwk5oek3j6whd2q-bzip2.brick'

  'store/uo/qc/brk-uoqcoqwc3pd3qhp55ta6hijrrojvlcogx2y4uznmwauqfahkwtaa-bison.brick'

  'store/zy/dn/brk-zydn5atoc2sxh2z3uf2jqbdtwctsseprwey2r7kmfze45av5arna-gnu-tar.brick'

  'store/mr/v3/brk-mrv3skvefohwhqxqk3loonbdoqonymgrvgcggyajysjlj44rvo6q-coreutils.brick'

  'store/4f/lg/brk-4flgvofdahdgfignhfh6wctwvk5jcguedefdb6opkzyexe472gsa-python3.brick'

  'store/tk/uv/brk-tkuvt4tbeyovjq23qtl2w2lkcsgyeaxm2ic5jgdubarykovstsgq-glibc-runtime-audit.brick'

  'store/ru/nk/brk-runksmi6aqgvimet6rlxwoqgvclw522wd7clq3wbzvytb2qm2c6q-git.brick'

  'store/pu/ue/brk-puuet3ycpgconbfygwg3d6wu3mculwp2ygl56p5q2gnctwd753ma-bootstrap-env.brick'

  'store/qc/hl/brk-qchl7iij5nou4vdvxju5czw4vxwnifjo2rah54b7bu65p7ea2ana-gcc-glibc.brick'

  'store/7r/6j/brk-7r6ji5nwoqybxjngzq7ns4lrfwhfop6a7k6qrrlio4oj7s46unma-rustc-1.99.1.brick'

  'store/sn/ny/brk-snnyk76xihf7jfhltc3umwzlql6isfbs7wptvkxr7s3eq2spswtq-rubble-elf-runtime.brick'

  'store/gh/5l/brk-gh5leufs7srarfbz4c2na3akdfm7gfbk3ryiqfesfoesx6gwj7jq-nodejs-runtime.brick'

  'store/u4/e7/brk-u4e7pujlf5ekf5tslwjjfy6rzjo6ettv7tw2gyflqwn55q7dgvya-nodejs.brick'

  'store/ob/gf/brk-obgfcgybxzzhilqcrqxiz2fcdfgb4tfcjgemi2s6yvbrq6hi3dxa-llvm-tools-1.99.1.brick'

  'store/lt/z3/brk-ltz3udmouoyojl5hyzxzlz6g32ff25h5ubufs52vheql7abqgeta-linux-native-toolchain.brick'

  'store/q4/ba/brk-q4ba5dypcygn4loylx63yf34ti7hex74jqu3jtvufaybb4kqy77q-cargo-1.99.1.brick'

  'store/ki/5c/brk-ki5cnlogtxg6cuanevpkbstwix5zrgc3axrqhwa36kf6donlzxza-rust-web-wasm-toolchain.brick'

  'store/rn/za/brk-rnzaxxvf6adadliykmsb6wbz5bjq3yktpd57jvr5ue3ia5jxwzzq-rust-toolchain.brick'

  'store/gi/v3/brk-giv3revdhvyyijewj2g577z3xcdqnrarm75jm3zj2dbjvwvows7q-bun-1.4.3.brick'

  'store/46/u6/brk-46u6btbnqkhim377u2w54og4tf7ipfdazvg3ezdcoxmyzbn64lca-gnu-tar.brick'

  'store/3w/m4/brk-3wm4cdhbw7rufcah5dges6g3jzapjyjpwtravjh5rclsluy3vgaq-coreutils.brick'

  'store/zj/dr/brk-zjdr6gql26serbyfzln3fdubfw4kgodmpmnw6hcfcvunqvqv3sjq-python3.brick'

  'store/ur/66/brk-ur66uqwdtxyisvv4qsgzn3opbbgzbyp6v3lta6s6o4nag44sumiq-glibc-runtime-audit.brick'

  'store/i2/xl/brk-i2xlgf3njndou666iporzqeco2sxcvz5gev4fwjytnpuflf4kxca-git.brick'

  'store/ev/g2/brk-evg2b3rzx57gwod5aoj5ctuwm6kncgmxnydhdlwhbl4zmpx3nseq-bootstrap-env.brick'

  'store/fz/pq/brk-fzpqzr2djincwzncz3dhjw5wlfs5xtquvtd7xhyofzfcbrrgpxha-gcc-glibc.brick'

  'store/v6/mp/brk-v6mpblbem3m6xp6slav7nhztwrewvhqp5ivljoqksjkvdxyewo5a-rustc-1.99.1.brick'

  'store/pr/tv/brk-prtvjdmrydn6tqatvhi5qkkrd54oipls6kqsvbakojacx4fp5ohq-rubble-elf-runtime.brick'

  'store/z3/pc/brk-z3pc6g4loluhzj6ueda5v7gp37eyjdt7bu2p4j5oya6mrxwgde5q-wasm-bindgen-cli-0.2.130.brick'

  'store/xy/z7/brk-xyz7oaqr3rlorcfyxnohkiy53kxtow2vhmpmkxrfpnwtlsath4va-nodejs-runtime.brick'

  'store/7j/eg/brk-7jeg5ym2brthrcyxsbvdc6u7r3mh3zz7k3l55x5y7hyvowmasr4q-nodejs.brick'

  'store/d6/2t/brk-d62tkhagy7sxw7nxdmnmwaulc5r3xahokgnsjqmmxr4i7t4fektq-llvm-tools-1.99.1.brick'

  'store/vj/bm/brk-vjbm6n6cgn5uhhcldihgwtyycaqxvbvrzp7ikyfqntwabi326jwa-linux-native-toolchain.brick'

  'store/ru/mc/brk-rumcap5itogwyuhczfumz5ea5qsdas72yniwkysxrcgqo3kzr6la-cargo-1.99.1.brick'

  'store/bc/bm/brk-bcbmxmxowevhegum4ewm7l6h4mnhvcelhktxswtwj3fqauipm2qa-rust-web-wasm-toolchain.brick'

  'store/f6/qw/brk-f6qwi4cj55wuu6kr7ymtmbmyxzuine4noreiv3migxwfojhaccma-rust-toolchain.brick'

  'store/5q/jm/brk-5qjmt7wlijvlqm2clmraaitrlfsdgnzk4mc5wkh3ge2rzawici7q-bun-1.4.3.brick'

  'store/bj/dj/brk-bjdjog4lo5mpxqxh3oqkmk6pmv7fqcfatlsbomz4zptpocpjziqq-RubbleR.git.partial.brick'

  'store/dp/e4/brk-dpe4e7ez4nq7s6zhx4vbgyclkazlugvtzsp5cz3u4vmbaryur4dq-RubbleR.git.partial.brick'

  'store/cf/v4/brk-cfv4sfwwobmpe7n2ivc2kk535isglj5alpxao2bxj5awtbtohnqq-rubble-deps-cache.brick'

  'store/sn/y2/brk-sny26mvx6zzqtghvytprmkggebpk3fbqu5bvntkj6lu4bjr43y7a-rubble-deps-cache.brick'

  'store/zq/oa/brk-zqoabx4ecncoo27qvfn46vipjiccvfwzj6opcvbskar5wazv7voa-RubbleR.git.partial.brick'

  'store/ob/62/brk-ob62agssj5bmqmol5geruc6t2a5t4fdbau6nrgs3cgrfj544a7hq-rubble-web-node-modules.brick'

  'store/6x/be/brk-6xbeurr4ri4bovocudtfe7wcjt73pritbsdgdfs33nujl6zyrxyq-rubble-web-node-modules.brick'

  'store/x3/5h/brk-x35hw67l5cebjhyx54glrojmryku2xmwskcpwprmntmkshbi4l6a-rubble-web-assets.brick'

  'store/li/nv/brk-linv6vejrlmuktmspe3fh2anz5ory25sd4o75fv5xrapwl6gqr2a-RubbleR.git.partial.brick'

  'store/mj/rt/brk-mjrt4zw2vedh7ofz4czq4rnc2wikfi54ucnk7gcbyratt5emj3hq-rubble-web-assets.brick'

  'store/gc/3o/brk-gc3o6l4hqhd24gfirpctg2gt4ywn5i5ey6rygbww6jcevp3hfega-RubbleR.git.brick'

  'store/fn/i5/brk-fni5iww6zq3yzdwraiycanmnnxm5l7n5uxi2rngbhd7obgqqeyla-rubble.brick'

  'store/ql/7q/brk-ql7qqnofshofhdvaxmpy6sqlln6qmyujx2iemfems4iicrypo2za-RubbleR.git.brick'

  'store/sg/mv/brk-sgmvsovdcyeutqbti6pvt5m5wod25r3xusowszrjdnagmu5ebegq-rubble.brick'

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