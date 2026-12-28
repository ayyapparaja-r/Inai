#!/usr/bin/env bash
# ==============================================================================
# Inai Matrimony Backend - AWS EC2 Startup Script
# Default .env location: /home/ec2-user/env/wedding (directory or file)
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_NAME="inai-matrimony-backend"
PID_FILE="${SCRIPT_DIR}/${APP_NAME}.pid"
LOG_FILE="${SCRIPT_DIR}/${APP_NAME}.log"

# 1. Resolve external .env file (supports both /home/ec2-user/env/wedding/.env and /home/ec2-user/env/wedding)
ENV_INPUT="${ENV_FILE_PATH:-/home/ec2-user/env/wedding}"
if [ -d "$ENV_INPUT" ]; then
    ENV_FILE="${ENV_INPUT}/.env"
else
    ENV_FILE="$ENV_INPUT"
fi

if [ ! -f "$ENV_FILE" ]; then
    echo "[ERROR] .env file not found at: $ENV_FILE"
    echo "        Checked ENV_FILE_PATH=${ENV_INPUT}"
    exit 1
fi

# 2. Locate executable JAR
JAR_FILE="${JAR_PATH:-}"
if [ -z "$JAR_FILE" ]; then
    if [ -f "${SCRIPT_DIR}/inai-matrimony-backend-1.0.0.jar" ]; then
        JAR_FILE="${SCRIPT_DIR}/inai-matrimony-backend-1.0.0.jar"
    elif [ -f "${SCRIPT_DIR}/inai-matrimony-backend.jar" ]; then
        JAR_FILE="${SCRIPT_DIR}/inai-matrimony-backend.jar"
    else
        JAR_FILE="$(find "$SCRIPT_DIR" -maxdepth 2 -name "inai-matrimony-backend*.jar" ! -name "*-plain.jar" | head -n 1 || true)"
    fi
fi

if [ -z "$JAR_FILE" ] || [ ! -f "$JAR_FILE" ]; then
    echo "[ERROR] Executable JAR not found in ${SCRIPT_DIR}"
    exit 1
fi

# 3. Verify Java 21+ is available
if ! command -v java >/dev/null 2>&1; then
    echo "[ERROR] Java is not installed. On Amazon Linux 2023 run: sudo dnf install -y java-21-amazon-corretto-headless"
    exit 1
fi

# 4. Load environment variables safely (tolerates CRLF line endings from Windows)
set -a
# shellcheck disable=SC1090
source <(sed 's/\r$//' "$ENV_FILE")
set +a

export ENV_FILE_PATH="$ENV_FILE"
export SERVER_PORT="${SERVER_PORT:-8090}"
export SPRING_PROFILES_ACTIVE="${SPRING_PROFILES_ACTIVE:-dev,mongo}"

# 5. Stop any previously running instance
if [ -f "$PID_FILE" ]; then
    OLD_PID="$(cat "$PID_FILE" 2>/dev/null || true)"
    if [ -n "$OLD_PID" ] && kill -0 "$OLD_PID" 2>/dev/null; then
        echo "[INFO] Stopping existing ${APP_NAME} (PID: ${OLD_PID})..."
        kill "$OLD_PID" || true
        for _ in $(seq 1 15); do
            if ! kill -0 "$OLD_PID" 2>/dev/null; then
                break
            fi
            sleep 1
        done
        if kill -0 "$OLD_PID" 2>/dev/null; then
            kill -9 "$OLD_PID" || true
        fi
    fi
    rm -f "$PID_FILE"
fi

# 6. Start Spring Boot service in background
JVM_OPTS="${JVM_OPTS:--Xms256m -Xmx768m}"
echo "[INFO] Starting ${APP_NAME}..."
echo "       JAR      : ${JAR_FILE}"
echo "       ENV File : ${ENV_FILE}"
echo "       Profiles : ${SPRING_PROFILES_ACTIVE}"
echo "       Port     : ${SERVER_PORT}"

nohup java ${JVM_OPTS} \
    -DENV_FILE_PATH="${ENV_FILE}" \
    -jar "${JAR_FILE}" \
    --server.port="${SERVER_PORT}" \
    --spring.profiles.active="${SPRING_PROFILES_ACTIVE}" \
    > "${LOG_FILE}" 2>&1 &

NEW_PID=$!
echo "${NEW_PID}" > "${PID_FILE}"

# 7. Wait for application readiness (up to 60s)
HEALTH_LOCAL="http://127.0.0.1:${SERVER_PORT}/api/v1/master-data?category=RELIGION"
echo -n "[INFO] Waiting for service on port ${SERVER_PORT}"
READY=0
for _ in $(seq 1 60); do
    if ! kill -0 "${NEW_PID}" 2>/dev/null; then
        echo ""
        echo "[ERROR] Process exited unexpectedly! Last 40 lines of ${LOG_FILE}:"
        tail -n 40 "${LOG_FILE}" || true
        exit 1
    fi
    if curl -fsS --max-time 2 "${HEALTH_LOCAL}" >/dev/null 2>&1; then
        READY=1
        break
    fi
    echo -n "."
    sleep 1
done
echo ""

# 8. Detect AWS EC2 Public IP (IMDSv2 -> checkip fallback -> local IP)
PUBLIC_IP=""
IMDS_TOKEN="$(curl -fsS --max-time 2 -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 60" 2>/dev/null || true)"
if [ -n "${IMDS_TOKEN}" ]; then
    PUBLIC_IP="$(curl -fsS --max-time 2 -H "X-aws-ec2-metadata-token: ${IMDS_TOKEN}" "http://169.254.169.254/latest/meta-data/public-ipv4" 2>/dev/null || true)"
fi
if [ -z "${PUBLIC_IP}" ]; then
    PUBLIC_IP="$(curl -fsS --max-time 3 "https://checkip.amazonaws.com" 2>/dev/null | tr -d '[:space:]' || true)"
fi
if [ -z "${PUBLIC_IP}" ]; then
    PUBLIC_IP="$(hostname -I 2>/dev/null | awk '{print $1}' || echo '127.0.0.1')"
fi

echo "=============================================================================="
if [ "${READY}" -eq 1 ]; then
    echo "  INAI MATRIMONY BACKEND IS RUNNING (PID: ${NEW_PID})"
else
    echo "  INAI MATRIMONY BACKEND STARTED (PID: ${NEW_PID}) — STILL WARMING UP"
fi
echo "=============================================================================="
echo "  Public API Base URL : http://${PUBLIC_IP}:${SERVER_PORT}"
echo "  Health / MasterData : http://${PUBLIC_IP}:${SERVER_PORT}/api/v1/master-data?category=RELIGION"
echo "  WebSocket (STOMP)   : ws://${PUBLIC_IP}:${SERVER_PORT}/ws/chat"
echo "  Local URL           : http://127.0.0.1:${SERVER_PORT}"
echo "  Active Profiles     : ${SPRING_PROFILES_ACTIVE}"
echo "  Log File            : ${LOG_FILE}"
echo "=============================================================================="
echo "  Note: Ensure AWS Security Group allows Inbound TCP port ${SERVER_PORT}."
echo "  View logs: tail -f ${LOG_FILE}"
echo "=============================================================================="
