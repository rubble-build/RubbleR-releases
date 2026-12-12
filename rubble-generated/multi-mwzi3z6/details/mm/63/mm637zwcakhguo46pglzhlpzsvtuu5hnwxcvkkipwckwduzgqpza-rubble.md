### Brick Details: `mm637zw-rubble`

| Field | Value |
| --- | --- |
| ID | <code>mm637zwcakhguo46pglzhlpzsvtuu5hnwxcvkkipwckwduzgqpza-rubble</code> |
| Platform | <code>aarch64-linux (build&#58; aarch64-linux, inferred)</code> |
| Flags | <code>opaque</code>, <code>runtime (/var/lib/rubble)</code> |
| Outputs (7) | <code>out</code>, <code>bin</code>, <code>docs</code>, <code>inventory</code>, <code>lib</code>, <code>scripts</code>, <code>web</code> |
| Env | <code>BUILD&#95;TYPE=release</code> · impure: <code>RUST&#95;LOG</code> |
| Actions (2) | <code>shell (2 lines)</code>, <code>shell (298 lines)</code> |

<details>
<summary>Inputs (10)</summary>

**Inputs**
- `rubble_patchelf -> dhzowym-patchelf`
- `bootstrap -> evg2b3r-bootstrap-env` (`transitive`, `pre-checkout`)
- `javoygn-git-lfs-3.8.1` (`after: bootstrap`, `pre-checkout`)
- `glibc_support -> 7bdre6q-glibc-runtime-support` (`transitive`)
- `rubble_elf_runtime -> xkzwstv-rubble-elf-runtime` (`transitive`)
- `jg4clu3-rust-toolchain` (`after: bootstrap`, `pre-build`)
- `deps_cache -> 6iltpyp-rubble-deps-cache`
- `web_assets -> kow5aj2-rubble-web-assets`
- `bun -> jbfll6c-bun-1.4.3` (`transitive`)
- `src -> jwavorh-RubbleR.git` (`post-checkout`, `install-to: dir->./`)

</details>
