# QueueForge

**A Durable, Reliable and Lightweight Job Queue for Node.js**

QueueForge is a persistent job queue system built with Node.js that provides reliable background job processing, automatic retries, job scheduling, worker management, and real-time monitoring through a web-based dashboard.

It is designed to handle asynchronous tasks efficiently while ensuring job durability, fault tolerance, and observability.

**Zero Runtime Dependencies:** QueueForge uses Node.js built-in modules, including `node:sqlite`, `node:http`, and `node:test`, without requiring external runtime packages.

---

## Dashboard Preview

QueueForge includes a web-based dashboard that provides a centralized interface for monitoring and managing background jobs.

The dashboard displays job execution statistics, processing states, and detailed job information, making it easier to monitor the queue and understand the system's activity.

### QueueForge Dashboard

![QueueForge Dashboard](screenshots/queueforge-dashboard.png)

### Dashboard Features

- **Job Statistics:** View the total number of queued, running, succeeded, dead, and cancelled jobs.
- **Real-Time Monitoring:** Refresh the dashboard to retrieve the latest job information.
- **Job Filtering:** Filter jobs based on their execution state.
- **Queue Filtering:** Search and filter jobs by queue name.
- **Correlation ID Search:** Find related jobs using correlation ID prefixes.
- **Job Details:** Inspect individual jobs and their execution information.
- **Execution Tracking:** Monitor job status and retry attempts.
- **Dark Interface:** A clean, dark-themed interface for monitoring queue activity.

---

## Key Features

QueueForge provides the following capabilities:

- **Persistent Job Storage:** Stores jobs in SQLite to preserve job information across restarts.
- **Job Scheduling:** Supports delayed job execution.
- **Automatic Retries:** Retries failed jobs using exponential backoff.
- **Dead-Letter Handling:** Moves permanently failed or exhausted jobs into a dead state.
- **Job Leases:** Uses leases to manage job ownership and recover work after worker failures.
- **Idempotent Enqueue:** Prevents duplicate job creation using idempotency keys.
- **Worker Runtime:** Processes background jobs with configurable concurrency.
- **HTTP REST API:** Provides endpoints for job submission, inspection, cancellation, retries, and remote worker operations.
- **Graceful Shutdown:** Handles SIGTERM and SIGINT while draining in-flight jobs.
- **Observability:** Provides job statistics and Prometheus-compatible metrics.
- **Correlation IDs:** Supports request and job tracing across API calls and logs.
- **Automated Testing:** Includes a test suite built with Node.js's native testing framework.

---

## Technology Stack

| Technology | Purpose |
|---|---|
| Node.js | Backend runtime |
| JavaScript (ES Modules) | Application logic |
| SQLite (`node:sqlite`) | Persistent job storage |
| HTML5 | Dashboard structure |
| CSS3 | Dashboard styling |
| JavaScript | Frontend functionality |
| Node.js HTTP | HTTP server and REST API |
| Node.js Test | Automated testing |
| Docker | Containerization |

**Requirements:** Node.js >= 22.13.

Note: Node.js may display an experimental warning for `node:sqlite`. This warning is expected and does not prevent the application from running.

---

## Project Structure

```text
QueueForge/
│
├── bin/
│   └── queueforge.js
│
├── public/
│   ├── index.html
│   ├── style.css
│   └── app.js
│
├── src/
│   ├── server.js
│   ├── queue.js
│   ├── worker.js
│   ├── auth.js
│   ├── db.js
│   └── handlers.js
│
├── test/
│
├── docs/
│   └── ARCHITECTURE.md
│
├── screenshots/
│   └── queueforge-dashboard.png
│
├── .env.example
├── .gitignore
├── Dockerfile
├── docker-compose.yml
├── package.json
└── README.md
```

---

## Getting Started

Follow these steps to run QueueForge locally.

### 1. Clone the Repository

```bash
git clone <your-repository-url>
cd QueueForge
```

### 2. Verify Node.js

Check your Node.js and npm versions:

```bash
node -v
npm -v
```

Ensure that Node.js is version 22.13 or newer.

### 3. Install Dependencies

QueueForge has zero runtime dependencies and uses Node.js built-in modules.

No additional runtime packages are required.

You can run:

```bash
npm install
```

### 4. Run Automated Tests

```bash
npm test
```

The project includes 73 automated tests covering its core functionality.

### 5. Start QueueForge

```bash
npm start
```

This starts:

- HTTP API server
- Web dashboard
- Demo background worker

By default, the application listens on:

```text
http://127.0.0.1:8080
```

### 6. Open the Dashboard

Open your browser and navigate to:

**http://localhost:8080**

You can now monitor jobs, view execution statistics, filter jobs, and inspect individual job details.

---

## Working with Jobs

QueueForge provides a command-line interface for submitting jobs and monitoring queue activity.

### Enqueue a Job

```bash
node bin/queueforge.js enqueue \
  --type echo \
  --payload '{"hello":"world"}'
```

### View Queue Statistics

```bash
node bin/queueforge.js stats
```

### Test Different Job Handlers

```bash
node bin/queueforge.js enqueue \
  --type sleep \
  --payload '{"ms":5000}'
```

You can also test retry behaviour using the demo `flaky` handler:

```bash
node bin/queueforge.js enqueue \
  --type flaky \
  --payload '{"succeedOnAttempt":2}'
```

Refresh the dashboard to observe the job execution states and retry attempts.

---

## HTTP API

QueueForge exposes a REST API under:

```text
/api/v1
```

### Authentication

Protected endpoints support Bearer Token authentication:

```http
Authorization: Bearer <key>
```

In development, an API key is not required by default. For production environments, configure `QF_API_KEYS`.

### API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| POST | `/api/v1/jobs` | Submit a new job |
| GET | `/api/v1/jobs` | Retrieve and filter jobs |
| GET | `/api/v1/jobs/:id` | Retrieve job details |
| GET | `/api/v1/jobs/:id/events` | Retrieve job events |
| POST | `/api/v1/jobs/:id/cancel` | Cancel a queued job |
| POST | `/api/v1/jobs/:id/retry` | Retry a dead or cancelled job |
| POST | `/api/v1/queues/:queue/claim` | Claim the next available job |
| POST | `/api/v1/jobs/:id/ack` | Acknowledge successful processing |
| POST | `/api/v1/jobs/:id/nack` | Report unsuccessful processing |
| POST | `/api/v1/jobs/:id/heartbeat` | Extend a job lease |
| GET | `/api/v1/stats` | Retrieve queue statistics |
| GET | `/api/v1/metrics` | Retrieve Prometheus metrics |
| GET | `/api/v1/healthz` | Health check |
| GET | `/api/v1/readyz` | Readiness check |

### Submit a Job Using cURL

```bash
curl -X POST http://localhost:8080/api/v1/jobs \
  -H "Authorization: Bearer $KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "type": "echo",
    "payload": {
      "message": "Hello QueueForge"
    },
    "idempotencyKey": "order-42"
  }'
```

### Supported Job Parameters

The job submission endpoint supports:

- `queue`
- `type`
- `payload`
- `priority`
- `delayMs`
- `maxAttempts`
- `correlationId`
- `idempotencyKey`

### Error Response Format

API errors follow a consistent JSON structure:

```json
{
  "error": {
    "code": "ERROR_CODE",
    "message": "Error description",
    "details": {},
    "correlationId": "request-id"
  }
}
```

Send an `X-Correlation-Id` header to propagate a custom correlation ID. The ID is echoed in the response and logs.

---

## Creating Custom Job Handlers

QueueForge supports custom handlers for application-specific background tasks.

Create a handler file:

**handlers.js**

```javascript
import { PermanentError } from './src/errors.js';

export default {
  'send-email': async (job, { signal, log }) => {

    if (!job.payload.to) {
      throw new PermanentError('Missing recipient');
    }

    // Implement your email sending logic here.
    // Honour the AbortSignal for cancellation and timeouts.
    // Ensure the operation is idempotent.

    return { sent: true };
  },
};
```

Start a worker with custom handlers:

```bash
node bin/queueforge.js worker \
  --handlers ./handlers.js \
  --queue default \
  --concurrency 8
```

---

## Configuration

QueueForge supports environment-based configuration.

Configuration examples are available in:

```text
.env.example
```

For production environments, configure the required API keys and other deployment settings before starting the application.

Invalid configuration values fail fast during startup.

---

## Docker Deployment

QueueForge supports Docker-based deployment.

### 1. Configure Environment Variables

```bash
cp .env.example .env
```

Configure `QF_API_KEYS` and other required settings in the `.env` file.

### 2. Build and Start Containers

```bash
docker compose up --build
```

### 3. Access the Dashboard

```text
http://localhost:8080
```

To stop the containers:

```bash
docker compose down
```

Note: The Docker configuration is included in the repository. The original authoring environment did not have Docker available for building the image; CI is configured to build the image.

---

## Operations and Monitoring

QueueForge includes operational features designed to support reliable background processing.

### Graceful Shutdown

On SIGTERM or SIGINT, QueueForge:

- Stops claiming new jobs.
- Drains in-flight jobs.
- Enforces a maximum shutdown period of 15 seconds.
- Closes the database connection.

### Database Backup

Back up the SQLite database using:

```bash
sqlite3 queueforge.db ".backup backup.db"
```

Avoid copying the database file directly while the application is running.

### Remove Old Completed Jobs

Use the purge command to delete old finished jobs:

```bash
node bin/queueforge.js purge --older-than-hours 24
```

This command can also be scheduled through cron.

### Prometheus Monitoring

QueueForge exposes metrics through:

```text
http://localhost:8080/api/v1/metrics
```

Useful metrics include:

- `queueforge_oldest_runnable_age_ms`
- Job state metrics, including `state="dead"`

These metrics can be used to monitor queue health and configure alerts.

---

## Limitations

- **Single-host architecture:** QueueForge uses SQLite and is designed for single-host deployments.
- **Database scalability:** Large-scale distributed deployments may require a different database architecture.
- **Node.js requirement:** Requires Node.js 22.13 or newer because it uses the built-in SQLite module.

For architecture details, delivery guarantees, security considerations, and the potential migration path to PostgreSQL, see:

`docs/ARCHITECTURE.md`

---

## Testing

Run the complete automated test suite:

```bash
npm test
```

QueueForge includes 73 tests covering its core queue functionality and reliability mechanisms.

---

## Future Improvements

Potential areas for further development include:

- Advanced dashboard analytics and visualizations.
- More detailed job execution history.
- Enhanced monitoring and alerting.
- Distributed processing support.
- PostgreSQL integration for larger deployments.
- Additional worker management capabilities.

---

## License

See the repository for license information.

---

**QueueForge – Reliable Background Job Processing Made Simple.**
## Testing & Coverage

Run the full suite with Node's built-in test runner and coverage:

```bash
node --test --experimental-test-coverage "test/*.test.js"
```

- **Tests:** 73/73 passing (15 suites, ~1.6s)
- **Overall Coverage:** **98.87% line** | **94.45% branch** | **97.64% function**
- **100% Line Coverage:** `queue.js`, `server.js`, `auth.js`, `ratelimit.js`, `state.js`, `config.js`, `errors.js`, `logger.js`

### Test Output
![QueueForge Test Coverage](screenshots/test-coverage.png)
