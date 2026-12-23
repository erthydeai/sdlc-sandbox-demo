import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { parseCreateOrderBody } from "../src/validate.js";

describe("parseCreateOrderBody", () => {
  it("accepts a valid payload", () => {
    const result = parseCreateOrderBody({
      customerId: "cust-1",
      sku: "WIDGET-01",
      quantity: 2,
    });
    assert.deepEqual(result, {
      customerId: "cust-1",
      sku: "WIDGET-01",
      quantity: 2,
    });
  });

  it("rejects missing fields", () => {
    const result = parseCreateOrderBody({ customerId: "cust-1" });
    assert.equal(typeof result, "string");
  });

  it("rejects non-integer quantity", () => {
    const result = parseCreateOrderBody({
      customerId: "cust-1",
      sku: "WIDGET-01",
      quantity: 1.5,
    });
    assert.match(String(result), /quantity/i);
  });

  it("rejects unexpected fields", () => {
    const result = parseCreateOrderBody({
      customerId: "cust-1",
      sku: "WIDGET-01",
      quantity: 1,
      extra: true,
    });
    assert.match(String(result), /Unexpected fields/);
  });
});
