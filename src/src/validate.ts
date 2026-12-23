import type { CreateOrderRequest } from "./types.js";

export function parseCreateOrderBody(body: unknown): CreateOrderRequest | string {
  if (body === null || typeof body !== "object" || Array.isArray(body)) {
    return "Request body must be a JSON object";
  }

  const record = body as Record<string, unknown>;
  const { customerId, sku, quantity } = record;

  if (typeof customerId !== "string" || customerId.trim().length === 0 || customerId.length > 64) {
    return "customerId must be a non-empty string up to 64 characters";
  }
  if (typeof sku !== "string" || sku.trim().length === 0 || sku.length > 64) {
    return "sku must be a non-empty string up to 64 characters";
  }
  if (typeof quantity !== "number" || !Number.isInteger(quantity) || quantity < 1 || quantity > 1000) {
    return "quantity must be an integer between 1 and 1000";
  }

  const unexpected = Object.keys(record).filter((key) => !["customerId", "sku", "quantity"].includes(key));
  if (unexpected.length > 0) {
    return `Unexpected fields: ${unexpected.join(", ")}`;
  }

  return { customerId: customerId.trim(), sku: sku.trim(), quantity };
}
