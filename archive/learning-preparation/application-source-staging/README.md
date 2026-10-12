# Order Processing Lab: frontend and Python API

First slice: create an order, keep its ID, and read its status.
Start with [Application Teacher](<Application Teacher.md>).

Requires Python 3.12 or newer. No third-party Python packages are needed.
From this folder in PowerShell:

```powershell
# Start a laptop-only preview. Python serves both the frontend files and the API.
python ./backend/app.py
```

Open http://127.0.0.1:8080 in your browser. Ctrl+C stops the server.
Use `python ./backend/app.py --port 18080` if port 8080 is already occupied.
If Python is not on PATH, use the full path to your Python executable.

```powershell
# Run HTTP-level tests, including invalid input and loss of records after restart.
python ./tests/test_api.py
```

| Method and route | Result |
| --- | --- |
| GET / | Frontend preview |
| GET /healthz | API process health and storage mode |
| POST /api/orders | Create a record from item and quantity; return HTTP 201 |
| GET /api/orders/{order_id} | Read the record; return HTTP 200 or HTTP 404 |

Storage is temporary Python memory. Status remains `created`; no worker processes these orders yet.
This is a local learning server, not a production HTTP deployment.
LocalStack integration, Dockerfiles, Compose, Kubernetes manifests and GitOps deployment are deferred to the hands-on lessons.
