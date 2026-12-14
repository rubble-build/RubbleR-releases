### Brick Details: `sgmvsov-rubble`

| Field | Value |
| --- | --- |
| ID | <code>sgmvsovdcyeutqbti6pvt5m5wod25r3xusowszrjdnagmu5ebegq-rubble</code> |
| Platform | <code>aarch64-linux (build&#58; aarch64-linux, inferred)</code> |
| Flags | <code>opaque</code>, <code>runtime (/var/lib/rubble)</code> |
| Outputs (7) | <code>out</code>, <code>bin</code>, <code>docs</code>, <code>inventory</code>, <code>lib</code>, <code>scripts</code>, <code>web</code> |
| Env | <code>BUILD&#95;TYPE=release</code> · impure: <code>RUST&#95;LOG</code> |
| Actions (2) | <code>shell (2 lines)</code>, <code>shell (303 lines)</code> |

<details>
<summary>Inputs (10)</summary>

**Inputs**
- `rubble_patchelf -> dhzowym-patchelf`
- `glibc_audit -> ur66uqw-glibc-runtime-audit`
- `bootstrap -> evg2b3r-bootstrap-env` (`transitive`, `pre-checkout`)
- `javoygn-git-lfs-3.8.1` (`after: bootstrap`, `pre-checkout`)
- `rubble_elf_runtime -> prtvjdm-rubble-elf-runtime` (`transitive`)
- `f6qwi4c-rust-toolchain` (`after: bootstrap`, `pre-build`)
- `bun -> 5qjmt7w-bun-1.4.3` (`transitive`)
- `deps_cache -> cfv4sfw-rubble-deps-cache`
- `web_assets -> mjrt4zw-rubble-web-assets`
- `src -> ql7qqno-RubbleR.git` (`post-checkout`, `install-to: dir->./`)

</details>
