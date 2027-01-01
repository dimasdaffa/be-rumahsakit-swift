import http from 'k6/http';
import { check, sleep } from 'k6';
import { Trend } from 'k6/metrics';

// Zero-LLM-cost benchmark exercising real MySQL-backed Vapor routes and the Nginx /api/ai/* sidecar.
const BASE_URL = (__ENV.BASE_URL || 'http://127.0.0.1:8081').replace(/\/+$/, '');
const TEST_EMAIL = __ENV.K6_TEST_EMAIL || 'k6.benchmark@hospitaly.test';
const TEST_PASSWORD = __ENV.K6_TEST_PASSWORD || 'K6BenchPass!2027';

const vaporDirectoryMs = new Trend('vapor_directory_ms', true);
const vaporAvailabilityMs = new Trend('vapor_availability_ms', true);
const aiHealthMs = new Trend('ai_health_ms', true);
const aiAuthGuardMs = new Trend('ai_auth_guard_ms', true);

const expect401 = http.expectedStatuses(401);

export const options = {
  stages: [
    { duration: '10s', target: 15 },
    { duration: '20s', target: 35 },
    { duration: '10s', target: 50 },
    { duration: '5s', target: 0 },
  ],
  thresholds: {
    http_req_failed: ['rate<0.01'],
    vapor_directory_ms: ['p(95)<1500'],
    ai_health_ms: ['p(95)<500'],
  },
};

function formatDate(date) {
  return date.toISOString().slice(0, 10);
}

export function setup() {
  const jsonHeaders = { 'Content-Type': 'application/json' };
  const loginBody = JSON.stringify({ email: TEST_EMAIL, password: TEST_PASSWORD });

  let loginRes = http.post(`${BASE_URL}/api/auth/login`, loginBody, { headers: jsonHeaders });
  if (loginRes.status !== 200) {
    const regBody = JSON.stringify({
      name: 'K6 Benchmark Patient',
      email: TEST_EMAIL,
      password: TEST_PASSWORD,
      role: 'patient',
    });
    http.post(`${BASE_URL}/api/auth/register`, regBody, { headers: jsonHeaders });
    loginRes = http.post(`${BASE_URL}/api/auth/login`, loginBody, { headers: jsonHeaders });
  }

  if (loginRes.status !== 200) {
    throw new Error(`k6 setup login failed with HTTP ${loginRes.status}: ${loginRes.body}`);
  }

  const token = loginRes.json('token');
  const authHeaders = { Authorization: `Bearer ${token}` };
  const dirRes = http.get(`${BASE_URL}/api/doctors/directory?page=1&limit=5`, { headers: authHeaders });
  if (dirRes.status !== 200) {
    throw new Error(`k6 setup doctor directory failed with HTTP ${dirRes.status}`);
  }

  const doctors = dirRes.json('doctors') || [];
  if (!doctors.length || !doctors[0].id) {
    throw new Error('k6 setup found no doctors in directory');
  }

  const from = new Date();
  const to = new Date(from.getTime() + 3 * 24 * 60 * 60 * 1000);

  return {
    token,
    doctorId: doctors[0].id,
    fromDate: formatDate(from),
    toDate: formatDate(to),
  };
}

export default function (data) {
  const authHeaders = { Authorization: `Bearer ${data.token}` };

  const dirRes = http.get(`${BASE_URL}/api/doctors/directory?page=1&limit=10`, { headers: authHeaders });
  vaporDirectoryMs.add(dirRes.timings.duration);
  check(dirRes, { 'directory 200': (r) => r.status === 200 });

  const availRes = http.get(
    `${BASE_URL}/api/doctors/${data.doctorId}/availability?from=${data.fromDate}&to=${data.toDate}`,
    { headers: authHeaders }
  );
  vaporAvailabilityMs.add(availRes.timings.duration);
  check(availRes, { 'availability 200': (r) => r.status === 200 });

  const aiHealthRes = http.get(`${BASE_URL}/api/ai/health`);
  aiHealthMs.add(aiHealthRes.timings.duration);
  check(aiHealthRes, {
    'ai health 200': (r) => r.status === 200 && r.json('service') === 'hospitaly-ai',
  });

  // Exercises Nginx /api/ai/* routing + FastAPI auth guard without spending LLM tokens or writing SQLite rows.
  const aiGuardRes = http.post(
    `${BASE_URL}/api/ai/triage`,
    JSON.stringify({ message: 'k6 auth guard probe' }),
    { headers: { 'Content-Type': 'application/json' }, responseCallback: expect401 }
  );
  aiAuthGuardMs.add(aiGuardRes.timings.duration);
  check(aiGuardRes, { 'ai triage guard 401': (r) => r.status === 401 });

  sleep(0.25);
}
