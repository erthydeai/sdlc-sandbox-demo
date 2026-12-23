import assert from "node:assert/strict";
import { after, before, describe, it } from "node:test";
import type { Server } from "node:http";
import { createApp } from "../src/app.js";
import { OrderStore } from "../src/store.js";
import type { Order } from "../src/types.js";

describe("Order Intake HTTP API", () => {
  const store = new OrderStore();
  let server: Server;
  let baseUrl = "";

  before(async () => {
    server = createApp(store);
    await new Promise<void>((resolve) => {
      server.listen(0, "127.0.0.1", () => resolve());
    });
    const address = server.address();
    if (!address || typeof address === "string") {
      throw new Error("Failed to bind test server");
    }
    baseUrl = `http://127.0.0.1:${address.port}`;
  });

  after(async () => {
    await new Promise<void>((resolve, reject) => {
      server.close((error) => (error ? reject(error) : resolve()));
    });
  });

  it("GET /health returns ok", async () => {
    const response = await fetch(`${baseUrl}/health`);
    assert.equal(response.status, 200);
    assert.deepEqual(await response.json(), { status: "ok", service: "order-intake" });
  });

  it("GET /orders lists and filters orders newest-first", async () => {
    store.clear();
    let response = await fetch(`${baseUrl}/orders`);
    assert.equal(response.status, 200);
    assert.deepEqual(await response.json(), { orders: [], count: 0 });

    const oldest = store.create({ customerId: "cust-1", sku: "A", quantity: 1 });
    const newest = store.create({ customerId: "cust-2", sku: "B", quantity: 1 });
    const middle = store.create({ customerId: "cust-1", sku: "C", quantity: 1 });
    oldest.createdAt = "2024-01-01T00:00:00.000Z";
    newest.createdAt = "2024-01-03T00:00:00.000Z";
    middle.createdAt = "2024-01-02T00:00:00.000Z";

    response = await fetch(`${baseUrl}/orders`);
    assert.equal(response.status, 200);
    assert.deepEqual(await response.json(), { orders: [newest, middle, oldest], count: 3 });

    response = await fetch(`${baseUrl}/orders?customerId=cust-1`);
    assert.equal(response.status, 200);
    assert.deepEqual(await response.json(), { orders: [middle, oldest], count: 2 });

    for (const customerId of ["missing", "cust", "%20cust-1%20"]) {
      response = await fetch(`${baseUrl}/orders?customerId=${customerId}`);
      assert.equal(response.status, 200);
      assert.deepEqual(await response.json(), { orders: [], count: 0 });
    }
  });

  it("GET /orders rejects blank customerId", async () => {
    for (const customerId of ["", "%20%20", "%09"]) {
      const response = await fetch(`${baseUrl}/orders?customerId=${customerId}`);
      assert.equal(response.status, 400);
      const body = (await response.json()) as { error: string };
      assert.ok(body.error);
    }
  });

  it("POST /orders creates an order and GET retrieves it", async () => {
    const createResponse = await fetch(`${baseUrl}/orders`, {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: JSON.stringify({
        customerId: "cust-42",
        sku: "WIDGET-01",
        quantity: 2,
      }),
    });
    assert.equal(createResponse.status, 201);
    const created = (await createResponse.json()) as Order;
    assert.equal(created.customerId, "cust-42");
    assert.equal(created.sku, "WIDGET-01");
    assert.equal(created.quantity, 2);
    assert.equal(created.status, "accepted");

    const getResponse = await fetch(`${baseUrl}/orders/${created.id}`);
    assert.equal(getResponse.status, 200);
    assert.deepEqual(await getResponse.json(), created);
  });

  it("POST /orders rejects invalid bodies", async () => {
    const response = await fetch(`${baseUrl}/orders`, {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: JSON.stringify({ customerId: "", sku: "X", quantity: 0 }),
    });
    assert.equal(response.status, 400);
    const body = (await response.json()) as { error: string };
    assert.ok(body.error);
  });

  it("GET /orders/:id returns 404 for unknown ids", async () => {
    const response = await fetch(`${baseUrl}/orders/00000000-0000-4000-8000-000000000000`);
    assert.equal(response.status, 404);
  });
});
