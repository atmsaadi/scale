import { logger } from "../utils/logger.ts";

export class Env {
  static get GEMINI_API_KEY(): string {
    const key = Deno.env.get("GEMINI_API_KEY");
    if (!key) {
      logger.error("GEMINI_API_KEY is not defined in environment variables");
      throw new Error("Internal Server Error: Missing Configuration");
    }
    return key;
  }

  static get IS_DEBUG(): boolean {
    return Deno.env.get("DEBUG") === "true";
  }
}
