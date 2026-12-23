import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { OrderStore } from "../src/store.js";

describe("OrderStore", () => {
  it("creates and retrieves an order", () => {
    const store = new OrderStore();
    const created = store.create({
      customerId: "cust-9",
      sku: "GADGET-02",
      quantity: 3,
    });

    assert.equal(created.status, "accepted");
    assert.ok(created.id);
    assert.ok(created.createdAt);

    const fetched = store.get(created.id);
    assert.deepEqual(fetched, created);
  });

  it("returns undefined for unknown ids", () => {
    const store = new OrderStore();
    assert.equal(store.get("missing"), undefined);
  });

  it("lists orders newest-first and filters by exact customerId", () => {
    const store = new OrderStore();
    assert.deepEqual(store.list(), []);
    assert.deepEqual(store.list("missing"), []);

    const oldest = store.create({ customerId: "cust-1", sku: "A", quantity: 1 });
    const newest = store.create({ customerId: "cust-2", sku: "B", quantity: 1 });
    const middle = store.create({ customerId: "cust-1", sku: "C", quantity: 1 });
    oldest.createdAt = "2024-01-01T00:00:00.000Z";
    newest.createdAt = "2024-01-03T00:00:00.000Z";
    middle.createdAt = "2024-01-02T00:00:00.000Z";

    assert.deepEqual(store.list(), [newest, middle, oldest]);
    assert.deepEqual(store.list("cust-1"), [middle, oldest]);
    assert.deepEqual(store.list("cust"), []);
    assert.deepEqual(store.list(" cust-1 "), []);
  });
});
