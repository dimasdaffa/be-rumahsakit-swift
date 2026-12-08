import http from 'k6/http';
import { check, sleep } from 'k6';
import { Counter } from 'k6/metrics';

const node1Hits = new Counter('hits_vm1_primary');
const node2Hits = new Counter('hits_vm2_secondary');

export const options = {
  stages: [
    { duration: '10s', target: 40 },  // Beban RS Tipe B (normal peak)
    { duration: '20s', target: 100 }, // Lonjakan pagi pendaftaran poli
    { duration: '20s', target: 150 }, // Stress test puncak (RS rujukan besar)
    { duration: '10s', target: 0 },   // Ramp-down
  ],
  thresholds: {
    http_req_failed: ['rate<0.01'],   // Error tetap di bawah 1%
    http_req_duration: ['p(95)<500'], // Toleransi latensi p95 di bawah 500ms saat puncak
  },
};

export default function () {
  const res = http.get('http://70.153.141.112:8081/health');

  check(res, {
    'status is 200': (r) => r.status === 200,
    'status healthy': (r) => r.json('status') === 'healthy',
  });

  const node = res.json('node');
  if (node === 'vapor-node-1-azure') {
    node1Hits.add(1);
  } else if (node === 'vapor-node-2-azure') {
    node2Hits.add(1);
  }

  sleep(0.2);
}