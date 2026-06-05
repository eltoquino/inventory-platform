set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
DOCKERHUB_USER="${DOCKERHUB_USER:-local}"
TAG="${TAG:-1.0.0}"

echo ">> Build product-service"
docker build -t "${DOCKERHUB_USER}/product-service:${TAG}" \
             -t "${DOCKERHUB_USER}/product-service:latest" \
             "${ROOT_DIR}/product-service"

echo ">> Build order-service"
docker build -t "${DOCKERHUB_USER}/order-service:${TAG}" \
             -t "${DOCKERHUB_USER}/order-service:latest" \
             "${ROOT_DIR}/order-service"

echo ""
echo ">> Images construites :"
docker images | grep -E "(product-service|order-service)" | head -n 10
