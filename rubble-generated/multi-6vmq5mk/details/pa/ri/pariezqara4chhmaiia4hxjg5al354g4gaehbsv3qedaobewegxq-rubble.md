### Brick Details: `pariezq-rubble`

| Field | Value |
| --- | --- |
| ID | <code>pariezqara4chhmaiia4hxjg5al354g4gaehbsv3qedaobewegxq-rubble</code> |
| Platform | <code>x86&#95;64-linux (build&#58; x86&#95;64-linux, inferred)</code> |
| Flags | <code>opaque</code>, <code>runtime (/var/lib/rubble)</code> |
| Outputs (7) | <code>out</code>, <code>bin</code>, <code>docs</code>, <code>inventory</code>, <code>lib</code>, <code>scripts</code>, <code>web</code> |
| Env | <code>BUILD&#95;TYPE=release</code> · impure: <code>RUST&#95;LOG</code> |
| Actions (2) | <code>shell (2 lines)</code>, <code>shell (303 lines)</code> |

<details>
<summary>Inputs (10)</summary>

**Inputs**
- `rubble_patchelf -> hdqxqr4-patchelf`
- `glibc_audit -> tkuvt4t-glibc-runtime-audit`
- `bootstrap -> puuet3y-bootstrap-env` (`transitive`, `pre-checkout`)
- `k2so56x-git-lfs-3.8.1` (`after: bootstrap`, `pre-checkout`)
- `rubble_elf_runtime -> snnyk76-rubble-elf-runtime` (`transitive`)
- `rnzaxxv-rust-toolchain` (`after: bootstrap`, `pre-build`)
- `bun -> giv3rev-bun-1.4.3` (`transitive`)
- `deps_cache -> sny26mv-rubble-deps-cache`
- `web_assets -> x35hw67-rubble-web-assets`
- `src -> xxfxsjv-RubbleR.git` (`post-checkout`, `install-to: dir->./`)

</details>
