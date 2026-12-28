# TP 18 DevOps : Lab pratique : Configuration Kubernetes avec ConfigMaps et Secrets

## Déploiement sur Minikube


```bash
mvn clean package
docker build -t tp18-spring-boot-demo:1.0 .
minikube start --driver=docker
minikube image load tp18-spring-boot-demo:1.0
bash deploy.sh
kubectl -n tp18 get pods
kubectl -n tp18 port-forward deployment/spring-boot-demo 8080:8080
```

## Configuration et accès à la base

| Ressource | Utilisation |
| --- | --- |
| `app-config` | Exemple créé en ligne de commande pour dev |
| [app-config-file](configmap-app.yaml) | Message et environnement staging injectés avec `envFrom` |
| [app-properties](app-properties.properties) | Fichier monté sous `/config/application.properties` et chargé avec `SPRING_CONFIG_IMPORT` |
| `db-credentials` | Exemple de Secret créé en ligne de commande |
| `db-credentials-yaml` | Identifiants communs à [MySQL](mysql.yaml) et à [Spring Boot](deployment.yaml), injectés par `secretKeyRef` |
| `mysql-root` | Mot de passe administrateur réservé au conteneur MySQL |


## Modifier le message sans reconstruire l’image

```bash
kubectl -n tp18 get configmap app-config-file -o yaml
kubectl -n tp18 describe secret db-credentials-yaml
kubectl -n tp18 exec deployment/spring-boot-demo -- ls /config
kubectl -n tp18 edit configmap app-config-file
kubectl -n tp18 rollout restart deployment/spring-boot-demo
kubectl -n tp18 rollout status deployment/spring-boot-demo
```

## Résultats

![Avant redémarrage](captures/avant.png)

![Après redémarrage](captures/apres.png)
