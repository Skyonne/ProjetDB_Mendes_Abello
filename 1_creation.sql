DROP DATABASE IF EXISTS ctfdb;
CREATE DATABASE ctfdb;
USE ctfdb;

CREATE TABLE PAYS(
   code_pays CHAR(2),
   nom_pays VARCHAR(50) NOT NULL,
   PRIMARY KEY(code_pays)
);

CREATE TABLE DOMAINE(
   nom_domaine VARCHAR(50),
   PRIMARY KEY(nom_domaine)
);

CREATE TABLE PARTICIPANT(
   id_participant INT AUTO_INCREMENT,
   pseudo VARCHAR(50) NOT NULL,
   email VARCHAR(100) NOT NULL,
   mdp_hash CHAR(64) NOT NULL,
   date_inscription DATE NOT NULL,
   code_pays CHAR(2),
   PRIMARY KEY(id_participant),
   UNIQUE(pseudo),
   UNIQUE(email),
   FOREIGN KEY(code_pays) REFERENCES PAYS(code_pays)
);

CREATE TABLE JOUEUR(
   id_joueur INT AUTO_INCREMENT,
   id_participant INT NOT NULL,
   PRIMARY KEY(id_joueur),
   UNIQUE(id_participant),
   FOREIGN KEY(id_participant) REFERENCES PARTICIPANT(id_participant)
);

CREATE TABLE ORGANISATEUR(
   id_organisateur INT AUTO_INCREMENT,
   id_participant INT NOT NULL,
   PRIMARY KEY(id_organisateur),
   UNIQUE(id_participant),
   FOREIGN KEY(id_participant) REFERENCES PARTICIPANT(id_participant)
);

CREATE TABLE EQUIPE(
   id_equipe INT AUTO_INCREMENT,
   nom_equipe VARCHAR(50) NOT NULL,
   date_creation DATE NOT NULL,
   id_joueur INT NOT NULL,
   PRIMARY KEY(id_equipe),
   UNIQUE(nom_equipe),
   FOREIGN KEY(id_joueur) REFERENCES JOUEUR(id_joueur)
);

CREATE TABLE EVENEMENT(
   id_evenement INT AUTO_INCREMENT,
   nom_evenement VARCHAR(50) NOT NULL,
   description TEXT,
   date_heure_debut DATETIME NOT NULL,
   date_heure_fin DATETIME NOT NULL,
   id_organisateur INT NOT NULL,
   PRIMARY KEY(id_evenement),
   CHECK(date_heure_fin > date_heure_debut),
   FOREIGN KEY(id_organisateur) REFERENCES ORGANISATEUR(id_organisateur)
);

CREATE TABLE EPREUVE(
   id_epreuve INT AUTO_INCREMENT,
   titre VARCHAR(50) NOT NULL,
   enonce TEXT NOT NULL,
   difficulte VARCHAR(50) NOT NULL,
   points INT NOT NULL,
   flag_hash CHAR(64) NOT NULL,
   nom_domaine VARCHAR(50) NOT NULL,
   id_organisateur INT NOT NULL,
   id_evenement INT NOT NULL,
   PRIMARY KEY(id_epreuve),
   CHECK(difficulte IN ('facile', 'moyen', 'difficile')),
   CHECK(points > 0),
   FOREIGN KEY(nom_domaine) REFERENCES DOMAINE(nom_domaine),
   FOREIGN KEY(id_organisateur) REFERENCES ORGANISATEUR(id_organisateur),
   FOREIGN KEY(id_evenement) REFERENCES EVENEMENT(id_evenement)
);

CREATE TABLE INDICE(
   id_indice INT AUTO_INCREMENT,
   texte TEXT NOT NULL,
   cout INT NOT NULL,
   id_epreuve INT NOT NULL,
   PRIMARY KEY(id_indice),
   CHECK(cout >= 0),
   FOREIGN KEY(id_epreuve) REFERENCES EPREUVE(id_epreuve)
);

CREATE TABLE INSCRIPTION(
   id_inscription INT AUTO_INCREMENT,
   date_inscription_evt DATETIME NOT NULL,
   id_evenement INT NOT NULL,
   id_equipe INT NOT NULL,
   PRIMARY KEY(id_inscription),
   UNIQUE(id_evenement, id_equipe),
   FOREIGN KEY(id_evenement) REFERENCES EVENEMENT(id_evenement),
   FOREIGN KEY(id_equipe) REFERENCES EQUIPE(id_equipe)
);

CREATE TABLE SOUMISSION(
   id_soumission INT AUTO_INCREMENT,
   date_heure_soumission DATETIME NOT NULL,
   flag_propose VARCHAR(255) NOT NULL,
   est_valide BOOLEAN NOT NULL,
   id_epreuve INT NOT NULL,
   id_inscription INT NOT NULL,
   id_joueur INT NOT NULL,
   PRIMARY KEY(id_soumission),
   FOREIGN KEY(id_epreuve) REFERENCES EPREUVE(id_epreuve),
   FOREIGN KEY(id_inscription) REFERENCES INSCRIPTION(id_inscription),
   FOREIGN KEY(id_joueur) REFERENCES JOUEUR(id_joueur)
);

CREATE TABLE APPARTENIR(
   id_joueur INT,
   date_adhesion DATE NOT NULL,
   id_equipe INT NOT NULL,
   PRIMARY KEY(id_joueur),
   FOREIGN KEY(id_joueur) REFERENCES JOUEUR(id_joueur),
   FOREIGN KEY(id_equipe) REFERENCES EQUIPE(id_equipe)
);

CREATE TABLE DISQUALIFIER(
   id_inscription INT,
   motif TEXT NOT NULL,
   date_disqualif DATETIME NOT NULL,
   id_organisateur INT NOT NULL,
   PRIMARY KEY(id_inscription),
   FOREIGN KEY(id_inscription) REFERENCES INSCRIPTION(id_inscription),
   FOREIGN KEY(id_organisateur) REFERENCES ORGANISATEUR(id_organisateur)
);

CREATE TABLE DEBLOQUER(
   id_indice INT,
   id_inscription INT,
   date_deblocage DATETIME NOT NULL,
   PRIMARY KEY(id_indice, id_inscription),
   FOREIGN KEY(id_indice) REFERENCES INDICE(id_indice),
   FOREIGN KEY(id_inscription) REFERENCES INSCRIPTION(id_inscription)
);
