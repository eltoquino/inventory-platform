set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

echo ">> Lancement product-service en arrière-plan (port 8080)..."
(cd "${ROOT_DIR}/product-service" && mvn spring-boot:run) &
PRODUCT_PID=$!

sleep 5

echo ">> Lancement order-service en arrière-plan (port 8081)..."
(cd "${ROOT_DIR}/order-service" && mvn spring-boot:run) &
ORDER_PID=$!

trap "echo 'Arrêt...'; kill ${PRODUCT_PID} ${ORDER_PID} 2>/dev/null || true" EXIT

echo ""
echo "Services démarrés. Ctrl+C pour arrêter."
echo "  - product-service : http://localhost:8080/api/products"
echo "  - order-service   : http://localhost:8081/api/orders"
wait
