# Inventory Platform - raccourcis Make
# Utilisation : make <target>

DOCKERHUB_USER ?= local
TAG ?= 1.0.0

.PHONY: help
help:
	@echo "Cibles disponibles :"
	@echo "  make build              - Build des deux images Docker"
	@echo "  make push               - Push sur Docker Hub (DOCKERHUB_USER requis)"
	@echo "  make deploy             - Déploiement Kubernetes complet"
	@echo "  make test               - Tests d'API à travers la gateway"
	@echo "  make tls                - Génère et installe le cert TLS"
	@echo "  make clean              - Supprime tout le namespace inventory"
	@echo "  make minikube-up        - Lance Minikube avec Ingress"
	@echo "  make logs-products      - Logs du product-service"
	@echo "  make logs-orders        - Logs du order-service"
	@echo "  make status             - kubectl get all -n inventory"

.PHONY: build
build:
	DOCKERHUB_USER=$(DOCKERHUB_USER) TAG=$(TAG) ./scripts/build-images.sh

.PHONY: push
push:
	DOCKERHUB_USER=$(DOCKERHUB_USER) TAG=$(TAG) ./scripts/push-images.sh

.PHONY: deploy
deploy:
	DOCKERHUB_USER=$(DOCKERHUB_USER) TAG=$(TAG) ./scripts/deploy.sh

.PHONY: test
test:
	./scripts/test-api.sh

.PHONY: tls
tls:
	./scripts/generate-tls-cert.sh

.PHONY: clean
clean:
	./scripts/cleanup.sh

.PHONY: minikube-up
minikube-up:
	minikube start --memory=4096 --cpus=2 --cni=calico
	minikube addons enable ingress

.PHONY: logs-products
logs-products:
	kubectl logs -n inventory -l app=product-service --tail=100 -f

.PHONY: logs-orders
logs-orders:
	kubectl logs -n inventory -l app=order-service --tail=100 -f

.PHONY: status
status:
	kubectl get all -n inventory
