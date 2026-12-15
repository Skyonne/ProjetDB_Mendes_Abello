# Projet BDD - Plateforme de CTF Partie 1

XTI107 – Bases de données 1 (EFREI) · Sujet n°1 : CTF
Groupe : Baptiste MENDES et Charles ABELLO

## 1. MCD

<img width="1119" height="627" alt="MCDng" src="https://github.com/user-attachments/assets/220e7094-248e-4cca-a069-413105ebc431" />


Fichier source Looping : MCD_CTF_MENDES_ABELLO.loo

## 2. Choix de modélisation

INSCRIPTION en entité plutôt qu'en association S_INSCRIRE.

Les soumissions, les déblocages d'indices et les disqualifications dépendent de la participation d'une équipe à un événement. Nous avons choisi de créer une entité INSCRIPTION afin de pouvoir y rattacher directement ces trois éléments.

Une association S_INSCRIRE aurait naturellement empêché les doubles inscriptions grâce à son identifiant composé. Avec notre entité INSCRIPTION, une contrainte UNIQUE (id_equipe, id_evenement) permet d'obtenir le même résultat : une équipe peut participer à plusieurs événements, mais ne peut s'inscrire qu'une seule fois à chacun.

JOUEUR et ORGANISATEUR en entités reliées à PARTICIPANT plutôt qu'un attribut role.

Les données communes (pseudo, email, empreinte du mot de passe, date d'inscription et lien avec PAYS) sont centralisées dans PARTICIPANT. Séparer les rôles permet de réserver certaines actions aux joueurs, comme soumettre un flag, et d'autres aux organisateurs, comme créer un événement. Une contrainte de partition (exclusion et totalité) est nécessaire pour garantir que chaque participant possède exactement un rôle.

DISQUALIFIER rattachée à l'inscription plutôt qu'à l'équipe et à l'événement séparément.

Ce choix permet de disqualifier une équipe uniquement pour un événement auquel elle est inscrite. La cardinalité 0,1 du côté d'INSCRIPTION limite le nombre de disqualifications à une par inscription. L'association permet aussi de conserver la date, le motif et l'organisateur responsable de la disqualification.

DEBLOQUER rattachée à l'inscription plutôt qu'à l'équipe.

Le coût d'un indice doit être retiré du score de l'équipe pour un événement précis. Relier le déblocage à INSCRIPTION permet de l'associer à cette participation. L'unicité du couple (inscription, indice) empêche de débloquer deux fois le même indice pour une inscription. Il reste à vérifier que l'indice appartient bien à une épreuve du même événement.

SOUMISSION en entité, liée au joueur et à l'inscription.

Une entité indépendante permet de conserver plusieurs tentatives d'un même joueur pour une même épreuve. L'association APPARTENIR ne conserve que l'équipe actuelle du joueur. Rattacher chaque soumission à une inscription permet donc de conserver l'équipe au titre de laquelle elle a été effectuée, même si le joueur change ensuite d'équipe.

CAPITAINE distincte d'APPARTENIR.

Séparer les deux associations permet d'identifier le capitaine parmi les membres de l'équipe. Une contrainte d'inclusion est nécessaire pour garantir que le capitaine appartient bien à l'équipe qu'il dirige.

Le score et le classement non stockés.

Le score est calculé à partir des points des épreuves validées, comptées une seule fois par inscription, auxquels on retire le coût des indices débloqués. Les équipes disqualifiées sont exclues du classement de l'événement. En cas d'égalité, les dates de soumission et de déblocage permettent de déterminer quelle équipe a atteint son score en premier. Calculer ces informations à partir des données existantes permet d'éviter les redondances et les risques d'incohérence.

PAYS en entité (amélioration).

Nous avons choisi une entité indépendante pour standardiser les noms des pays, éviter les erreurs de saisie et faciliter les statistiques. Le pays reste facultatif pour chaque participant.

## 3. Justification de la 3FN

- 1FN (première forme normale) : chaque attribut contient une seule valeur et chaque entité possède un identifiant.
- 2FN (deuxième forme normale) : les attributs dépendent de la totalité de chaque clé. Par exemple, dans DEBLOQUER, date_deblocage dépend du couple (inscription, indice), et non d'un seul des deux éléments.
- 3FN (troisième forme normale) : les attributs non-clés ne dépendent pas les uns des autres de manière transitive. Par exemple, nom_pays dépend de code_pays et est stocké dans PAYS plutôt que dans PARTICIPANT. Les informations des domaines, des équipes et des événements sont également conservées dans leurs entités respectives.

L'attribut est_valide est conservé dans SOUMISSION car le sujet demande d'enregistrer le résultat de chaque tentative. Il permet de conserver le verdict obtenu au moment de la soumission.

## 4. Contraintes métier

Les règles suivantes doivent être garanties par les cardinalités, les contraintes du MCD ou les contrôles mis en place lors du développement de la base de données :

- Le pseudo et l'adresse email de chaque participant ainsi que le nom de chaque équipe sont uniques. Le nom du domaine est également unique.
- Une équipe ne peut s'inscrire qu'une seule fois à un même événement : UNIQUE (id_equipe, id_evenement) dans INSCRIPTION.
- Un participant est obligatoirement soit joueur, soit organisateur, mais jamais les deux.
- Une équipe compte entre 1 et 5 joueurs. Un joueur appartient au maximum à une équipe et le capitaine doit être membre de l'équipe qu'il dirige.
- Une soumission doit concerner une épreuve de l'événement associé à l'inscription, être effectuée par un membre de l'équipe au moment de la tentative et avoir lieu pendant l'événement.
- Un indice débloqué doit appartenir à une épreuve de l'événement associé à l'inscription.
- La date et l'heure de fin d'un événement doivent être postérieures à celles de début.
- La difficulté d'une épreuve est limitée à trois valeurs : facile, moyen ou difficile.
- Le mot de passe et le flag attendu sont stockés sous forme hachée. Le pays du participant reste facultatif.

# Partie 2:

## MLD

# Partie 2 :

## MLD

- **PAYS** = (code_pays CHAR(2), nom_pays VARCHAR(50));
- **DOMAINE** = (nom_domaine VARCHAR(50));
- **PARTICIPANT** = (id_participant COUNTER, pseudo VARCHAR(50), email VARCHAR(100), mdp_hash CHAR(64), date_inscription DATE, #code_pays*);
- **JOUEUR** = (id_joueur COUNTER, #id_participant);
- **ORGANISATEUR** = (id_organisateur COUNTER, #id_participant);
- **EQUIPE** = (id_equipe COUNTER, nom_equipe VARCHAR(50), date_creation DATE, #id_joueur);
- **EVENEMENT** = (id_evenement COUNTER, nom_evenement VARCHAR(50), description TEXT, date_heure_debut DATETIME, date_heure_fin DATETIME, #id_organisateur);
- **EPREUVE** = (id_epreuve COUNTER, titre VARCHAR(50), enonce TEXT, difficulte VARCHAR(50), points INT, flag_hash CHAR(64), #nom_domaine, #id_organisateur, #id_evenement);
- **INDICE** = (id_indice COUNTER, texte TEXT, cout INT, #id_epreuve);
- **INSCRIPTION** = (id_inscription COUNTER, date_inscription_evt DATETIME, #id_evenement, #id_equipe);
- **SOUMISSION** = (id_soumission COUNTER, date_heure_soumission DATETIME, flag_propose VARCHAR(255), est_valide LOGICAL, #id_epreuve, #id_inscription, #id_joueur);
- **APPARTENIR** = (#id_joueur, date_adhesion DATE, #id_equipe);
- **DISQUALIFIER** = (#id_inscription, motif TEXT, date_disqualif DATETIME, #id_organisateur);
- **DEBLOQUER** = (#id_indice, #id_inscription, date_deblocage DATETIME);

## MPD

### Règles garanties par le MPD

Certaines règles métier n'apparaissent pas dans le MLD. Nous avons pu les garantir directement en SQL :

- **Une équipe ne peut pas s'inscrire deux fois au même événement** : `UNIQUE(id_evenement, id_equipe)` dans INSCRIPTION.
- **La difficulté est limitée à trois valeurs** : `CHECK(difficulte IN ('facile', 'moyen', 'difficile'))` dans EPREUVE.
- **Un événement se termine après son début** : `CHECK(date_heure_fin > date_heure_debut)` dans EVENEMENT.
- **Les points sont positifs et le coût d'un indice n'est pas négatif** : `CHECK(points > 0)` dans EPREUVE et `CHECK(cout >= 0)` dans INDICE.
- **Le pseudo, l'email et le nom d'équipe sont uniques** : `UNIQUE` sur chacune de ces colonnes.
- **Un participant ne peut pas avoir deux fois le même rôle** : `UNIQUE(id_participant)` dans JOUEUR et dans ORGANISATEUR.
- **Les informations indispensables sont obligatoires** : `NOT NULL` sur toutes les colonnes, sauf le pays du participant et la description d'un événement, qui sont facultatifs.

### Règles NON garanties par le MPD

Ces règles portent sur plusieurs lignes ou plusieurs tables. Les contraintes `UNIQUE` et `CHECK` utilisées ici ne permettent pas de les vérifier :

- un participant est soit joueur, soit organisateur, mais jamais les deux ;
- une équipe compte entre 1 et 5 joueurs ;
- le capitaine est membre de l'équipe qu'il dirige ;
- une soumission concerne une épreuve de l'événement auquel l'équipe est inscrite, est faite par un membre de l'équipe et a lieu pendant l'événement ;
- un indice débloqué appartient à une épreuve de l'événement associé à l'inscription.

