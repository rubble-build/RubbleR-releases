### Brick Details: `drdfiey-rubble`

| Field | Value |
| --- | --- |
| ID | <code>drdfieyy6lk72avqco65tdt7zgpsms7ix2j4b4g7whvgisiqtgha-rubble</code> |
| Platform | <code>aarch64-linux (build&#58; aarch64-linux, inferred)</code> |
| Flags | <code>opaque</code>, <code>runtime (/var/lib/rubble)</code> |
| Outputs (7) | <code>out</code>, <code>bin</code>, <code>docs</code>, <code>inventory</code>, <code>lib</code>, <code>scripts</code>, <code>web</code> |
| Env | <code>BUILD&#95;TYPE=release</code> · impure: <code>RUST&#95;LOG</code> |
| Actions (2) | <code>shell (7 lines)</code>, <code>shell (301 lines)</code> |

<details>
<summary>Inputs (10)</summary>

**Inputs**
- `rubble_patchelf -> acziqgd-patchelf`
- `perl -> 5dr6fgf-perl` (`pre-build`)
- `glibc_audit -> k4ozpak-glibc-runtime-audit`
- `bootstrap -> j65l3ek-rubble-runtime-env` (`transitive`, `pre-checkout`)
- `rubble_elf_runtime -> jurjcfp-rubble-elf-runtime` (`transitive`)
- `dryzoqt-rust-toolchain` (`after: bootstrap`, `pre-build`)
- `bun -> xffa4xo-bun-1.4.3` (`transitive`)
- `deps_cache -> vndqsmp-rubble-deps-cache`
- `web_assets -> vb2vhf3-rubble-web-assets`
- `src -> wyinsuc-RubbleR.git` (`post-checkout`, `install-to: dir->./`)

</details>
