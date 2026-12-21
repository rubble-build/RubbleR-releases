### Brick Details: `yaarrab-gcc-glibc`

| Field | Value |
| --- | --- |
| ID | <code>yaarrabmsuzxwund4xgcafs5kgc3jhq6hfifvjfxycc6zhvk3n3q-gcc-glibc</code> |
| Platform | <code>aarch64-linux (build&#58; aarch64-linux, inferred)</code> |
| Flags | <code>opaque</code>, <code>runtime (/var/lib/rubble)</code> |
| Outputs (5) | <code>glibc&#95;toolchain</code>, <code>bin</code>, <code>include</code>, <code>lib</code>, <code>libexec</code> |
| Vars (5) | <code>gnu&#95;triple=aarch64-linux-gnu</code> · <code>has&#95;quadmath=0</code> · <code>ld&#95;linux&#95;dir=lib</code> · <code>ld&#95;linux&#95;name=ld-linux-aarch64.so.1</code> · <code>ld&#95;spec&#95;path=/lib/ld-linux-aarch64%{mbig-endian&#58;&#95;be}%{mabi=ilp32&#58;&#95;ilp32}.so.1</code> |
| Actions (2) | <code>shell (376 lines)</code>, <code>shell (4 lines)</code> |

<details>
<summary>Inputs (8)</summary>

**Inputs**
- `cmdaozr-publish-output-directory` (`pre-build`)
- `patchelf -> acziqgd-patchelf`
- `binutils -> wekjw6j-binutils`
- `coreutils -> cx5xtre-coreutils`
- `zt7f3pe-stdenv` (`pre-build`)
- `glibc_audit -> k4ozpak-glibc-runtime-audit`
- `gcc_stage -> fhm4tbt-gcc-glibc-prebuilt-stage`
- `runtime -> jurjcfp-rubble-elf-runtime` (`transitive`)

</details>
