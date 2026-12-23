import { createServer, type IncomingMessage, type Server, type ServerResponse } from "node:http";
import type { OrderStore } from "./store.js";
import type { ErrorResponse, HealthResponse, Order, OrderListResponse } from "./types.js";
import { parseCreateOrderBody } from "./validate.js";

async function readJson(req: IncomingMessage): Promise<unknown> {
  const chunks: Buffer[] = [];
  for await (const chunk of req) {
    chunks.push(typeof chunk === "string" ? Buffer.from(chunk) : chunk);
  }
  const raw = Buffer.concat(chunks).toString("utf8").trim();
  if (!raw) {
    return {};
  }
  return JSON.parse(raw) as unknown;
}

function sendJson(res: ServerResponse, status: number, body: unknown): void {
  const payload = JSON.stringify(body);
  res.writeHead(status, {
    "content-type": "application/json; charset=utf-8",
    "content-length": Buffer.byteLength(payload),
  });
  res.end(payload);
}

function sendError(res: ServerResponse, status: number, error: string): void {
  const body: ErrorResponse = { error };
  sendJson(res, status, body);
}

function matchOrderId(pathname: string): string | undefined {
  const match = /^\/orders\/([^/]+)$/.exec(pathname);
  return match?.[1];
}

export function createApp(store: OrderStore): Server {
  return createServer(async (req, res) => {
    try {
      const method = req.method ?? "GET";
      const host = req.headers.host ?? "localhost";
      const url = new URL(req.url ?? "/", `http://${host}`);
      const { pathname } = url;

      if (method === "GET" && pathname === "/health") {
        const body: HealthResponse = { status: "ok", service: "order-intake" };
        sendJson(res, 200, body);
        return;
      }

      if (method === "GET" && pathname === "/orders") {
        const customerId = url.searchParams.get("customerId");
        if (customerId !== null && customerId.trim().length === 0) {
          sendError(res, 400, "customerId must not be blank");
          return;
        }
        const orders = store.list(customerId ?? undefined);
        const body: OrderListResponse = { orders, count: orders.length };
        sendJson(res, 200, body);
        return;
      }

      if (method === "POST" && pathname === "/orders") {
        let parsed: unknown;
        try {
          parsed = await readJson(req);
        } catch {
          sendError(res, 400, "Invalid JSON body");
          return;
        }

        const result = parseCreateOrderBody(parsed);
        if (typeof result === "string") {
          sendError(res, 400, result);
          return;
        }

        const order: Order = store.create(result);
        sendJson(res, 201, order);
        return;
      }

      const orderId = matchOrderId(pathname);
      if (method === "GET" && orderId) {
        const order = store.get(orderId);
        if (!order) {
          sendError(res, 404, "Order not found");
          return;
        }
        sendJson(res, 200, order);
        return;
      }

      sendError(res, 404, "Not found");
    } catch (error) {
      const message = error instanceof Error ? error.message : "Unexpected error";
      sendError(res, 500, message);
    }
  });
}
