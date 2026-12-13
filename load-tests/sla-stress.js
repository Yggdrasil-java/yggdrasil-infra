import http from "k6/http";
import { check, sleep } from "k6";

export const options = {
  stages: [
    { duration: "30s", target: 25 },
    { duration: "1m", target: 100 },
    { duration: "1m", target: 200 },
    { duration: "30s", target: 0 },
  ],
  thresholds: {
    http_req_failed: ["rate<0.005"],
    http_req_duration: ["p(95)<250", "p(99)<1000"],
  },
};

const BASE_URL = __ENV.YGGDRASIL_URL || "http://localhost:8080";
const MANDATOR = __ENV.YGGDRASIL_MANDATOR || "banco-pix-demo";
const MODEL_KEY = __ENV.YGGDRASIL_MODEL_KEY || "pix.fraud";
const API_KEY = __ENV.YGGDRASIL_API_KEY || "";

export default function () {
  const isSuspicious = __ITER % 10 === 0;
  const payload = JSON.stringify({
    eventId: `k6-sla-${__VU}-${__ITER}-${Date.now()}`,
    facts: {
      amount: isSuspicious ? 7400.0 : 280.0,
      payer: { accountId: `acc-load-${__VU % 50}` },
      payee: { pixKey: isSuspicious ? "fraude@evil-bank.com" : "comercio@pix.br" },
      device: { country: isSuspicious ? "RU" : "BR", isNew: isSuspicious, ip: "198.51.100.42" },
    },
  });

  const headers = { "Content-Type": "application/json" };
  if (API_KEY) {
    headers["X-API-Key"] = API_KEY;
  }

  const res = http.post(
    `${BASE_URL}/api/v1/mandators/${MANDATOR}/evaluate/${MODEL_KEY}?recordEvent=true&traceLevel=MATCHED_ONLY`,
    payload,
    { headers }
  );

  check(res, {
    "status is 200": (r) => r.status === 200,
    "has decision": (r) => Boolean(r.json("decision")),
    "SLA header WITHIN_SLA": (r) => r.headers["X-Yggdrasil-Sla-Status"] === "WITHIN_SLA",
  });
  sleep(0.05);
}
