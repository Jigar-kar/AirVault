import { useEffect, useState } from "react";
import { adminConfig } from "../services/adminConfig.js";

const url = adminConfig.apiBaseUrl + "/api/v1/health";

function FanDrawing() {
  return (
    <svg
      className="fan"
      aria-hidden="true"
      viewBox="-104 -104 208 208"
      fill="none"
      stroke="currentColor"
      strokeWidth=".8"
    >
      {[97, 87, 83, 76].map((r) => (
        <circle key={r} r={r} />
      ))}
      {Array.from({ length: 72 }, (_, i) => (
        <path
          key={i}
          transform={`rotate(${i * 5})`}
          d={i % 9 ? "M91 0h3" : "M91 0h11"}
        />
      ))}
      {Array.from({ length: 7 }, (_, i) => (
        <g key={i} transform={`rotate(${(360 * i) / 7})`}>
          <path
            fill={i === 6 ? "#766adc" : "#413e77"}
            d="M-9 -20C-24 -49 -13 -74 6 -79Q30 -79 47 -62C19 -60 20 -33 7 -20Z"
          />
          <path
            opacity=".55"
            d="M-5 -21C-15 -45 -6 -71 15 -78M-1 -21C-4 -41 2 -69 25 -75M3 -21C7 -36 10 -65 36 -70"
          />
        </g>
      ))}
      {[22, 18, 9, 5].map((r) => (
        <circle key={r} r={r} />
      ))}
    </svg>
  );
}

export default function Overview() {
  const [attempt, setAttempt] = useState(0);
  const [result, setResult] = useState(null);
  useEffect(() => {
    const controller = new AbortController();
    let cancelled = false;
    const timer = setTimeout(() => controller.abort(), 10000);
    async function check() {
      try {
        const response = await fetch(url, {
          signal: controller.signal,
          cache: "no-store",
          headers: { Accept: "application/json" },
        });
        if (!response.ok)
          throw new Error("The server returned HTTP " + response.status + ".");
        const data = await response.json();
        if (data?.status !== "ok")
          throw new Error("Unexpected health response.");
        if (!cancelled)
          setResult({
            ok: true,
            service:
              typeof data.service === "string" ? data.service : "AirVault API",
            time: new Date(),
          });
      } catch (error) {
        if (cancelled) return;
        const message = controller.signal.aborted
          ? "The server took longer than 10 seconds to respond."
          : error instanceof TypeError
            ? "Check your network and make sure the API is running."
            : error instanceof SyntaxError
              ? "The server did not return a valid health response."
              : error.message;
        setResult({ ok: false, message, time: new Date() });
      } finally {
        clearTimeout(timer);
      }
    }
    check();
    return () => {
      cancelled = true;
      clearTimeout(timer);
      controller.abort();
    };
  }, [attempt]);

  const state = !result ? "pending" : result.ok ? "online" : "offline";
  return (
    <section aria-labelledby="heading">
      <div className="title-panel">
        <FanDrawing />
        <h1 id="heading">Service status</h1>
        <p>AirVault API</p>
      </div>
      <div className="details">
        <div role="status" aria-atomic="true">
          <h2 className={state}>
            <svg
              aria-hidden="true"
              width="28"
              height="28"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              strokeWidth="2"
              strokeLinecap="round"
            >
              <circle cx="12" cy="12" r="10" />
              <path
                d={
                  !result
                    ? "M12 6v6l4 2"
                    : result.ok
                      ? "M7 12l3 3 7-7"
                      : "M12 7v6m0 4v.1"
                }
              />
            </svg>
            {!result
              ? "Checking connection"
              : result.ok
                ? "Connected"
                : "Not connected"}
          </h2>
          <p>
            {!result
              ? "Waiting for the server to respond."
              : result.ok
                ? result.service
                : result.message}
          </p>
        </div>
        <dl>
          <dt>Service address</dt>
          <dd>
            <code>{url}</code>
          </dd>
          <dt>Last check</dt>
          <dd>{result ? result.time.toLocaleTimeString() : "In progress"}</dd>
        </dl>
        <button
          disabled={!result}
          onClick={() => {
            setResult(null);
            setAttempt((n) => n + 1);
          }}
        >
          {!result
            ? "Checking..."
            : result.ok
              ? "Check connection"
              : "Try again"}
        </button>
      </div>
    </section>
  );
}
