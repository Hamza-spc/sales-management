# Présenter CRM Intelligent en entretien

## Les mots à connaître

Un **CRM** aide une entreprise à garder la mémoire de ses relations commerciales. Le commercial prospecte, identifie un besoin, propose une offre et suit le résultat. Le responsable veut savoir quelles affaires peuvent aboutir et quel chiffre d’affaires a déjà été signé.

Un **Lead** est une piste commerciale. Un **Account** représente ici une entreprise. Un **Contact** désigne une personne dans cette entreprise. Une **Opportunity** représente une vente possible avec un montant, une étape et une date de clôture. Le **pipeline** regroupe les ventes en cours. Une prévision pondérée tient compte de leurs probabilités.

## Présentation en deux minutes

« J’ai choisi le cas d’une société de conseil informatique qui vend des prestations, des logiciels et du support. Son problème est simple. Quand les prospects et les relances sont dispersés, les commerciaux peuvent oublier une action et le responsable a du mal à estimer les ventes à venir.

J’ai conçu CRM Intelligent sur Salesforce. J’utilise les objets standard pour les prospects, les sociétés, les contacts, les ventes et les produits. J’ai ajouté deux objets pour gérer les objectifs par période et les comptes rendus structurés des échanges.

Quand un commercial crée un prospect, un Flow cherche le responsable de son pays. Un déclencheur Apex calcule ensuite un score. Par exemple, avec une entreprise, un téléphone, un courriel valide et un budget de douze mille, on arrive à cinquante-cinq points. Si l’achat est prévu sous trente jours, on passe à soixante-quinze. Le prospect devient prioritaire et une tâche est prévue pour le lendemain. Les critères sont visibles et les poids sont configurables.

Le commercial mène un entretien guidé, puis utilise la conversion Salesforce. Il vérifie les correspondances pour éviter de créer deux fois le même client. Il ajoute les produits et fait progresser l’opportunité. Une remise importante attire son attention. Une victoire déclenche l’accueil du client. En cas de perte, il doit renseigner le motif.

J’ai séparé les responsabilités techniques. Flow gère les actions métier. Apex calcule les scores et les indicateurs. Les composants Lightning présentent les résultats. Les droits des utilisateurs limitent les données visibles. J’ai préparé des tests Apex, des tests Jest et une intégration continue. Je distingue les contrôles exécutés localement des résultats qui doivent encore être mesurés dans une organisation Salesforce. »

## Comprendre l’architecture

L’écran Lightning est la partie visible. Un composant LWC est un petit élément d’interface composé de HTML, de JavaScript et parfois de CSS. Pour éditer une vente, le formulaire standard utilise Lightning Data Service. Pour calculer plusieurs indicateurs à la fois, le composant appelle une méthode Apex exposée avec `@AuraEnabled`.

Apex s’exécute sur les serveurs Salesforce. SOQL permet de lire les données. DML permet de créer ou de modifier des enregistrements. Le déclencheur LeadTrigger intervient avant l’enregistrement. Il transmet la liste des prospects au gestionnaire. Ce dernier appelle le calculateur, puis renseigne le score sur chaque fiche. Cette étape évite une seconde mise à jour.

Salesforce partage ses ressources entre plusieurs clients. Les limites d’exécution, appelées **Governor Limits**, empêchent une transaction de monopoliser ces ressources. Pour traiter deux cents prospects, on charge les règles une fois, puis on parcourt les fiches en mémoire.

## Difficultés rencontrées et solutions dans le code

| Difficulté | Solution retenue | Limite à connaître |
|---|---|---|
| Un score devient ancien sans modification de fiche | Traitement Apex nocturne qui réévalue les prospects ouverts | Le travail doit être programmé dans l’organisation |
| Un prospect redevient prioritaire | Recherche d’une tâche ouverte portant le même sujet | Une modification manuelle du sujet réduit cette protection |
| Deux écrans pourraient calculer des scores différents | La fiche et le déclencheur appellent LeadScoringService | Une modification des règles nécessite un recalcul des fiches existantes |
| Le calendrier commercial ne suit pas toujours le mois civil | Objectif rattaché à un vendeur et délimité par deux dates incluses | Éviter les périodes qui se chevauchent |
| Les utilisateurs ont des droits différents | Partage privé, rôles, jeux d’autorisations et requêtes en mode utilisateur | Vérifier aussi les droits déjà donnés par le profil |
| Une modification d’étape crée une action | Un Flow avant enregistrement calcule le risque. Un autre après enregistrement crée la tâche | Le risque lié à la date évolue lors d’une sauvegarde |
| La connexion à l’organisation est indisponible | Vérifications locales et procédure de déploiement contrôlée | La compilation, la couverture et la recette restent à confirmer |

## 45 questions et réponses

### Métier et modèle

**1. Pourquoi avoir choisi Salesforce ?** Les principales fiches de vente, la conversion, les activités et les rapports existent déjà. Je peux concentrer le développement sur les règles propres à l’entreprise.

**2. Qu’est-ce qu’une organisation Salesforce ?** C’est l’environnement d’une entreprise avec ses données, ses utilisateurs et sa configuration. Pour ce projet, je prévois un environnement de développement isolé.

**3. Quelle est la différence entre un objet et un enregistrement ?** L’objet définit la structure. Un enregistrement est une fiche concrète, par exemple une entreprise.

**4. Qu’est-ce qu’un champ personnalisé ?** Une information que j’ajoute à un objet. Le champ Estimated_Budget__c contient le budget annoncé par le prospect.

**5. Pourquoi garder les objets standard ?** Ils sont déjà reliés aux fonctions natives, par exemple le catalogue, les activités et les rapports.

**6. Pourquoi créer Sales_Target__c ?** Un vendeur peut avoir plusieurs objectifs, chacun avec un montant, une période et un statut. Un seul champ sur l’utilisateur ne suffit pas.

**7. Pourquoi Sales_Interaction__c en plus des tâches ?** Une tâche dit ce qu’il faut faire. Une interaction décrit un échange, son résultat et la prochaine action envisagée.

**8. Comment fonctionne une relation Lookup ?** Elle référence une autre fiche. Mon interaction pointe vers une entreprise et peut préciser un contact et une vente.

**9. Quand choisir Master-Detail ?** Quand l’enfant doit dépendre du parent pour le partage et la suppression. Ici, les objectifs et les interactions ont leur propre propriétaire.

**10. À quoi servent les campagnes ?** Elles suivent une action de prospection. CampaignMember enregistre la participation d’un prospect ou d’un contact.

### Qualification et vente

**11. Comment attribuer un prospect ?** Un Flow cherche un utilisateur actif dont le pays configuré correspond au pays du prospect. Sans correspondance, le propriétaire initial reste en place.

**12. Que signifie Hot ?** Le score atteint au moins 70 sur 100. C’est une priorité de contact. La décision de qualification reste humaine.

**13. Est-ce une intelligence artificielle ?** C’est un calcul déterministe fondé sur sept critères. Aucun modèle statistique n’est entraîné.

**14. Comment modifier le poids du budget ?** Dans les enregistrements du type de métadonnées Scoring Rule, je modifie Points sur Budget. Le seuil financier est distinct du poids.

**15. Comment éviter un score supérieur à 100 ?** Le service borne le résultat entre 0 et 100 après addition.

**16. Comment traiter la date du dernier échange ?** Un contact datant d’aujourd’hui ou des trente jours précédents rapporte cinq points. Une date future ne rapporte rien.

**17. Comment guider l’entretien ?** Un Screen Flow demande le budget, le besoin, le délai, le décideur, les notes et la décision finale.

**18. Que se passe-t-il lors de la conversion ?** Salesforce conserve le prospect converti et le relie à une entreprise, un contact et éventuellement une opportunité.

**19. Comment réduire les doublons ?** Je vérifie les alertes et les correspondances dans Convert. Je choisis les fiches existantes. Un test utilise les identifiants d’un compte et d’un contact existants.

**20. Peut-on convertir un prospect sans cocher Qualified ?** Oui, si l’utilisateur dispose du droit Convert Leads. La règle actuelle contrôle les informations au moment de cocher Qualified. Il faut expliquer cette limite.

**21. À quoi sert un catalogue de prix ?** Product2 décrit la prestation. Pricebook2 identifie le catalogue. PricebookEntry donne le prix de cette prestation dans le catalogue.

**22. Qu’est-ce qu’une ligne d’opportunité ?** OpportunityLineItem précise la prestation choisie, la quantité et le prix de vente pour cette affaire.

**23. Comment calculer le revenu attendu ?** Salesforce multiplie le montant par la probabilité. Une offre de 10 000 à 60 % donne 6 000 de revenu attendu.

**24. Comment expliquer le risque ?** Une affaire ouverte en retard ou avec une remise d’au moins 25 % passe au niveau élevé. Le niveau moyen commence à 10 % ou à sept jours de l’échéance.

**25. Que se passe-t-il en cas de victoire ou de perte ?** Une victoire active le client et prépare son accueil. Une perte exige un motif et peut générer une relance dans trente jours.

### Développement et automatisation

**26. Qu’est-ce qu’Apex ?** Le langage serveur de Salesforce. Ici, il calcule les scores, interroge les ventes et prépare les indicateurs.

**27. Qu’est-ce qu’un trigger ?** Un code appelé automatiquement lors d’une opération sur les fiches. LeadTrigger intervient avant création et modification.

**28. Pourquoi utiliser before ?** Je peux écrire le score sur la fiche en cours de sauvegarde sans refaire un update.

**29. Pourquoi un gestionnaire de trigger ?** Le déclencheur reste court. Le gestionnaire traite la liste et délègue le calcul au service.

**30. Donnez un exemple de SOQL.** `SELECT Id, Amount FROM Opportunity WHERE IsWon = true WITH USER_MODE` lit les ventes gagnées accessibles à l’utilisateur.

**31. Qu’est-ce que le DML ?** Ce sont des opérations comme insert et update. Le script de démonstration insère des listes entières.

**32. Comment respectez-vous les limites Salesforce ?** Je collecte les identifiants, je fais une requête groupée et je traite les résultats en mémoire. Je teste aussi une modification de 200 prospects.

**33. À quoi servent List, Set et Map ?** List conserve une suite de fiches. Set évite les valeurs répétées. Map permet de retrouver rapidement les objectifs d’un vendeur grâce à son identifiant.

**34. Comment éviter la récursion ?** Le calcul avant sauvegarde ne relance pas de DML. Le Flow Hot ne démarre qu’à l’entrée dans l’état prioritaire.

**35. Quand choisir Flow ?** Pour une règle métier lisible par un administrateur, comme la création d’une tâche, une notification ou un écran guidé.

**36. Quand choisir Apex ?** Pour un calcul réutilisable, un traitement en masse ou une agrégation sur des périodes variables.

**37. Pourquoi un traitement planifié ?** Le temps passe même si personne ne modifie une fiche. Un traitement Batch Apex découpe les recalculs en petits lots.

**38. Comment un LWC appelle-t-il Apex ?** Il importe une méthode exposée. Le décorateur `@wire` fournit les données ou une erreur. Le tableau du pipeline appelle sa méthode à la demande pour charger la suite.

**39. Pourquoi utiliser Lightning Data Service ?** Il réutilise les formulaires et les contrôles d’accès standard. Le tableau change l’étape avec un formulaire Salesforce.

**40. Comment éviter les relances répétées ?** Je recherche une tâche ouverte sur la même fiche. Pour les rappels quotidiens, je mémorise aussi la date déjà traitée.

### Sécurité, pilotage et qualité

**41. Quelle différence entre profil, rôle et jeu d’autorisations ?** Le profil donne une base. Le jeu d’autorisations ajoute des droits. Le rôle participe à la visibilité des fiches dans la hiérarchie.

**42. Comment protéger un champ sensible ?** Je règle la sécurité du champ et les droits sur l’objet. Les classes appliquent le partage et les requêtes vérifient les permissions de l’utilisateur.

**43. Comment mesurer la performance ?** Je divise les prospects convertis par tous les prospects. Pour le taux de gain, je divise les ventes gagnées par les ventes clôturées. Une vente ouverte ne fait pas baisser ce taux.

**44. Pourquoi deux chiffres différents pour les objectifs ?** L’accueil calcule le rapport entre les totaux en temps réel. Le rapport natif affiche une moyenne de pourcentages enregistrés lors du dernier traitement. Il faut comparer les périodes et la date du calcul.

**45. Comment prouvez-vous que cela fonctionne ?** Je présente les contrôles réellement exécutés, les tests Apex, les tests Jest et la recette dans une organisation de développement. Je donne un pourcentage de couverture uniquement après avoir lu le résultat Salesforce.

## Démonstration en dix minutes

| Minute | Manipulation | Explication à donner |
|---|---|---|
| 0 à 1 | Ouvrir CRM Intelligent puis Home | Montrer le pipeline et le chiffre gagné |
| 1 à 2 | Créer un prospect avec société, téléphone, courriel et budget de 12 000 | Montrer les 55 points et le propriétaire |
| 2 à 3 | Choisir Within 30 days | Expliquer le passage à 75 et la tâche pour demain |
| 3 à 4 | Lancer Qualify et compléter l’entretien | Distinguer score automatique et décision humaine |
| 4 à 5 | Utiliser Convert | Vérifier les correspondances et ouvrir la nouvelle affaire |
| 5 à 6 | Ajouter deux prestations à 1 250 et passer à Proposal | Montant de 2 500 et revenu attendu de 1 500 |
| 6 à 7 | Saisir une remise envisagée de 25 % et afficher Pipeline | Montrer le risque et le changement d’étape accessible au clavier |
| 7 à 8 | Passer à Closed Won | Vérifier le client actif, la notification et la tâche d’accueil |
| 8 à 9 | Essayer Closed Lost sur une autre affaire | Montrer le refus sans motif puis choisir Timing |
| 9 à 10 | Actualiser les indicateurs et ouvrir les rapports | Expliquer les droits de visibilité et la date du dernier calcul |

Avant l’entretien, vérifier les résultats dans [PROJECT_STATUS.md](../PROJECT_STATUS.md). Si l’organisation reste indisponible, présenter le code, les règles et les scénarios comme une revue technique. Éviter d’annoncer un déploiement, une capture ou une couverture non vérifiés.
