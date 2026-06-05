set -euo pipefail

if [[ -z "${DOCKERHUB_USER:-}" ]] || [[ "${DOCKERHUB_USER}" == "local" ]]; then
  echo "ERREUR : la variable DOCKERHUB_USER doit être définie (autre que 'local')."
  echo "Exemple : DOCKERHUB_USER=monuser ./scripts/push-images.sh"
  exit 1
fi

TAG="${TAG:-1.0.0}"

echo ">> Vérification de la connexion Docker Hub (docker login si nécessaire)"
docker login

echo ">> Push product-service"
docker push "${DOCKERHUB_USER}/product-service:${TAG}"
docker push "${DOCKERHUB_USER}/product-service:latest"

echo ">> Push order-service"
docker push "${DOCKERHUB_USER}/order-service:${TAG}"
docker push "${DOCKERHUB_USER}/order-service:latest"

echo ""
echo ">> Push terminé. Images disponibles sur https://hub.docker.com/u/${DOCKERHUB_USER}"
