import react from "@vitejs/plugin-react";
import { defineConfig } from "vite";

function localHealthApi() {
  return {
    name: "local-health-api",
    configureServer(server) {
      server.middlewares.use((request, response, next) => {
        if (request.url?.split("?")[0] !== "/api/v1/health") {
          next();
          return;
        }

        response.setHeader("Access-Control-Allow-Origin", "*");
        response.setHeader("Access-Control-Allow-Methods", "GET, OPTIONS");
        response.setHeader("Access-Control-Allow-Headers", "Accept, Content-Type, Authorization");
        response.setHeader("Content-Type", "application/json; charset=utf-8");

        if (request.method === "OPTIONS") {
          response.statusCode = 204;
          response.end();
          return;
        }

        if (request.method !== "GET") {
          response.statusCode = 405;
          response.end(JSON.stringify({ status: "method_not_allowed" }));
          return;
        }

        response.statusCode = 200;
        response.end(JSON.stringify({ status: "ok", service: "air-vault-admin-dev" }));
      });
    },
  };
}

export default defineConfig({
  plugins: [react(), localHealthApi()],
  server: {
    host: "0.0.0.0",
    port: 5174,
    strictPort: true,
  },
});
