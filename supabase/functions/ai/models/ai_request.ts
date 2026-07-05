export interface AIRequest {
  message: string;
  conversationId?: string;
  language?: string;
  userId?: string;
  merchantId?: string;
  metadata?: Record<string, any>;
}

export function validateAIRequest(body: any): AIRequest {
  if (!body || typeof body.message !== "string" || body.message.trim() === "") {
    throw new Error("Invalid request: 'message' is required and must be a string");
  }

  return {
    message: body.message,
    conversationId: body.conversationId,
    language: body.language || "fr",
    userId: body.userId,
    merchantId: body.merchantId,
    metadata: body.metadata,
  };
}
