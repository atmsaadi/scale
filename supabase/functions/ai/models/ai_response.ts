export interface AIResponse<T = any> {
  success: boolean;
  message: string;
  data?: T;
  error?: string;
  tokensUsed?: number;
  executionTime?: number;
}

export function createErrorResponse(error: string, status: number = 500): Response {
  const payload: AIResponse = {
    success: false,
    message: "An error occurred",
    error,
  };

  return new Response(JSON.stringify(payload), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

export function createSuccessResponse(data: any, message: string = "Success"): Response {
  const payload: AIResponse = {
    success: true,
    message,
    data,
  };

  return new Response(JSON.stringify(payload), {
    status: 200,
    headers: { "Content-Type": "application/json" },
  });
}
