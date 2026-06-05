set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
DOCKERHUB_USER="${DOCKERHUB_USER:-local}"
TAG="${TAG:-1.0.0}"

# 1. Vérifier kubectl
if ! command -v kubectl &> /dev/null; then
  echo "ERREUR : kubectl n'est pas installé."
  exit 1
fi

echo ">> Cluster cible :"
kubectl config current-context

# 2. Création des fichiers temporaires avec substitution du DOCKERHUB_USER
TMP_DIR=$(mktemp -d)
trap "rm -rf ${TMP_DIR}" EXIT

cp -r "${ROOT_DIR}/k8s" "${TMP_DIR}/"
sed -i.bak "s|<DOCKERHUB_USER>|${DOCKERHUB_USER}|g" \
  "${TMP_DIR}/k8s/base/product-service.yaml" \
  "${TMP_DIR}/k8s/base/order-service.yaml"

# 3. Application dans l'ordre
echo ""
echo ">> 1/6 : Namespace + base de données MySQL"
kubectl apply -f "${TMP_DIR}/k8s/database/00-namespace.yaml"
kubectl apply -f "${TMP_DIR}/k8s/database/01-mysql-secret.yaml"
kubectl apply -f "${TMP_DIR}/k8s/database/02-mysql-init-configmap.yaml"
kubectl apply -f "${TMP_DIR}/k8s/database/03-mysql-pvc.yaml"
kubectl apply -f "${TMP_DIR}/k8s/database/04-mysql-deployment.yaml"

echo ""
echo ">> 2/6 : RBAC (ServiceAccounts, Roles, RoleBindings)"
kubectl apply -f "${TMP_DIR}/k8s/security/rbac.yaml"

echo ""
echo ">> 3/6 : Attente que MySQL soit prêt..."
kubectl wait --for=condition=available --timeout=120s \
  deployment/mysql -n inventory || true

echo ""
echo ">> 4/6 : Microservices (product-service + order-service)"
kubectl apply -f "${TMP_DIR}/k8s/base/product-service.yaml"
kubectl apply -f "${TMP_DIR}/k8s/base/order-service.yaml"

echo ""
echo ">> 5/6 : Certificat TLS pour l'Ingress"
if ! kubectl get secret inventory-tls -n inventory &> /dev/null; then
  bash "${ROOT_DIR}/scripts/generate-tls-cert.sh"
else
  echo "    (déjà présent)"
fi

echo ""
echo ">> 6/6 : Ingress / Gateway"
kubectl apply -f "${TMP_DIR}/k8s/ingress/ingress.yaml"

echo ""
echo "=========================================="
echo "  Déploiement terminé."
echo "=========================================="
echo ""
echo "Etat du cluster :"
kubectl get all -n inventory
echo ""
echo "Pour tester :"
echo "  - Récupérer l'IP de Minikube : minikube ip"
echo "  - Ajouter à /etc/hosts       : <ip-minikube> inventory.local"
echo "  - Tester                     : ./scripts/test-api.sh"
