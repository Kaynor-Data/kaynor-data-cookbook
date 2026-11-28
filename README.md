# kaynor-data-cookbook

Mon cookbook data : requêtes SQL, configs Keycloak/Grafana, Kubernetes et commandes du quotidien.

---

## Sommaire
- [SQL PostgreSQL](sql/postgres/) : comptes lecture seule / lecture-écriture
- [Keycloak](keycloak/) : client Grafana, groupes, utilisateurs
- [Grafana](grafana/) : organisations, mapping OIDC
- [Kubernetes](kubernetes/) : secrets, helm

---

## Labs (Ubuntu Server 24.04 LTS)

| Lab | Statut |
|---|---|
| SQL PostgreSQL | à venir |
| Keycloak | à venir |
| Grafana | à venir |
| [Kubernetes (K8S)](https://github.com/Kaynor-Data/kubernetes-lab/blob/main/README-kubernetes-lab.md) | ✅ terminé |
| [Kubernetes (k3s)](https://github.com/Kaynor-Data/kubernetes-lab/blob/main/README-kubernetes-lab.md) | ✅ en cours |
| Rancher | à venir |
| Longhorn | à venir |
| Airflow | à venir |
| Spark | à venir |

---

## Convention
- Un fichier = un sujet, numéroté si l'ordre compte
- Toujours : titre, SGBD/outil, ce qu'il faut adapter, requête, tests
- Jamais de vrais mots de passe, secrets ou IP internes (placeholders)



<!-- 
# kaynor-data-cookbook

Mon cookbook data : requêtes SQL, configs Keycloak/Grafana, Kubernetes et commandes du quotidien. Mes requêtes, procédures et configs de tous les jours.

---

## Sommaire
- [SQL PostgreSQL](sql/postgres/) : comptes lecture seule / lecture-écriture
- [Keycloak](keycloak/) : client Grafana, groupes, utilisateurs
- [Grafana](grafana/) : organisations, mapping OIDC
- [Kubernetes](kubernetes/) : secrets, helm
- [Rancher](rancher/) : 
- [Longhorn](longhorn/) : 
- [Airflow](airflow/) : 
- [Spark](spark/) : 

---

## Convention
- Un fichier = un sujet, numéroté si l'ordre compte
- Toujours : titre, SGBD/outil, ce qu'il faut adapter, requête, tests
- Jamais de vrais mots de passe, secrets ou IP internes (placeholders)

---

faite 

```bash
git clone https://github.com/Kaynor-Data/kaynor-data-cookbook.git
cd kaynor-data-cookbook

# ajoute tes dossiers et fichiers ici
# git add .
# git commit -m "Structure initiale du cookbook"
# git push
```

Le .gitignore (pour ne rien pousser par erreur)


SQL PostgreSQL Lab - Ubuntu Server 24.04 LTS


Keycloak Lab - Ubuntu Server 24.04 LTS


Grafana Lab - Ubuntu Server 24.04 LTS


Kubernetes Lab - Ubuntu Server 24.04 LTS (K8S)


Kubernetes Lab - Ubuntu Server 24.04 LTS k3s

# Installer k3s
```bash
curl -sfL https://get.k3s.io | sh -
```

# Vérifier que le nœud est prêt (status "Ready")
```bash
sudo k3s kubectl get nodes
```

---

## Pour utiliser kubectl sans sudo :

```bash
mkdir -p ~/.kube
sudo cp /etc/rancher/k3s/k3s.yaml ~/.kube/config
sudo chown $USER ~/.kube/config
export KUBECONFIG=~/.kube/config
kubectl get nodes
```

## Premier test : déployer nginx

```bash
kubectl create deployment web --image=nginx
kubectl expose deployment web --type=NodePort --port=80
kubectl get pods
kubectl get svc web
```

## Exercice pour valider l'étape 1

```bash
kubectl scale deployment web --replicas=3
kubectl get pods
kubectl delete pod <nom-d-un-pod>   # regarde Kubernetes le recréer tout seul
kubectl delete deployment web && kubectl delete svc web
```



Rancher Lab - Ubuntu Server 24.04 LTS


Longhorn Lab - Ubuntu Server 24.04 LTS


Airflow Lab - Ubuntu Server 24.04 LTS


Spark Lab - Ubuntu Server 24.04 LTS

-->