import http from "k6/http";
import { check } from "k6";

export const options = {
  vus: 5,
  duration: "30s",
  thresholds: {
    http_req_failed: ["rate<0.01"],
    http_req_duration: ["p(95)<250", "p(99)<1000"],
  },
};

const BASE_URL = __ENV.YGGDRASIL_URL || "http://localhost:8080";
const MANDATOR = __ENV.YGGDRASIL_MANDATOR || "banco-pix-demo";
const MODEL_KEY = __ENV.YGGDRASIL_MODEL_KEY || "pix.fraud";
const API_KEY = __ENV.YGGDRASIL_API_KEY || "";

export default function () {
  const payload = JSON.stringify({
    eventId: `k6-smoke-${__VU}-${__ITER}-${Date.now()}`,
    facts: {
      amount: 145.5,
      payer: { accountId: `acc-k6-${__VU}` },
      payee: { pixKey: "padaria@pix.br" },
      device: { country: "BR", isNew: false, ip: "177.22.14.8" },
    },
  });

  const headers = { "Content-Type": "application/json" };
  if (API_KEY) {
    headers["X-API-Key"] = API_KEY;
  }

  const res = http.post(
    `${BASE_URL}/api/v1/mandators/${MANDATOR}/evaluate/${MODEL_KEY}?recordEvent=false&traceLevel=NONE`,
    payload,
    { headers }
  );

  check(res, {
    "status is 200": (r) => r.status === 200,
    "within 1s SLA header": (r) => r.headers["X-Yggdrasil-Sla-Status"] === "WITHIN_SLA",
  });
}
