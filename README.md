# Inventory Platform - Projet Louen TOQUIN 
## Architecture

```
                    ┌──────────────┐
                    │   Ingress    │  (Gateway HTTPS)
                    │   Gateway    │
                    └──────┬───────┘
                           │
              ┌────────────┴────────────┐
              │                         │
       ┌──────▼────────┐        ┌───────▼────────┐
       │ product-      │◄───────┤ order-service  │
       │ service       │  REST  │                │
       │ (Spring Boot) │        │ (Spring Boot)  │
       └──────┬────────┘        └───────┬────────┘
              │                         │
              └───────────┬─────────────┘
                          │
                   ┌──────▼──────┐
                   │   MySQL     │
                   │  (StatefulSet
                   │   + PVC)    │
                   └─────────────┘
```

## Technologies

- **Langage** : Java, Spring Boot 3.2
- **Build** : Maven
- **Conteneurisation** : Docker
- **Orchestration** : Kubernetes (Minikube)
- **Gateway** : Ingress NGINX
- **Base de données** : MySQL 8
- **Sécurité** : RBAC, Secrets Kubernetes, TLS

## Microservices

| Service          | Port | Rôle                                          |
|------------------|------|-----------------------------------------------|
| product-service  | 8080 | CRUD produits du catalogue                    |
| order-service    | 8081 | CRUD commandes + appel à product-service      |

## Démarrage rapide

```bash
# 1. Lancer Minikube avec Ingress activé
minikube start
minikube addons enable ingress

# 2. Build des images Docker
./scripts/build-images.sh

# 3. (Optionnel) Push sur Docker Hub
./scripts/push-images.sh <votre-username-dockerhub>

# 4. Déploiement complet sur Kubernetes
./scripts/deploy.sh

# 5. Tester les API
./scripts/test-api.sh
```

## Structure du dépôt

```
inventory-platform/
├── product-service/          # Microservice produits (Spring Boot)
│   ├── src/                  # Code Java
│   ├── Dockerfile
│   └── pom.xml
├── order-service/            # Microservice commandes (Spring Boot)
│   ├── src/
│   ├── Dockerfile
│   └── pom.xml
├── k8s/
│   ├── base/                 # Deployments + Services microservices
│   ├── database/             # MySQL + PVC + Secrets
│   ├── ingress/              # Gateway Ingress + TLS
│   └── security/             # RBAC + ServiceAccounts
├── scripts/                  # Scripts build/deploy/test
└── docs/
    └── rapport.md            # Rapport pour évaluation
```

## Endpoints API

### product-service (via Ingress : `/api/products`)

```
GET    /api/products           Liste tous les produits
GET    /api/products/{id}      Détail d'un produit
POST   /api/products           Crée un produit
PUT    /api/products/{id}      Met à jour un produit
DELETE /api/products/{id}      Supprime un produit
```

### order-service (via Ingress : `/api/orders`)

```
GET    /api/orders             Liste toutes les commandes
GET    /api/orders/{id}        Détail d'une commande
POST   /api/orders             Crée une commande (vérifie le produit via product-service)
DELETE /api/orders/{id}        Supprime une commande
```

## Sécurité implémentée

- **RBAC Kubernetes** : ServiceAccount dédié + Role limitant l'accès aux ressources nécessaires
- **Secrets Kubernetes** : mots de passe DB jamais en clair dans les manifests
- **TLS/HTTPS** : Ingress avec certificat self-signed pour chiffrer le trafic externe
- **Image Docker** : utilisateur non-root dans les containers, JRE slim

## Auteurs

Projet Louen TOQUIN — Master 2 MIAGE 2025-2026
