### Brick Details: `pdwryba-rubble-web-assets`

| Field | Value |
| --- | --- |
| ID | <code>pdwrybampuw7zfe5prstlgkcdrq54ztczrfz5wooxye4ta4dtfwa-rubble-web-assets</code> |
| Platform | <code>aarch64-linux (build&#58; aarch64-linux, inferred)</code> |
| Flags | <code>opaque</code> |
| Outputs (1) | <code>out</code> |
| Vars (4) | <code>lightningcss&#95;binding=lightningcss-linux-arm64-gnu/lightningcss.linux-arm64-gnu.node</code> · <code>lightningcss&#95;compat&#95;binding=lightningcss-linux-arm64-gnu/lightningcss.linux-arm64-gnu.node</code> · <code>rolldown&#95;binding&#95;platform=linux-arm64-gnu</code> · <code>wasm&#95;pack&#95;mode=no-install</code> |
| Actions (2) | <code>shell (1 line)</code>, <code>shell (85 lines)</code> |

<details>
<summary>Inputs (10)</summary>

**Inputs**
- `bootstrap -> zt7f3pe-stdenv` (`pre-checkout`)
- `76lao3b-wasm-pack-0.15.0` (`after: bootstrap`, `pre-build`)
- `tacnuuf-binaryen-117` (`after: bootstrap`, `pre-build`)
- `5dr6fgf-perl` (`after: bootstrap`, `pre-build`)
- `73fxhnb-wasm-bindgen-cli-0.2.130` (`after: bootstrap`, `pre-build`)
- `fz4mlhd-nodejs` (`after: bootstrap`, `pre-build`)
- `yuojtx4-rust-web-wasm-toolchain` (`after: bootstrap`, `pre-build`)
- `src -> 7iprwj7-RubbleR.git.partial` (`post-checkout`, `install-to: dir->./`)
- `deps_cache -> 7k4t7tw-rubble-deps-cache`
- `node_modules -> 7shzcrq-rubble-web-node-modules` (`install-to: ./rubble-web/ui/node_modules/`)

</details>
