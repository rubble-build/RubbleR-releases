### Brick Details: `6347qc6-rubble`

| Field | Value |
| --- | --- |
| ID | <code>6347qc6dcbv4bt3jvpvzpa7gcntc53rl265cvfpfef4ixqad4aeq-rubble</code> |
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
- `rubble_elf_runtime -> 7bwfyzm-rubble-elf-runtime` (`transitive`)
- `fwe6sq4-rust-toolchain` (`after: bootstrap`, `pre-build`)
- `bun -> li5cnih-bun-1.4.3` (`transitive`)
- `deps_cache -> 7k4t7tw-rubble-deps-cache`
- `web_assets -> pdwryba-rubble-web-assets`
- `src -> xzkpssc-RubbleR.git` (`post-checkout`, `install-to: dir->./`)

</details>
