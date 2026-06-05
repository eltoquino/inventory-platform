set -euo pipefail

HOST="${HOST:-https://inventory.local}"
CURL_OPTS="-k -s -w \nHTTP %{http_code}\n"

echo "==========================================="
echo "  Tests API à travers l'Ingress : ${HOST}"
echo "==========================================="

echo ""
echo ">> 1) Liste des produits (initialement vide)"
curl ${CURL_OPTS} "${HOST}/api/products"

echo ""
echo ">> 2) Création d'un produit 'Clavier mécanique'"
curl ${CURL_OPTS} -X POST "${HOST}/api/products" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Clavier mécanique",
    "description": "Switches bleus, RGB, sans fil",
    "price": 89.90,
    "stock": 50
  }'

echo ""
echo ">> 3) Création d'un produit 'Souris ergonomique'"
curl ${CURL_OPTS} -X POST "${HOST}/api/products" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Souris ergonomique",
    "description": "Verticale, sans fil, capteur 1600 DPI",
    "price": 49.50,
    "stock": 100
  }'

echo ""
echo ">> 4) Liste des produits après ajout"
curl ${CURL_OPTS} "${HOST}/api/products"

echo ""
echo ">> 5) Création d'une commande pour le produit id=1, quantité=2"
curl ${CURL_OPTS} -X POST "${HOST}/api/orders" \
  -H "Content-Type: application/json" \
  -d '{
    "customerName": "Alice",
    "productId": 1,
    "quantity": 2
  }'

echo ""
echo ">> 6) Liste des commandes"
curl ${CURL_OPTS} "${HOST}/api/orders"

echo ""
echo ">> 7) Vérification : le stock du produit 1 a bien été décrémenté"
curl ${CURL_OPTS} "${HOST}/api/products/1"

echo ""
echo ">> 8) Test d'erreur : commande avec produit inexistant"
curl ${CURL_OPTS} -X POST "${HOST}/api/orders" \
  -H "Content-Type: application/json" \
  -d '{
    "customerName": "Bob",
    "productId": 9999,
    "quantity": 1
  }'

echo ""
echo ">> 9) Test d'erreur : stock insuffisant"
curl ${CURL_OPTS} -X POST "${HOST}/api/orders" \
  -H "Content-Type: application/json" \
  -d '{
    "customerName": "Charlie",
    "productId": 1,
    "quantity": 999999
  }'

echo ""
echo "==========================================="
echo "  Tests terminés."
echo "==========================================="
