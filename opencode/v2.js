import { refresh } from "./refresh.js";

export default {
  id: "ai-agent-config.request-setup",
  async setup(ctx) {
    await ctx.session.hook("prompt", async () => refresh(ctx.location.directory));
  },
};
