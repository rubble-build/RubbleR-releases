### Brick Details: `atjffgb-rubble`

| Field | Value |
| --- | --- |
| ID | <code>atjffgbk7lr3g6p4d4jfctx2obfyunvs2vymrm6tg7t7k3dzejfa-rubble</code> |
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
- `bun -> sxxjl7w-bun-1.4.3` (`transitive`)
- `web_assets -> ifikv74-rubble-web-assets`
- `src -> 3o5pslf-RubbleR.git` (`post-checkout`, `install-to: dir->./`)

</details>
