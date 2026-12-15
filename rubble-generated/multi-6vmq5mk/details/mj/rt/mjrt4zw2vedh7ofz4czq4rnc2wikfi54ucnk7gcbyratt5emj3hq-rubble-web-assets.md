### Brick Details: `mjrt4zw-rubble-web-assets`

| Field | Value |
| --- | --- |
| ID | <code>mjrt4zw2vedh7ofz4czq4rnc2wikfi54ucnk7gcbyratt5emj3hq-rubble-web-assets</code> |
| Platform | <code>aarch64-linux (build&#58; aarch64-linux, inferred)</code> |
| Flags | <code>opaque</code> |
| Outputs (1) | <code>out</code> |
| Vars (4) | <code>lightningcss&#95;binding=lightningcss-linux-arm64-gnu/lightningcss.linux-arm64-gnu.node</code> · <code>lightningcss&#95;compat&#95;binding=lightningcss-linux-arm64-gnu/lightningcss.linux-arm64-gnu.node</code> · <code>rolldown&#95;binding&#95;platform=linux-arm64-gnu</code> · <code>wasm&#95;pack&#95;mode=no-install</code> |
| Actions (2) | <code>shell (1 line)</code>, <code>shell (85 lines)</code> |

<details>
<summary>Inputs (9)</summary>

**Inputs**
- `bootstrap -> evg2b3r-bootstrap-env` (`pre-checkout`)
- `76lao3b-wasm-pack-0.15.0` (`after: bootstrap`, `pre-build`)
- `tacnuuf-binaryen-117` (`after: bootstrap`, `pre-build`)
- `z3pc6g4-wasm-bindgen-cli-0.2.130` (`after: bootstrap`, `pre-build`)
- `7jeg5ym-nodejs` (`after: bootstrap`, `pre-build`)
- `bcbmxmx-rust-web-wasm-toolchain` (`after: bootstrap`, `pre-build`)
- `deps_cache -> cfv4sfw-rubble-deps-cache`
- `node_modules -> 6xbeurr-rubble-web-node-modules` (`install-to: ./rubble-web/ui/node_modules/`)
- `src -> linv6ve-RubbleR.git.partial` (`post-checkout`, `install-to: dir->./`)

</details>
