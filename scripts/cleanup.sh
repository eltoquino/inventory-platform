set -euo pipefail

read -p "Supprimer le namespace 'inventory' et toutes ses ressources ? (yes/N) " confirm
if [[ "$confirm" != "yes" ]]; then
  echo "Annulé."
  exit 0
fi

kubectl delete namespace inventory --ignore-not-found
echo "Namespace 'inventory' supprimé."
