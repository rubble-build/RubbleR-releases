### Brick Details: `ifikv74-rubble-web-assets`

| Field | Value |
| --- | --- |
| ID | <code>ifikv74xubasicjgqzd5ksgl7fuahjs7tacd3xytvvszcdwitiia-rubble-web-assets</code> |
| Platform | <code>x86&#95;64-linux (build&#58; x86&#95;64-linux, inferred)</code> |
| Flags | <code>opaque</code> |
| Outputs (1) | <code>out</code> |
| Vars (4) | <code>lightningcss&#95;binding=lightningcss-linux-x64-gnu/lightningcss.linux-x64-gnu.node</code> · <code>lightningcss&#95;compat&#95;binding=lightningcss-linux-x64-gnu/lightningcss.linux-x64-gnu.node</code> · <code>rolldown&#95;binding&#95;platform=linux-x64-gnu</code> · <code>wasm&#95;pack&#95;mode=no-install</code> |
| Actions (2) | <code>shell (1 line)</code>, <code>shell (85 lines)</code> |

<details>
<summary>Inputs (9)</summary>

**Inputs**
- `bootstrap -> puuet3y-bootstrap-env` (`pre-checkout`)
- `jomf52m-wasm-pack-0.15.0` (`after: bootstrap`, `pre-build`)
- `xkpwht5-wasm-bindgen-cli-0.2.130` (`after: bootstrap`, `pre-build`)
- `ja26s6r-binaryen-117` (`after: bootstrap`, `pre-build`)
- `z45gnel-nodejs` (`after: bootstrap`, `pre-build`)
- `node_modules -> gj4ujst-rubble-web-node-modules` (`install-to: ./rubble-web/ui/node_modules/`)
- `ydv56u6-rust-web-wasm-toolchain` (`after: bootstrap`, `pre-build`)
- `deps_cache -> f44bfsi-rubble-deps-cache`
- `src -> juhb2yc-RubbleR.git.partial` (`post-checkout`, `install-to: dir->./`)

</details>
