/**
 * @marcfargas/pi-test-harness 0.6.1 imports `getModel` from the root of
 * @earendil-works/pi-ai, but pi-ai 1.x moved it to "@earendil-works/pi-ai/compat".
 * vitest.config.ts resolves the harness's root import to this module, which
 * re-exports the real package and adds the compat export back.
 */
export * from "../../node_modules/@earendil-works/pi-ai/dist/index.js";
export { getModel } from "@earendil-works/pi-ai/compat";
