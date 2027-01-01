import http from 'k6/http';
import { check, sleep } from 'k6';
import { Counter } from 'k6/metrics';

// Target base URL is supplied via -e BASE_URL=http://<host>:8081 to avoid committing raw VPS IPs.
const BASE_URL = (__ENV.BASE_URL || 'http://127.0.0.1:8081').replace(/\/+$/, '');

const vm1Hits = new Counter('hits_vm1_primary');
const vm2Hits = new Counter('hits_vm2_secondary');
const macBackupHits = new Counter('hits_mac_backup');

export const options = {
  stages: [
    { duration: '10s', target: 40 },
    { duration: '20s', target: 80 },
    { duration: '25s', target: 100 },
    { duration: '10s', target: 0 },
  ],
  thresholds: {
    http_req_failed: ['rate<0.02'],
    http_req_duration: ['p(95)<2000'],
  },
};

export default function () {
  const res = http.get(`${BASE_URL}/health`, { timeout: '8s' });

  const ok = check(res, {
    'status is 200': (r) => r.status === 200,
    'status healthy': (r) => r.status === 200 && r.json('status') === 'healthy',
  });

  if (ok) {
    const node = res.json('node');
    if (node === 'vapor-node-1-azure') {
      vm1Hits.add(1);
    } else if (node === 'vapor-node-2-azure') {
      vm2Hits.add(1);
    } else if (node === 'vapor-node-3-mac-local') {
      macBackupHits.add(1);
    }
  }

  sleep(0.2);
}
