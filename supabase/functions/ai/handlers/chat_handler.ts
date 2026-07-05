import { AIRequest } from "../models/ai_request.ts";
import { geminiService } from "../services/gemini_service.ts";
import { SYSTEM_PROMPT } from "../prompts/system_prompt.ts";
import { logger } from "../utils/logger.ts";

export class ChatHandler {
  /**
   * Gère une demande de chat entrante
   */
  async handle(request: AIRequest) {
    const startTime = Date.now();
    logger.info("Processing chat request", { conversationId: request.conversationId });

    try {
      // Pour l'instant, on fait un appel simple à Gemini.
      // Le ToolManager sera intégré ici lors des prochaines étapes.
      const aiResponseText = await geminiService.generateResponse(
        request.message,
        SYSTEM_PROMPT
      );

      const executionTime = Date.now() - startTime;

      logger.info("Chat request processed successfully", { executionTime });

      return {
        text: aiResponseText,
        executionTime,
        // Prochaines étapes: ajouter conversationId, tokensUsed, etc.
      };
    } catch (error) {
      logger.error("ChatHandler failed", error);
      throw error;
    }
  }
}

export const chatHandler = new ChatHandler();
