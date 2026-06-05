set -euo pipefail

CERT_DIR="$(dirname "$0")/../certs"
mkdir -p "$CERT_DIR"

DOMAIN="inventory.local"
KEY_FILE="$CERT_DIR/tls.key"
CRT_FILE="$CERT_DIR/tls.crt"

echo ">> Génération du certificat self-signed pour ${DOMAIN}..."
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout "$KEY_FILE" \
  -out "$CRT_FILE" \
  -subj "/CN=${DOMAIN}/O=inventory-platform" \
  -addext "subjectAltName=DNS:${DOMAIN}"

echo ">> Création/mise à jour du Secret 'inventory-tls' dans le namespace 'inventory'..."
kubectl create namespace inventory --dry-run=client -o yaml | kubectl apply -f -

kubectl create secret tls inventory-tls \
  --cert="$CRT_FILE" \
  --key="$KEY_FILE" \
  --namespace=inventory \
  --dry-run=client -o yaml | kubectl apply -f -

echo ""
echo ">> Certificat TLS chargé avec succès."
echo ">> Pour ajouter inventory.local à votre /etc/hosts (Linux/Mac) :"
echo "   sudo sh -c 'echo \"\$(minikube ip) ${DOMAIN}\" >> /etc/hosts'"
