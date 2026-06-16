# 📱 Mobile Access Setup Guide

This guide explains how to access your Electronic Patient Record app from a mobile device on the same local network.

## Quick Setup

### 1. Find Your Machine's IP Address

Run this command to get your development machine's network IP:

```bash
make network-info
```

This will display something like:

```
Your machine's network IP: 192.168.1.10
```

### 2. Update Web Configuration

Edit `web/.env` and update the `API_BASE_URL` with your machine's IP:

```env
API_BASE_URL=http://192.168.1.10:8000/api/v1
```

Replace `192.168.1.10` with your actual machine IP from step 1.

### 3. Start Both Servers

Start the development servers with network binding:

```bash
make dev
```

### 4. Access from Mobile

On your mobile device (connected to the **same WiFi network**), open your browser and navigate to:

```
http://192.168.1.10:3000
```

Replace `192.168.1.10` with your actual machine IP.

## Troubleshooting

### Login Error: "An unexpected error occurred"

This error typically means the web app can't reach the API server. Check:

1. **API URL is correctly configured** - Verify `web/.env` has the right IP address
2. **Both servers are running** - Run `make dev` to start both API and web servers
3. **Firewall is not blocking** - Ensure ports 3000 and 8000 are accessible
4. **Same WiFi network** - Mobile device and dev machine must be on the same network

### CORS Errors

The API CORS settings in `api/app/core/config.py` already include your network IP. If you change your network IP, you may need to update the `BACKEND_CORS_ORIGINS` list.

### Can't Connect from Mobile

1. Verify your dev machine's firewall allows incoming connections on ports 3000 and 8000
2. Check that both devices are on the same WiFi network (not guest network)
3. Try pinging your dev machine from mobile to ensure network connectivity

## Network Access URLs

Once configured, you can access:

- **Web App**: `http://YOUR_IP:3000`
- **API**: `http://YOUR_IP:8000`
- **API Docs**: `http://YOUR_IP:8000/docs`

## Switching Back to Localhost

To switch back to localhost-only development:

1. Update `web/.env`:

   ```env
   API_BASE_URL=http://localhost:8000/api/v1
   ```

2. Restart servers:
   ```bash
   make dev
   ```

## Default Credentials

- **Email**: admin@epr.com
- **Password**: admin123

---

For more development commands, run:

```bash
make help
```
