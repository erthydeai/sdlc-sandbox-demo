import { createApp } from "./app.js";
import { OrderStore } from "./store.js";

const port = Number.parseInt(process.env.PORT ?? "3000", 10);
const store = new OrderStore();
const server = createApp(store);

server.listen(port, () => {
  console.log(`order-intake listening on :${port}`);
});
