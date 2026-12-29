import { refresh } from "./refresh.js";

export const SharedSetup = async ({ directory }) => ({
  "chat.message": async () => refresh(directory),
});
