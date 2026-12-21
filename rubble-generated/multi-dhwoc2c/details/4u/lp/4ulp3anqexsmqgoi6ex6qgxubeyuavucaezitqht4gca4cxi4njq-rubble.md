### Brick Details: `4ulp3an-rubble`

| Field | Value |
| --- | --- |
| ID | <code>4ulp3anqexsmqgoi6ex6qgxubeyuavucaezitqht4gca4cxi4njq-rubble</code> |
| Platform | <code>x86&#95;64-linux (build&#58; x86&#95;64-linux, inferred)</code> |
| Flags | <code>opaque</code>, <code>runtime (/var/lib/rubble)</code> |
| Outputs (7) | <code>out</code>, <code>bin</code>, <code>docs</code>, <code>inventory</code>, <code>lib</code>, <code>scripts</code>, <code>web</code> |
| Env | <code>BUILD&#95;TYPE=release</code> · impure: <code>RUST&#95;LOG</code> |
| Actions (2) | <code>shell (7 lines)</code>, <code>shell (301 lines)</code> |

<details>
<summary>Inputs (10)</summary>

**Inputs**
- `rubble_patchelf -> xfwlu7r-patchelf`
- `perl -> v7xmgau-perl` (`pre-build`)
- `glibc_audit -> ifletzi-glibc-runtime-audit`
- `bootstrap -> n3u4tio-rubble-runtime-env` (`transitive`, `pre-checkout`)
- `rubble_elf_runtime -> sx6am2w-rubble-elf-runtime` (`transitive`)
- `otdzwbp-rust-toolchain` (`after: bootstrap`, `pre-build`)
- `bun -> ixhotfk-bun-1.4.3` (`transitive`)
- `deps_cache -> g6k7iom-rubble-deps-cache`
- `web_assets -> j6khjgl-rubble-web-assets`
- `src -> wyinsuc-RubbleR.git` (`post-checkout`, `install-to: dir->./`)

</details>
