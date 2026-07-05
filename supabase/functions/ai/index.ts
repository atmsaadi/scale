import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { logger } from "./utils/logger.ts";
import { validateAIRequest } from "./models/ai_request.ts";
import { createErrorResponse, createSuccessResponse } from "./models/ai_response.ts";
import { chatHandler } from "./handlers/chat_handler.ts";

/**
 * Entry point for the AI Edge Function
 */
serve(async (req: Request) => {
  // Handle CORS
  if (req.method === "OPTIONS") {
    return new Response("ok", {
      headers: {
        "Access-Control-Allow-Origin": "*",
        "Access-Control-Allow-Methods": "POST",
        "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
      },
    });
  }

  try {
    // 1. Validation de la requête
    if (req.method !== "POST") {
      return createErrorResponse("Method Not Allowed", 405);
    }

    const body = await req.json();
    const aiRequest = validateAIRequest(body);

    // 2. Traitement par le Handler
    const result = await chatHandler.handle(aiRequest);

    // 3. Réponse standardisée
    return createSuccessResponse(result);

  } catch (error: any) {
    logger.error("Function index failed", { error: error.message });

    const status = error.message.includes("Invalid request") ? 400 : 500;
    return createErrorResponse(error.message, status);
  }
});
