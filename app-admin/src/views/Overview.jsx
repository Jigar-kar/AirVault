import { useEffect, useState } from "react";

import { adminConfig } from "../services/adminConfig.js";

const apiHealthUrl = `${adminConfig.apiBaseUrl}/api/v1/health`;

export default function Overview() {
  const [attempt, setAttempt] = useState(0);
  const [status, setStatus] = useState("checking");

  useEffect(() => {
    const controller = new AbortController();

    async function checkHealth() {
      setStatus("checking");
      try {
        const response = await fetch(apiHealthUrl, {
          headers: { Accept: "application/json" },
          signal: controller.signal,
        });
        if (!response.ok) {
          throw new Error(`Health endpoint returned HTTP ${response.status}`);
        }
        setStatus("connected");
      } catch {
        if (controller.signal.aborted) return;
        setStatus("disconnected");
      }
    }

    void checkHealth();
    return () => controller.abort();
  }, [attempt]);

  const statusLabel =
    status === "checking"
      ? "Checking connection..."
      : status === "connected"
        ? "Connected"
        : "Not connected";

  return (
    <section
      aria-label="API connection status"
      className="w-full max-w-md border border-steel/10 border-t-2 border-t-safety bg-white p-8 shadow-sm sm:p-10"
    >
      <h1 className="font-display text-3xl leading-tight sm:text-4xl">
        Admin AirVault
      </h1>

      <div
        aria-live="polite"
        className="mt-8 flex items-center gap-3 border border-steel/10 bg-fog/50 px-4 py-4"
      >
        <span
          aria-hidden="true"
          className={`h-3 w-3 shrink-0 rounded-full ${
            status === "connected"
              ? "bg-emerald-600"
              : status === "checking"
                ? "animate-pulse bg-safety"
                : "bg-red-600"
          }`}
        />
        <span className="text-sm font-semibold">{statusLabel}</span>
      </div>

      <button
        className="mt-5 w-full bg-steel px-4 py-3 text-sm font-semibold text-white transition-colors hover:bg-steel/90 focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-safety disabled:cursor-wait disabled:opacity-60"
        disabled={status === "checking"}
        onClick={() => setAttempt((value) => value + 1)}
        type="button"
      >
        {status === "checking" ? "Checking..." : "Check connection"}
      </button>
    </section>
  );
}
