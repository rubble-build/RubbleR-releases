### Brick Details: `a3go3jn-gcc-9.5.0-stage3`

| Field | Value |
| --- | --- |
| ID | <code>a3go3jnrzl2qiycnafajasytdwnopsxxbyd3j2dzjsntkdt6ogvq-gcc-9.5.0-stage3</code> |
| Platform | <code>aarch64-linux (build&#58; aarch64-linux, inferred)</code> |
| Flags | <code>runtime (/var/lib/rubble)</code> |
| Outputs (1) | <code>out</code> |
| Env | impure: <code>BUILD&#95;JOBS</code> |
| Vars (3) | <code>ld&#95;musl&#95;name=ld-musl-aarch64.so.1</code> · <code>target&#95;triple=aarch64-linux-musl</code> · <code>version=9.5.0</code> |
| Actions (7) | <code>write -&gt; shims/pod2man</code>, <code>write -&gt; p64.cc</code>, <code>shell (13 lines)</code>, <code>shell (18 lines)</code>, <code>shell (55 lines)</code>, <code>shell (32 lines)</code>, <code>shell (6 lines)</code> |

<details>
<summary>Inputs (9)</summary>

**Inputs**
- `mpfr_src -> ahzh6bi-mpfr-3.1.4.tar.bz2`
- `mpc_src -> yztjrb2-mpc-1.0.3.tar.gz`
- `gmp_src -> bbcixsx-gmp-6.1.0.tar.bz2`
- `gcc_src -> vzkfda3-gcc-9.5.0.tar.xz`
- `binutils -> 5h37we3-binutils-2.30-stage2` (`transitive`)
- `gcc47 -> dv25jur-gcc-4.7-linaro-stage3`
- `tools -> q7pku4w-stage3-tools`
- `linux_headers -> pk5vivf-linux-headers-4.14-stage3`
- `musl -> mwlxvxw-musl-1.2.5-stage3` (`transitive`)

</details>
