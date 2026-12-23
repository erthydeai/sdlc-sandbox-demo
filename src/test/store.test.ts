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
});
