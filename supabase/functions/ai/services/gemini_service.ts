import { GoogleGenerativeAI, GenerativeModel } from "@google/genai";
import { Env } from "../config/env.ts";
import { logger } from "../utils/logger.ts";

export class GeminiService {
  private genAI: GoogleGenerativeAI;
  private model: GenerativeModel;

  constructor(modelName: string = "gemini-1.5-flash") {
    try {
      this.genAI = new GoogleGenerativeAI(Env.GEMINI_API_KEY);
      this.model = this.genAI.getGenerativeModel({ model: modelName });
      logger.info(`GeminiService initialized with model: ${modelName}`);
    } catch (error) {
      logger.error("Failed to initialize GeminiService", error);
      throw error;
    }
  }

  async generateResponse(prompt: string, systemInstruction?: string) {
    try {
      const chat = this.model.startChat({
        history: [],
        systemInstruction: systemInstruction ? { role: "system", parts: [{ text: systemInstruction }] } : undefined,
      });

      const result = await chat.sendMessage(prompt);
      const response = await result.response;
      return response.text();
    } catch (error) {
      logger.error("Gemini API call failed", error);
      throw new Error("Failed to communicate with AI provider");
    }
  }
}

export const geminiService = new GeminiService();
