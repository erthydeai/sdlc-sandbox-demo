import { randomUUID } from "node:crypto";
import type { CreateOrderRequest, Order } from "./types.js";

/** In-memory order store — sufficient for the sandbox demo and offline tests. */
export class OrderStore {
  private readonly orders = new Map<string, Order>();

  create(input: CreateOrderRequest): Order {
    const order: Order = {
      id: randomUUID(),
      customerId: input.customerId,
      sku: input.sku,
      quantity: input.quantity,
      status: "accepted",
      createdAt: new Date().toISOString(),
    };
    this.orders.set(order.id, order);
    return order;
  }

  get(id: string): Order | undefined {
    return this.orders.get(id);
  }

  list(customerId?: string): Order[] {
    return Array.from(this.orders.values())
      .filter((order) => customerId === undefined || order.customerId === customerId)
      .sort((a, b) => b.createdAt.localeCompare(a.createdAt));
  }

  clear(): void {
    this.orders.clear();
  }
}
