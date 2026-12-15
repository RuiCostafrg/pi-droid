/**
 * Compatibility patch for @marcfargas/pi-test-harness with newer
 * @earendil-works/pi-agent-core releases.
 *
 * The harness calls `session.agent.setTools(tools)` which was removed in
 * pi-agent-core 0.66.0. The current API uses `agent.state.tools = tools`.
 *
 * This patch monkey-patches the Agent prototype to add a .setTools() shim
 * before any test session is created.
 */

import { Agent } from "@earendil-works/pi-agent-core";
import type { AgentTool } from "@earendil-works/pi-agent-core";

let patched = false;

export function patchAgentForHarness(): void {
  if (patched) return;

  // Add setTools() shim that delegates to state.tools assignment.
  // pi-coding-agent 1.x rebuilds `state.tools` from its registry before every
  // prompt, which would drop the harness's mocked tools. Keep substituting the
  // harness versions (matched by name) whenever the session reassigns them.
  if (!(Agent.prototype as any).setTools) {
    (Agent.prototype as any).setTools = function (tools: AgentTool[]) {
      const harnessTools = new Map(tools.map((tool) => [tool.name, tool]));
      const state = this.state;
      const accessor = Object.getOwnPropertyDescriptor(state, "tools");
      if (accessor?.get && accessor.set && !state.__harnessTools) {
        Object.defineProperty(state, "tools", {
          configurable: true,
          enumerable: true,
          get: accessor.get,
          set(next: AgentTool[]) {
            accessor.set!.call(state, next.map((tool) => state.__harnessTools.get(tool.name) ?? tool));
          },
        });
      }
      state.__harnessTools = harnessTools;
      state.tools = tools;
    };
  }

  // Add waitForIdle() shim if missing (also used by harness)
  if (!(Agent.prototype as any).waitForIdle) {
    (Agent.prototype as any).waitForIdle = async function () {
      // In 0.66.x the run promise resolves when idle — this is a no-op
    };
  }

  // pi-agent-core 1.x renamed the per-agent `streamFn` field to `streamFunction`.
  // The harness (0.6.1) still assigns `agent.streamFn = playbook`, which would
  // otherwise be ignored and leave every playbook unconsumed.
  if (!Object.getOwnPropertyDescriptor(Agent.prototype, "streamFn")) {
    Object.defineProperty(Agent.prototype, "streamFn", {
      configurable: true,
      get(this: { streamFunction: unknown }) {
        return this.streamFunction;
      },
      set(this: { streamFunction: unknown }, fn: unknown) {
        this.streamFunction = fn;
      },
    });
  }

  patched = true;
}
