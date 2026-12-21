#!/usr/bin/env bash
set -uo pipefail

ENV_FILE="${ENV_FILE:-01_Phase1_OWASP_crAPI/04_Postman_Collection/N5.2_crAPI_Local.postman_environment.json}"
USER_PASS="${USER_PASS:-TestPass123!}"
TARGET_URL="${TARGET_URL:-https://host.docker.internal:8443}"
RUN_ZAP="${1:-}"

COL_DIR="01_Phase1_OWASP_crAPI/04_Postman_Collection"
TODAY="$(date +%Y-%m-%d)"
REPORT_DIR="01_Phase1_OWASP_crAPI/06_Evidence_Masked/reports/${TODAY}"
ZAP_DIR="$(pwd)/01_Phase1_OWASP_crAPI/05_ZAP_Scanning"
TEMP_ENV="${COL_DIR}/.runtime_env.tmp.json"

if [ ! -f "$ENV_FILE" ]; then
  echo "ERROR: Khong tim thay file environment: ${ENV_FILE}" >&2
  exit 1
fi

mkdir -p "$REPORT_DIR"
cp "$ENV_FILE" "$TEMP_ENV"
trap 'rm -f "$TEMP_ENV"' EXIT

COLLECTIONS=(
  "00_setup"
  "01_authentication"
  "02_authorization"
  "03_input_configuration"
)

FAILED_SUITES=()

for name in "${COLLECTIONS[@]}"; do
  col_path="${COL_DIR}/${name}.postman_collection.json"
  if [ ! -f "$col_path" ]; then
    echo "ERROR: Khong tim thay file collection: ${col_path}" >&2
    exit 1
  fi

  # Khoi phuc lai token_userA hop le sau khi 01_authentication lam het han/reset token
  if [ "$name" = "02_authorization" ]; then
    echo -e "\n=== Refreshing Auth Tokens via 00_setup ==="
    newman run "${COL_DIR}/00_setup.postman_collection.json" \
      -e "$TEMP_ENV" \
      --export-environment "$TEMP_ENV" \
      --env-var "userA_password=${USER_PASS}" \
      --env-var "userB_password=${USER_PASS}" \
      --insecure \
      --working-dir "$COL_DIR" \
      --silent || true
  fi

  echo -e "\n=== Running Newman: ${name} ==="
  newman run "$col_path" \
    -e "$TEMP_ENV" \
    --export-environment "$TEMP_ENV" \
    --env-var "userA_password=${USER_PASS}" \
    --env-var "userB_password=${USER_PASS}" \
    --insecure \
    --working-dir "$COL_DIR" \
    -r "cli,htmlextra,junit" \
    --reporter-htmlextra-export "${REPORT_DIR}/${name}-report.html" \
    --reporter-htmlextra-title "N14 crAPI Security Report - ${name} (${TODAY})" \
    --reporter-htmlextra-skipHeaders "Authorization,Cookie" \
    --reporter-junit-export "${REPORT_DIR}/${name}-junit.xml" || FAILED_SUITES+=("$name")
done

# Tu dong che (mask) toan bo JWT va mat khau mau trong bao cao HTML/XML
node -e '
const fs = require("fs");
const path = require("path");
const dir = process.argv[1];
const pass = process.argv[2];
for (const file of fs.readdirSync(dir)) {
  if (file.endsWith(".html") || file.endsWith(".xml")) {
    const full = path.join(dir, file);
    let content = fs.readFileSync(full, "utf8");
    content = content.replace(/eyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+/g, "[REDACTED_JWT]");
    if (pass) content = content.split(pass).join("[REDACTED_PASS]");
    fs.writeFileSync(full, content, "utf8");
  }
}
' "$REPORT_DIR" "$USER_PASS"

if [[ "$RUN_ZAP" == "--zap" ]]; then
  echo -e "\n=== Running OWASP ZAP Baseline (Docker) ==="
  docker run --rm --add-host=host.docker.internal:host-gateway \
    -v "${ZAP_DIR}:/zap/wrk:rw" \
    ghcr.io/zaproxy/zaproxy:stable zap-baseline.py \
    -t "$TARGET_URL" \
    -r "N5.2_QA03_ZAP_Baseline_${TODAY}.html" \
    -I
fi

echo -e "\n=== HOAN TAT ==="
echo "Bao cao Newman HTML + JUnit (da mask JWT & Password): ${REPORT_DIR}"
if [ ${#FAILED_SUITES[@]} -gt 0 ]; then
  echo "Cac suite co assertion FAIL (xem chi tiet trong HTML): ${FAILED_SUITES[*]}"
fi
