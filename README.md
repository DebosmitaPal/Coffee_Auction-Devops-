# Coffee Auction (BeanAuction)

A full-stack real-time coffee auction marketplace with an automated **Terraform + Ansible + Nagios** DevOps pipeline.

## Tech Stack

- **Frontend (`frontend/`)**: React 19, Vite, Tailwind CSS, React Router, Axios, Socket.IO client
- **Backend (`backend/`)**: Node.js, Express 5, MongoDB (Mongoose), Socket.IO, JWT authentication
- **DevOps (`devops/`)**:
  - **Terraform**: Provisions an AWS EC2 (Ubuntu 24.04) instance, security group, and SSH key pair
  - **Ansible**: Role-based deployment (`common`, `backend`, `frontend`, `nginx`, `nagios`) with Ansible Vault secrets and Nginx reverse proxy
  - **Nagios**: Monitors API health (`/api/health`), auctions endpoint, Socket.IO, Nginx, Node.js process, CPU load, and disk usage

## Project Structure

```text
.
├── backend/                  # Express + Socket.IO REST & real-time API
│   ├── config/
│   ├── controllers/
│   ├── middleware/
│   ├── models/
│   ├── routes/
│   ├── socketHandlers/
│   ├── .env.example
│   └── server.js
├── frontend/                 # Vite + React SPA
│   ├── public/
│   └── src/
└── devops/                   # Infrastructure, deployment, and monitoring
    ├── terraform/
    ├── ansible/
    ├── nagios/
    ├── scripts/
    └── README.md
```

## Local Development

### 1. Backend

```sh
cd backend
cp .env.example .env
# Edit .env with your MongoDB URI and JWT secret
npm install
npx nodemon server.js
```

The API runs on `http://localhost:5000` (health check at `GET /api/health`).

### 2. Frontend

```sh
cd frontend
npm install
npm run dev
```

Vite starts the frontend dev server (by default `http://localhost:5173`) targeting `http://localhost:5000`.

## Production Deployment (AWS + Terraform + Ansible + Nagios)

See [devops/README.md](devops/README.md) for full provisioning, deployment, and monitoring instructions.
