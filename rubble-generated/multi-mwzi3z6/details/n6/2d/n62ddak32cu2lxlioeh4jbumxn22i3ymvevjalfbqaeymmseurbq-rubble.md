### Brick Details: `n62ddak-rubble`

| Field | Value |
| --- | --- |
| ID | <code>n62ddak32cu2lxlioeh4jbumxn22i3ymvevjalfbqaeymmseurbq-rubble</code> |
| Platform | <code>x86&#95;64-linux (build&#58; x86&#95;64-linux, inferred)</code> |
| Flags | <code>opaque</code>, <code>runtime (/var/lib/rubble)</code> |
| Outputs (7) | <code>out</code>, <code>bin</code>, <code>docs</code>, <code>inventory</code>, <code>lib</code>, <code>scripts</code>, <code>web</code> |
| Env | <code>BUILD&#95;TYPE=release</code> · impure: <code>RUST&#95;LOG</code> |
| Actions (2) | <code>shell (2 lines)</code>, <code>shell (298 lines)</code> |

<details>
<summary>Inputs (10)</summary>

**Inputs**
- `rubble_patchelf -> hdqxqr4-patchelf`
- `bootstrap -> puuet3y-bootstrap-env` (`transitive`, `pre-checkout`)
- `k2so56x-git-lfs-3.8.1` (`after: bootstrap`, `pre-checkout`)
- `glibc_support -> uddv6kr-glibc-runtime-support` (`transitive`)
- `rubble_elf_runtime -> jxadt2s-rubble-elf-runtime` (`transitive`)
- `drectuk-rust-toolchain` (`after: bootstrap`, `pre-build`)
- `deps_cache -> f44bfsi-rubble-deps-cache`
- `web_assets -> xkx6d7l-rubble-web-assets`
- `bun -> sxxjl7w-bun-1.4.3` (`transitive`)
- `src -> p52rhvz-RubbleR.git` (`post-checkout`, `install-to: dir->./`)

</details>
