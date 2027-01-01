### Brick Details: `jl2v3bg-gcc-9.5.0-stage3`

| Field | Value |
| --- | --- |
| ID | <code>jl2v3bglnn56zmb2cjke765bi6dj2drks3spmt5r35dl675uzoxa-gcc-9.5.0-stage3</code> |
| Platform | <code>x86&#95;64-linux (build&#58; x86&#95;64-linux, inferred)</code> |
| Flags | <code>runtime (/var/lib/rubble)</code> |
| Outputs (1) | <code>out</code> |
| Env | impure: <code>BUILD&#95;JOBS</code> |
| Vars (3) | <code>ld&#95;musl&#95;name=ld-musl-x86&#95;64.so.1</code> · <code>target&#95;triple=x86&#95;64-linux-musl</code> · <code>version=9.5.0</code> |
| Actions (7) | <code>write -&gt; shims/pod2man</code>, <code>write -&gt; p64.cc</code>, <code>shell (13 lines)</code>, <code>shell (18 lines)</code>, <code>shell (55 lines)</code>, <code>shell (32 lines)</code>, <code>shell (6 lines)</code> |

<details>
<summary>Inputs (9)</summary>

**Inputs**
- `mpfr_src -> ahzh6bi-mpfr-3.1.4.tar.bz2`
- `mpc_src -> yztjrb2-mpc-1.0.3.tar.gz`
- `gmp_src -> bbcixsx-gmp-6.1.0.tar.bz2`
- `gcc_src -> vzkfda3-gcc-9.5.0.tar.xz`
- `binutils -> sk75cmo-binutils-2.30-stage2` (`transitive`)
- `gcc47 -> nrvfkwf-gcc-4.7-linaro-stage3`
- `tools -> mwkjwbf-stage3-tools`
- `linux_headers -> wymvbdm-linux-headers-4.14-stage3`
- `musl -> vw2zr46-musl-1.2.5-stage3` (`transitive`)

</details>
