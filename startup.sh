#!/bin/sh
set -eu

LICENSE_PATH="${DITO_CONFIG_DIR}/license.json"
if [ ! -f "${LICENSE_PATH}" ]; then
    echo "WARNING: License file not found at ${LICENSE_PATH}." >&2
    echo "Mount your iText DITO license.json into ${DITO_CONFIG_DIR}/license.json before producing PDFs." >&2
fi

# ใช้ exec เพื่อให้ Java Process กลายเป็น PID 1 รับสัญญาณ SIGTERM ได้ถูกต้อง
# หลีกเลี่ยงการใช้ JAVA_TOOL_OPTIONS ซ้ำกับ command-line argument (JVM อ่าน JAVA_TOOL_OPTIONS เองอัตโนมัติ)
# shellcheck disable=SC2086
exec java ${JAVA_OPTS:-} -jar "${DITO_HOME}/dito-sdk-docker.jar" server \
    "${DITO_CONFIG_DIR}/config-docker.yml"
