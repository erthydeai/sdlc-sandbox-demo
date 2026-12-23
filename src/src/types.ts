export type OrderStatus = "accepted";

export interface CreateOrderRequest {
  customerId: string;
  sku: string;
  quantity: number;
}

export interface Order {
  id: string;
  customerId: string;
  sku: string;
  quantity: number;
  status: OrderStatus;
  createdAt: string;
}

export interface HealthResponse {
  status: "ok";
  service: "order-intake";
}

export interface ErrorResponse {
  error: string;
}
