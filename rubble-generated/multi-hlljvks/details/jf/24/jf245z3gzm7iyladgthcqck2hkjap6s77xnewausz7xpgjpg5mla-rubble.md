### Brick Details: `jf245z3-rubble`

| Field | Value |
| --- | --- |
| ID | <code>jf245z3gzm7iyladgthcqck2hkjap6s77xnewausz7xpgjpg5mla-rubble</code> |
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
- `rubble_elf_runtime -> i4wpuod-rubble-elf-runtime` (`transitive`)
- `yv5d5hn-rust-toolchain` (`after: bootstrap`, `pre-build`)
- `bun -> oemwaek-bun-1.4.3` (`transitive`)
- `deps_cache -> qtdw4yv-rubble-deps-cache`
- `web_assets -> k7tccli-rubble-web-assets`
- `src -> t6wytsx-RubbleR.git` (`post-checkout`, `install-to: dir->./`)

</details>
