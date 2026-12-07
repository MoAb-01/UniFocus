import http from 'k6/http';
import { check, sleep } from 'k6';

export const options = {
  scenarios: {
    // 1. Ramp-up & Stress Test
    stress_peak: {
      executor: 'ramping-vus',
      startVUs: 0,
      stages: [
        { duration: '30s', target: 25 },   // Warm-up (deal with Render cold starts)
        { duration: '1m',  target: 100 },  // Standard load
        { duration: '2m',  target: 250 },  // Stress threshold
        { duration: '30s', target: 0 },    // Cooldown
      ],
      gracefulRampDown: '15s',
    },
  },
  thresholds: {
    // 95% of token requests must complete within 500ms
    http_req_duration: ['p(95)<500', 'p(99)<1000'],
    // Maximum 1% network or HTTP error rate
    http_req_failed: ['rate<0.01'],
  },
};

const BASE_URL = 'https://unifocus-jp5z.onrender.com';

export default function () {
  const roomId = `room_dev_${__VU % 15}`; // Simulates 15 active rooms
  const userId = `usr_${__VU}_${__ITER}`;
  const displayName = `Student_${__VU}`;

  const payload = JSON.stringify({
    roomId: roomId,
    userId: userId,
    displayName: displayName,
  });

  const params = {
    headers: {
      'Content-Type': 'application/json',
    },
    timeout: '5s',
  };

  const res = http.post(`${BASE_URL}/getLiveKitToken`, payload, params);

  check(res, {
    'status is 200': (r) => r.status === 200,
    'has valid token': (r) => {
      try {
        const body = JSON.parse(r.body);
        return body.token !== undefined && body.token.length > 30;
      } catch (e) {
        return false;
      }
    },
  });

  // Introduce real-world staggered client pacing (0.5s to 1.5s)
  sleep(0.5 + Math.random());
}

