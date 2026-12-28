# TP 18 DevOps — ConfigMaps et Secrets Kubernetes

Cette API Spring Boot lit sa configuration au démarrage et exécute `SELECT DATABASE()` sur MySQL à chaque appel de `/hello`. La réponse contient le message, l’environnement, le chemin du fichier monté et le nom de la base. Les identifiants restent dans le Pod.

## Déploiement sur Minikube

Utiliser Java 17, Maven, Docker, Minikube, kubectl, Bash et OpenSSL. Le script crée un nouveau namespace `tp18`.

```bash
mvn clean package
docker build -t tp18-spring-boot-demo:1.0 .
minikube start --driver=docker
minikube image load tp18-spring-boot-demo:1.0
bash deploy.sh
kubectl -n tp18 get pods
kubectl -n tp18 port-forward deployment/spring-boot-demo 8080:8080
```

Ouvrir [localhost:8080/hello](http://localhost:8080/hello) puis quitter la redirection avec Ctrl+C.

## Configuration et accès à la base

| Ressource | Utilisation |
| --- | --- |
| `app-config` | Exemple créé en ligne de commande pour dev |
| [app-config-file](configmap-app.yaml) | Message et environnement staging injectés avec `envFrom` |
| [app-properties](app-properties.properties) | Fichier monté sous `/config/application.properties` et chargé avec `SPRING_CONFIG_IMPORT` |
| `db-credentials` | Exemple de Secret créé en ligne de commande |
| `db-credentials-yaml` | Identifiants communs à [MySQL](mysql.yaml) et à [Spring Boot](deployment.yaml), injectés par `secretKeyRef` |
| `mysql-root` | Mot de passe administrateur réservé au conteneur MySQL |

Le [script de déploiement](deploy.sh) génère le YAML du Secret avec `--dry-run=client -o yaml` et le transmet directement à kubectl. Le Base64 est réversible. Ne pas publier le contenu des Secrets. MySQL utilise un stockage temporaire pour cet exercice.

## Modifier le message sans reconstruire l’image

```bash
kubectl -n tp18 get configmap app-config-file -o yaml
kubectl -n tp18 describe secret db-credentials-yaml
kubectl -n tp18 exec deployment/spring-boot-demo -- ls /config
kubectl -n tp18 edit configmap app-config-file
kubectl -n tp18 rollout restart deployment/spring-boot-demo
kubectl -n tp18 rollout status deployment/spring-boot-demo
```

Modifier `app.message` dans l’éditeur et enregistrer. Relancer la redirection vers le nouveau Pod pour vérifier la réponse. Les variables d’environnement sont fixées à la création du conteneur.

## Résultats

Le [test Minikube](https://github.com/ilhamayouchi/tp18devops/actions/runs/52317815762) retire temporairement `envFrom` pour isoler les valeurs du fichier, puis réapplique le Deployment. Les propriétés injectées par l’environnement ont priorité sur le fichier.

| Étape | Environnement | Message |
| --- | --- | --- |
| [Fichier seul](captures/fichier.json) | production | Bonjour depuis fichier ConfigMap! |
| [ConfigMap YAML](captures/avant.json) | staging | Bonjour depuis ConfigMap YAML! |
| [Après modification, avant redémarrage](captures/attente.json) | staging | Bonjour depuis ConfigMap YAML! |
| [Après redémarrage](captures/apres.json) | staging | Bonjour sans reconstruction! |

![Avant redémarrage](captures/avant.png)

![Après redémarrage](captures/apres.png)

Le [script de test](test.sh) compare les identifiants d’image [avant](captures/avant.id) et [après](captures/apres.id) et vérifie le changement de Pod. [Voir le journal](captures/tests.txt).

Pour supprimer les ressources et les données de démonstration, utiliser `kubectl delete namespace tp18`.
