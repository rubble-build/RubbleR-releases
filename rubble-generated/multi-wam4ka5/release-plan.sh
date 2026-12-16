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

  'store/g5/r5/brk-g5r5a7z3ismvnzq5uwsre6sfoiprc6smte4xd4jcchttjjvqidtq-xz-5.8.4-r0.apk.brick'

  'store/5f/6h/brk-5f6h42fvytrovpiqc6uef6hb35eujabalgjpgxeksmjvoxwthtca-wasm-pack-v0.15.0-aarch64-unknown-linux-musl.tar.gz.brick'

  'store/76/la/brk-76lao3bnpein6f4ggp4dwci7cdyywjnb5i7by4forhkbzf6lju6a-wasm-pack-0.15.0.brick'

  'store/jo/mf/brk-jomf52m6ijsokfau3fyyvgd7elhgiiavaic5tzdw6lhugeziyhna-wasm-pack-0.15.0.brick'

  'store/xk/pw/brk-xkpwht5j77al73t57tas35u6xacltjd3sdjh6edfidlq5jbuz4ga-wasm-bindgen-cli-0.2.130.brick'

  'store/6o/fb/brk-6ofbtcdyl2ncnjav3ntckdmw6efl7mfixfllsf2cs7377cl3pkkq-wasm-bindgen-0.2.130-aarch64-unknown-linux-gnu.tar.gz.brick'

  'store/dx/bm/brk-dxbm5xbf7vkb35noka43so2duja6uw3kitmmhxbybcer6op5bcla-utmps-libs-0.1.2.3-r2.apk.brick'

  'store/4u/ec/brk-4uecjax2lpo5idputrmq6yayy6admss7pdzmgzf6pwomzimzj3qa-unzip-6.0-r15.apk.brick'

  'store/pt/g4/brk-ptg4o4phfr2eutq2xrcoqi6zx2d2rk4nqoxdm73hvskgosibuh4a-tar-1.35-r2.apk.brick'

  'store/ow/oy/brk-owoyhne4rlabd6ti2usbbxf5qm6px4edpaa2ixltmg55lde2ckuq-sqlite-libs-3.48.0-r4.apk.brick'

  'store/tt/xo/brk-ttxoxb3lfk7t3rzpgq4m42lsl7lmgzt2e5w5pdt6rxna3q6pulra-skalibs-libs-2.14.3.0-r0.apk.brick'

  'store/is/xo/brk-isxo3o4skm7vtiqyhakx4x4uxrw7hnycm3ldwp43grskdhxl3qxq-sed-4.9-r2.apk.brick'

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

  'store/qb/rl/brk-qbrlu376mq3m5jhng65mdeobdbrpjzv3thrthfrpvoam77zovt3q-patchelf-0.18.0-aarch64.tar.gz.brick'

  'store/ac/zi/brk-acziqgd67gkdt6k5utdbm2zpowmewxtrn6sdcs56y77qjfuczhza-patchelf.brick'

  'store/xf/wl/brk-xfwlu7rgoi5vymwakweginyj6fvqgqj3rncpc57cshwb5x7oj3xa-patchelf.brick'

  'store/ad/yk/brk-adykhpm55qerngmtx6ke7csou4r73gh5lnubblp7jj6ro4oeyxna-patch-2.7.6-r10.apk.brick'

  'store/em/on/brk-emonumondcre3b5pnxo4hp5dzwkoobjp7fi6ofxmqudceo4dxjnq-node-v22.22.3-linux-arm64.tar.xz.brick'

  'store/2b/fw/brk-2bfwkovamqlgqawc2obxigc4yho4jgx6rrkc6tyhubog5tm2vhxa-nghttp2-libs-1.69.0-r0.apk.brick'

  'store/i6/rp/brk-i6rpnovdyaumnm4dbmqheqhnimae5nyro5b25ewahcsz4tksxefq-mpdecimal-4.0.0-r0.apk.brick'

  'store/hd/hi/brk-hdhimhaqn7bul5k67m2gmw4ea6xibuprz2mgla5obsjibs7tfnoa-make-4.4.1-r2.apk.brick'

  'store/el/li/brk-elli4da2njhcv4aap6f2a6tueyezrnrnd7hist2qro34ttjryw5a-llvm-tools-1.99.1-aarch64-unknown-linux-gnu.tar.xz.brick'

  'store/ea/y2/brk-eay2yd76jtq2n72kafauwkofupanezwq2muobm7bjlf6mfojk4ma-linux-libc-dev_6.12.86-1_all.deb.brick'

  'store/kp/e7/brk-kpe7kma33nmt3mijbihbuzazuupuiq4ffqabvfgogzgs2rdp2rfa-libzstd1_1.5.7_dfsg-1_arm64.deb.brick'

  'store/fa/qk/brk-faqk22fjqryqxjx6pkufmb2mttau3gwuv2qu6roi3d4melszcu7q-libunistring-1.2-r0.apk.brick'

  'store/za/b7/brk-zab7x4pj4e4cmrnw753rp5hyl7jadtxtfddargzdbkkqoq2k7uwq-libubsan1_14.2.0-19_arm64.deb.brick'

  'store/qn/3l/brk-qn3lywhoc2dno3mvjvoq3mihzjcc6yz76oy3bvxnhgrsw5ewd7xq-libtsan2_14.2.0-19_arm64.deb.brick'

  'store/gb/4d/brk-gb4dlxkuu36d4olrckbxrdwlkvocpv2amucqerzpih2nv5w3uxuq-libstdc__6_14.2.0-19_arm64.deb.brick'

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

  'store/zw/da/brk-zwdawolcw4fqjnlmmwfrxjwrxcplq7t3jb73x5seskofbtj353na-libattr-2.5.2-r2.apk.brick'

  'store/wx/52/brk-wx522xces6aeljkz5y55o6kdkgi6zgyvebi63xgqxclodxabs56q-libatomic1_14.2.0-19_arm64.deb.brick'

  'store/fb/xg/brk-fbxgu4t24gr47iq2yhyaygays2hvcmyidx4tkwjmlx52pttyr6yq-libasan8_14.2.0-19_arm64.deb.brick'

  'store/wk/mp/brk-wkmpl2hwgob7qvcfpgzvx56hogur3qhmor7od77tv6hr4gd7eurq-ld-musl.so.brick'

  'store/x6/m3/brk-x6m3rqymxcy5i664gnpmwk7ucihlqh6ycfty4kbsjtg7mmfvb6eq-ld-musl.so.brick'

  'store/kt/bd/brk-ktbdwi3xid4ywlz6il2qlgx67aclu2t5gljy527g7vdnv6h7gaha-jansson-2.14-r4.apk.brick'

  'store/ws/jd/brk-wsjd6bhyeay7o42k276g7ep5plfqmlqubqztlvbu5aw7rjjeuq2a-gzip-1.13-r1.apk.brick'

  'store/ja/2g/brk-ja2gawpefozngsdbmzs5n2a66ujesjats2qcq7homnixclj6iqrq-grep-3.11-r0.apk.brick'

  'store/55/c4/brk-55c4dcemtv3uglhsxzgpuohz33hpcpgltpycp2ujpekaezq7327a-glibc-runtime-audit.git.brick'

  'store/nk/ye/brk-nkyeip4ggwqcz7yhvadv5fvx63ed7hlybg6vk3hwqvt33wzh2rka-glibc-gconv-initializer.brick'

  'store/3f/sh/brk-3fshyug6qhrpagplgmjair24ruoj242wthm36helxcchnv4y2cuq-git-lfs-linux-arm64-v3.8.1.tar.gz.brick'

  'store/pu/to/brk-putonex57eait3pvkywb2w6pjyxrnaoo7ys57ezmjk6h6p5zc37q-git-lfs-3.8.1.brick'

  'store/ew/ox/brk-ewoxkzq2i2dcmgcupsgtdtk7avfsgclq5fpm2p25kuipndmmv3da-git-lfs-3.8.1.brick'

  'store/qg/3g/brk-qg3g2dinqfibxj3dkbjqgp6q4vhezm2w5ayy7ibamcbqov7sunuq-git-2.47.3-r0.apk.brick'

  'store/e5/bi/brk-e5bidgxbvr5crgxvo3tckxld466txu5dxi674pplgncc4fifmkva-gdbm-1.24-r0.apk.brick'

  'store/rg/ds/brk-rgdskue4seruek4fxopdeftkm4uf7jxa7nxjyqkhkj5yak2ebc4a-gcc-14-base_14.2.0-19_arm64.deb.brick'

  'store/q6/6x/brk-q66xooc3uyetlxp6565oyihya5babf4sn3opal27qo6em5wjkuca-gcc-14-aarch64-linux-gnu_14.2.0-19_arm64.deb.brick'

  'store/5t/d6/brk-5td6qvq3hkwnfc5vqh6lcuv5xlk5yh26d2esafb7byxkpwl6klua-gawk-5.3.1-r0.apk.brick'

  'store/mg/vp/brk-mgvpjsbz7sujl5qdndfmqhtclpxfhlytkeyidejyjfez5jloit7a-g__-14-aarch64-linux-gnu_14.2.0-19_arm64.deb.brick'

  'store/m5/ln/brk-m5lnpllbzm555r5zuagxbaoqomumjvcwyoq7xdkffysmdvteelwa-findutils-4.10.0-r0.apk.brick'

  'store/oh/zg/brk-ohzg3khe3y5zbg6it742hi63cwoz7k3vbr5jufkccupj4kcrkpwq-curl-linux-aarch64-musl-8.18.0.tar.xz.brick'

  'store/nw/jn/brk-nwjntcya5bc7tfxrl5i22jo3v2rnlixwjc6ri3r4kwupxtwlaqsa-cpp-14-aarch64-linux-gnu_14.2.0-19_arm64.deb.brick'

  'store/5w/sm/brk-5wsmysbedc7wbcb22csq254i5hrsdbwpdwuzyi5seacce7a4iaoa-coreutils-sha512sum-9.5-r2.apk.brick'

  'store/k2/sq/brk-k2sq3ksyc4xg4n3byfvtc2xp2by5lw3uus2pjw4ro7y4ad54uo4q-coreutils-fmt-9.5-r2.apk.brick'

  'store/cn/su/brk-cnsuk57bulhj544m3skp3wwq4lsh5qegyneycg7bgfo2zzu5z7ua-coreutils-env-9.5-r2.apk.brick'

  'store/es/h7/brk-esh7pawc46nsh5b2uuykm4qsjsoowbes5uu4nt2kcg6hocags6vq-coreutils-9.5-r2.apk.brick'

  'store/oy/e2/brk-oye2ypgxbkwk5tvdjf7e2cmrsr7ituchdudsw2znzjzrokjzx5fq-cargo-1.99.1-aarch64-unknown-linux-gnu.tar.xz.brick'

  'store/54/2g/brk-542g5er5gfmwlas6lbmnq4oretozbnpbj7j4z6pv33y3q7whji3q-ca-certificates.pem.brick'

  'store/p5/eb/brk-p5ebnikkn7phl3xojq52xmdrfb2de5dldc3qfbkr3euo6kxr3ala-ca-certificates-bundle-20261020-r0.apk.brick'

  'store/2b/di/brk-2bdie3svbsirqufaatdxlufartcyeh4abshdtks6ad6d5piy27la-ca-certificates.pem.brick'

  'store/kc/xm/brk-kcxminepu2ywfwal6sveazxuz3b5emokjvaje5k6edxumr4ncr7q-c-ares-1.34.9-r0.apk.brick'

  'store/2b/to/brk-2btooo6cnofph3xjrdgy2dezt4y4xl47ygmhqslj24ropfoiscdq-bun-linux-aarch64.zip.brick'

  'store/cc/25/brk-cc25q3jglva6ayeaiegjq7f52i5fe3w3j2navr35izea4kmwayaq-brotli-libs-1.1.1-r0.apk.brick'

  'store/4g/be/brk-4gbejr52ozzofmznelc52fgic4nsoasxjr6i4phtf6utztaoz6la-binutils-common_2.44-3_arm64.deb.brick'

  'store/ec/xk/brk-ecxkum7thkjwggmltz3jlz67amewczlvf6ybucueqawsamou6t4a-binutils-aarch64-linux-gnu_2.44-3_arm64.deb.brick'

  'store/sg/dy/brk-sgdyuezwsbzpgusurjxb7bvquikinj455qz7q5c2emyrynor4f3q-binutils-2.43.1-r3.apk.brick'

  'store/zq/h6/brk-zqh6lunhozithbpfnbwqg5j54lg5ze77yzuwedmjltfo45ghffuq-binaryen-version_117-aarch64-linux.tar.gz.brick'

  'store/ta/cn/brk-tacnuufbmsgvjjdv35jnlei72ofv46gglzsjzt76wnp6nf7qphdq-binaryen-117.brick'

  'store/ja/26/brk-ja26s6rmlm22mwviv4hkae3mfkzkcq4tumc55qstm3p444zqmfzq-binaryen-117.brick'

  'store/g3/fx/brk-g3fxen4ug3f3g34imdsefwplwd3ulzn75tn5uxd5jqe7t23bzyna-bash-linux-aarch64.brick'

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

  'store/yz/gk/brk-yzgklzdadme7kwaysq5dwe32m2bls45a5autspgdity3vgm4ohca-write-native-toolchain-env.brick'

  'store/5h/3g/brk-5h3gbbckljou6lpe4va5bvgc6gdmmxhxbrawytmxtwgz4vnzdnla-normalize-python-runtime.brick'

  'store/qn/rl/brk-qnrlid5rslzr6heuqn25gklsn27ow4pmia5jsi7zwzaoa263zzsa-nodejs-build-tools.brick'

  'store/yr/ne/brk-yrnexj7buee3jiahiefl24elesynr45ld446l24zfpj5uerppbfq-musl-install-tools.brick'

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

  'store/rt/7v/brk-rt7v3n6edsuip2imoaopkrkpnjncqxvs4nhn5lxboglkcblyyuva-collect-shared-libraries.brick'

  'store/5d/r6/brk-5dr6fgfty3pyi3tad3tsv3sbn2icaih55vo3vvct4ebdf57jy7fa-perl.brick'

  'store/nw/7c/brk-nw7cnwrfrdoxbhraauuusxdupwrvlspj3wmb4qzys7oogydfi3wq-grep.brick'

  'store/we/kj/brk-wekjw6joh2vyzilxpjq7nlsjcwtd73wt57irawpafnuvmy4jooaq-binutils.brick'

  'store/zu/52/brk-zu526cvdk3lh6kalgbam4fjg7nffoxy3pllwncazza5j2p3jkiyq-elf-tools.brick'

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

  'store/7g/wd/brk-7gwdsqgvkrl5q7ztjhu2z65wbjt2eywqrtwg7xc7jewdoolhnmea-acl-libs-2.3.2-r1.apk.brick'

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

  'store/xy/wz/brk-xywzmov4yxvtlpzclzpau3pwtmun47e4y46xxgcauglh6afupzta-RubbleR.git.partial.brick'

  'store/7i/pr/brk-7iprwj7z25iam7uf6xcmiwjdk7icmvwb77fqlvrqhcs73sfqinma-RubbleR.git.partial.brick'

  'store/dp/e4/brk-dpe4e7ez4nq7s6zhx4vbgyclkazlugvtzsp5cz3u4vmbaryur4dq-RubbleR.git.partial.brick'

  'store/qt/dw/brk-qtdw4yvfhite4sjlwlpwjzqhw3j4huv5h2y6kpzmnflk56bidzna-rubble-deps-cache.brick'

  'store/7k/4t/brk-7k4t7twepm7j2qrl7tgmlup2qtudiur4yotzzspootlor6sa7hua-rubble-deps-cache.brick'

  'store/zq/oa/brk-zqoabx4ecncoo27qvfn46vipjiccvfwzj6opcvbskar5wazv7voa-RubbleR.git.partial.brick'

  'store/ma/ej/brk-maeji6jyyqpkxsmz542ckharu6thek5wvlu7fcqraglzccltbgjq-rubble-web-node-modules.brick'

  'store/7s/hz/brk-7shzcrqsgvknzfpgrgx25w5gr26ongrsjaekfbktprxrsw5rji6a-rubble-web-node-modules.brick'

  'store/7v/ym/brk-7vymxnwvtvwyonmfhjahp3ewl5bs5wzamakxjtcquvpkuq76x3jq-rubble-web-assets.brick'

  'store/pd/wr/brk-pdwrybampuw7zfe5prstlgkcdrq54ztczrfz5wooxye4ta4dtfwa-rubble-web-assets.brick'

  'store/o3/vx/brk-o3vxvjqsj4a3ld7fpigbcg35ulgvukbcsv7lddh4ogxxb4kyvelq-RubbleR.git.brick'

  'store/xc/ni/brk-xcniyinxplmbnomamnphww2wngyhwdgrcl7aqdtyr7z7i54bm7hq-rubble.brick'

  'store/xz/kp/brk-xzkpsscsftm45w7z2b7tpgh66okchysqdssgpqvte73m7nvqvh2a-RubbleR.git.brick'

  'store/63/47/brk-6347qc6dcbv4bt3jvpvzpa7gcntc53rl265cvfpfef4ixqad4aeq-rubble.brick'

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