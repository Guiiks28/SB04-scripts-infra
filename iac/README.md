# Infrastructure as Code – Terraform & Ansible

## Présentation

Cet atelier met en œuvre une chaîne de déploiement d'une infrastructure Web sur Proxmox VE. Terraform provisionne les conteneurs LXC ; Ansible configure les machines et déploie Nginx ; un second Nginx joue le rôle de répartiteur de charge devant deux serveurs Web.

L'objectif est de rendre le déploiement reproductible et de limiter les configurations manuelles : les ressources sont déclarées dans Terraform, les machines sont regroupées dans un inventaire Ansible et la configuration du répartiteur est générée à partir de cet inventaire avec Jinja2.

## Architecture déployée

| Machine | Rôle | Adresse IPv4 |
|---|---|---|
| `srv-proxy` | Proxy inverse et répartiteur Nginx | `10.0.0.20` |
| `srv-web-01` | Serveur Web Nginx | `10.0.0.21` |
| `srv-web-02` | Serveur Web Nginx | `10.0.0.22` |

Le client accède au service via `http://10.0.0.20`. Le proxy transmet les requêtes au groupe `serveurs_web`, constitué des deux serveurs Web.

```text
                  Client
                    |
                    | HTTP :80
                    v
          srv-proxy — 10.0.0.20
             Nginx / upstream
                    |
             +------+------+
             |             |
             v             v
      srv-web-01      srv-web-02
       10.0.0.21       10.0.0.22
        Nginx            Nginx
```

## Technologies et rôle de chaque brique

| Technologie | Utilisation dans l'atelier |
|---|---|
| Proxmox VE | Hébergement des conteneurs LXC |
| Terraform | Provisionnement déclaratif des conteneurs |
| Ansible | Configuration et déploiement des services |
| Inventaire Ansible | Déclaration des groupes `proxy` et `web` et des adresses des hôtes |
| Jinja2 | Génération dynamique de la liste des serveurs backend |
| Nginx | Hébergement des pages Web et répartition des requêtes |

## Organisation du dossier

```text
iac/
├── README.md
├── screenshots/
│   ├── 02-variableconf.png
│   ├── 03-terraform-configuration.png
│   ├── 03-terraform-plan.png
│   ├── 04-terraform-apply.png
│   ├── 4-configoutput.png
│   ├── 05-terraform-ssh-verification.png
│   ├── 06-ansible-inventory.png
│   ├── 07-ansible-connectivity.png
│   ├── 08-ansible-common-playbook.png
│   ├── 09-web-servers-deployment.png
│   ├── 10-web-servers-identity.png
│   ├── 11-jinja2-load-balancer-template.png
│   ├── 12-nginx-load-balancer-deployment.png
│   ├── 13-nginx-generated-config.png
│   ├── 14-load-balancing-round-robin.png
│   ├── 15-destroyterra.png
│   ├── 16-appli.png
│   ├── 16-infrastructure-reconstruction-proof.png
│   └── 17-github-repository-structure.png
├── terraform/
│   ├── main.tf
│   ├── variable.tf
│   ├── outputs.tf
│   └── terraform.tfvars.exemple
└── ansible/
    ├── ansible.cfg
    ├── inventaire.ini
    ├── site.yml
    └── templates/
        └── repartiteur.conf.j2
```

## Étape 1 – Provisionnement avec Terraform

Les ressources sont déclarées dans `terraform/main.tf`.

- Une ressource Proxmox crée les serveurs Web avec `count`.
- Le nom d'hôte et l'adresse IP sont calculés à partir de l'index de la ressource.
- Une ressource distincte crée le proxy.
- Les paramètres réutilisables sont déclarés dans `variable.tf`.
- Les sorties `outputs.tf` affichent l'adresse du proxy et la liste des adresses Web.

Le recours à `count` évite de dupliquer manuellement le bloc de configuration pour chaque serveur Web. Le nombre de serveurs est piloté par `nb_web`.

### Paramètres locaux

Le fichier `terraform.tfvars.exemple` est un exemple de départ fourni comme aide pour identifier les paramètres de connexion et d'environnement Proxmox. Il ne représente pas la configuration finale de cet atelier : les valeurs doivent être adaptées aux variables déclarées dans `variable.tf`.

Créer localement un fichier `terraform.tfvars` adapté à son environnement. Ce fichier réel est ignoré par Git et ne doit jamais être publié, notamment parce qu'il contient le jeton API Proxmox.

**Variables et configuration Terraform**

![Déclaration des variables Terraform](screenshots/02-variableconf.png)

![Configuration des ressources Terraform](screenshots/03-terraform-configuration.png)

Commandes usuelles :

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
# Appliquer uniquement après vérification du plan
terraform apply
```

**Plan et création des ressources**

![Plan Terraform](screenshots/03-terraform-plan.png)

![Application du plan Terraform](screenshots/04-terraform-apply.png)

**Valeurs de sortie et informations de configuration**

![Sorties de configuration](screenshots/4-configoutput.png)

Ne pas publier de fichier d'état Terraform (`*.tfstate`), de jeton API, de clé privée ou de données d'accès.

## Étape 2 – Vérification des conteneurs et accès SSH

Après le provisionnement, vérifier la présence des conteneurs et l'accès aux machines créées.

![Vérification SSH des conteneurs](screenshots/05-terraform-ssh-verification.png)

## Étape 3 – Inventaire Ansible et connectivité

Le fichier `ansible/inventaire.ini` sépare les machines par fonction :

- le groupe `proxy` contient `srv-proxy` ;
- le groupe `web` contient les deux serveurs Web ;
- `ansible_host` associe chaque nom logique à son adresse IP.

Cette séparation permet de cibler les tâches selon le rôle des machines plutôt que de répéter leurs adresses dans les tâches.

![Inventaire Ansible](screenshots/06-ansible-inventory.png)

Exemple de vérification de connectivité :

```bash
ansible all -m ping
```

![Test de connectivité Ansible](screenshots/07-ansible-connectivity.png)

## Étape 4 – Configuration des serveurs Web

Le play `Serveurs web` de `ansible/site.yml` cible le groupe `web`.

Il installe Nginx, déploie une page HTML de démonstration et démarre le service. La page affiche `inventory_hostname`, ce qui permet d'identifier le serveur ayant répondu à une requête.

![Playbook Ansible et tâches communes](screenshots/08-ansible-common-playbook.png)

![Déploiement des serveurs Web](screenshots/09-web-servers-deployment.png)

![Identification des serveurs Web](screenshots/10-web-servers-identity.png)

Cette identification rend le test de répartition observable : le contenu retourné par le proxy indique quel backend a traité la requête.

## Étape 5 – Génération de la configuration du répartiteur avec Jinja2

Le template `ansible/templates/repartiteur.conf.j2` construit le bloc Nginx `upstream` à partir du groupe Ansible `web`.

```jinja2
upstream serveurs_web {
{% for serveur in groups['web'] %}
    server {{ hostvars[serveur]['ansible_host'] }};
{% endfor %}
}
```

La boucle parcourt les hôtes du groupe `web`. Pour chaque hôte, `hostvars[serveur]['ansible_host']` récupère l'adresse déclarée dans l'inventaire.

L'intérêt est de ne pas inscrire les adresses IP en dur dans le template : l'ajout d'un serveur au groupe `web` permet de générer automatiquement une entrée supplémentaire, sous réserve que l'hôte soit correctement configuré et joignable.

![Template Jinja2 du répartiteur](screenshots/11-jinja2-load-balancer-template.png)

## Étape 6 – Déploiement et validation du proxy Nginx

Le play `Repartiteur de charge` cible le groupe `proxy`. Il :

1. installe Nginx ;
2. désactive le site Nginx par défaut ;
3. déploie le template rendu dans `/etc/nginx/conf.d/repartiteur.conf` ;
4. démarre et active le service ;
5. utilise un handler pour redémarrer Nginx lorsqu'une configuration est modifiée.

La directive `proxy_pass http://serveurs_web;` transmet les requêtes au groupe upstream défini précédemment.

![Déploiement du répartiteur Nginx avec Ansible](screenshots/12-nginx-load-balancer-deployment.png)

La configuration générée a été vérifiée sur le proxy avec :

```bash
nginx -t
cat /etc/nginx/conf.d/repartiteur.conf
```

Le test `nginx -t` confirme que la syntaxe de la configuration est acceptée. Il ne suffit pas, à lui seul, à prouver que les deux serveurs répondent correctement.

![Configuration Nginx générée et validation](screenshots/13-nginx-generated-config.png)

## Étape 7 – Test de répartition Round Robin

Le test fonctionnel consiste à envoyer plusieurs requêtes au proxy et à observer le nom du serveur affiché dans la page :

```bash
for i in {1..6}; do
  curl -s http://10.0.0.20 | grep inventory_hostname
done
```

Dans la configuration présentée, Nginx utilise par défaut une répartition Round Robin entre les serveurs de l'upstream. Le résultat attendu dans ce laboratoire est l'alternance des réponses de `srv-web-01` et `srv-web-02`.

![Test de répartition Round Robin entre les deux serveurs](screenshots/14-load-balancing-round-robin.png)

**Limite du test :** Round Robin répartit les requêtes successives, mais ne mesure pas la charge réelle des serveurs. Le proxy unique constitue également un point de défaillance potentiel.

## Étape 8 – Destruction et reconstruction de l'infrastructure

L'atelier aborde également le cycle de vie des ressources et le redéploiement de la configuration. Les opérations de destruction et de reconstruction doivent être réalisées uniquement dans l'environnement de laboratoire prévu à cet effet.

![Destruction des ressources Terraform](screenshots/15-destroyterra.png)

La capture suivante correspond à la seconde séquence de l'atelier : elle illustre la vérification réalisée après la nouvelle application de la configuration.

![Vérification après la seconde application](screenshots/16-appli.png)

La preuve de reconstruction complète est également présentée ci-dessous.

![Preuve de reconstruction de l'infrastructure](screenshots/16-infrastructure-reconstruction-proof.png)

Une exécution Ansible réussie après reconstruction valide la configuration des machines ciblées ; elle ne prouve pas, à elle seule, que les ressources ont été recréées par Terraform.

## Structure du dépôt GitHub

Les fichiers Terraform, Ansible et les captures sont regroupés dans un répertoire dédié afin de séparer clairement le code d'infrastructure de sa documentation.

![Organisation du dépôt GitHub](screenshots/17-github-repository-structure.png)

## Compétences mobilisées

- Provisionnement déclaratif de conteneurs LXC avec Terraform.
- Déclaration et réutilisation de variables Terraform.
- Calcul d'adresses IPv4 et génération de ressources avec `count`.
- Organisation d'un inventaire Ansible par rôles.
- Automatisation de l'installation et de la configuration de services Linux.
- Utilisation de variables et de boucles Jinja2.
- Déploiement d'une configuration Nginx par template.
- Mise en place et validation d'un proxy inverse avec répartition Round Robin.
- Vérification fonctionnelle par requêtes HTTP et identification du backend.
- Gestion du cycle de vie des ressources d'une infrastructure de laboratoire.

## Bilan

Cet atelier met en pratique une chaîne d'automatisation complète : Terraform provisionne les conteneurs, Ansible configure les services et Jinja2 adapte la configuration du répartiteur à l'inventaire. Le test HTTP permet ensuite d'observer le serveur Web ayant traité chaque requête.

*Atelier pédagogique réalisé dans le cadre de la formation Administrateur d'Infrastructures Sécurisées (AIS).*
