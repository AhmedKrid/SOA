# Rapport d'Évaluation du Projet - PartySnap

Ce document détaille comment le projet **PartySnap** répond point par point à la grille d'évaluation du mini-projet SOA.

## 1. Technologies XML /2
**Critère :** Utilisation de XML, XSD, XPath.

**Justification dans le projet :**
*   **XSD (XML Schema Definition) :** Le fichier `src/main/resources/xsd/party.xsd` définit strictement la structure des données pour les échanges SOAP (types complexes pour `Party`, `Guest`, requêtes et réponses).
*   **XML de Configuration :**
    *   `src/main/resources/META-INF/persistence.xml` : Configuration de JPA/Hibernate pour la base de données.
    *   `module.xml` : Configuration modulaire pour le pilote JDBC dans WildFly.
    *   `pom.xml` : Configuration Maven du projet (dépendances, plugins).
*   **SOAP Envelopes :** Les échanges avec les services web (`QRCodeService`, etc.) se font via des messages XML standardisés.

## 2. Compétences Techniques Basiques /2
**Critère :** Application des notions SOA, SOAP, REST.

**Justification dans le projet :**
*   **Architecture Orientée Services (SOA) :** L'application est découpée en services autonomes (`PartyService`, `GuestService`, `PhotoService`) exposés via différentes interfaces.
*   **Double Exposition :**
    *   **REST (`@Path`) :** Pour les opérations CRUD standard et l'interface mobile légère.
    *   **SOAP (`@WebService`) :** Pour les opérations métier plus formelles comme la validation de photos ou la génération sécurisée de QR Codes.

## 3. SOAP avec JAKARTA / JAXB /2
**Critère :** Cycle de vie d'un SW, implémentation JAX-WS.

**Justification dans le projet :**
*   **Implémentation :** Utilisation de Jakarta XML WS (`jakarta.jws.WebService`) et JAXB pour le mapping XML-Objet.
*   **Services SOAP Implémentés :**
    *   `QRCodeService` : Génère un QR Code unique pour une fête.
    *   `PhotoValidationService` : Service (simulé) pour valider la conformité des photos.
    *   `CountdownSyncService` : Synchronise le compte à rebours entre tous les invités.
*   **Contrat WSDL :** Les fichiers WSDL sont générés et accessibles (ex: `http://localhost:8080/partysnap/QRCodeService?wsdl`), définissant le contrat de service.

## 4. REST avec Base de Données (Excellence) /2
**Critère :** Service REST connecté à une BD (relationnelle/NoSQL) avec persistance.

**Justification dans le projet :**
*   **JAX-RS (Jakarta REST) :** Utilisation des annotations `@GET`, `@POST`, `@Path`, `@Produces` dans `com.partysnap.rest`.
*   **Connexion SQL Server :** Le backend se connecte à **Microsoft SQL Server** via JDBC.
*   **Persistance JPA/Hibernate :** Utilisation d'Entity Manager pour faire le lien entre les objets Java (`Party`, `Photo`) et les tables relationnelles. Le fichier `persistence.xml` est configuré avec le dialecte SQL Server.

## 5. Exploitation de CRUD /2
**Critère :** Opérations Create, Read, Update, Delete complètes.

**Justification dans le projet :**
*   **Implementation Complète :**
    *   **Create :** `POST /api/parties` (Créer une soirée), `POST /api/photos` (Uploader une photo).
    *   **Read :** `GET /api/parties/{id}` (Lire détails), `GET /api/photos/party/{id}` (Galerie).
    *   **Update :** `PUT /api/parties/{id}` (Mettre à jour infos soirée).
    *   **Delete :** `DELETE /api/parties/{id}` (Supprimer une soirée et ses invités en cascade).
*   **Cohérence :** Gestion des clés étrangères (une photo appartient à un invité qui appartient à une soirée) et transactions.

## 6. Interface Graphique /2
**Critère :** Remplacement de la console par une interface (JavaFX, Swing, Web, Android).

**Justification dans le projet :**
*   **Application Mobile (Flutter) :** Le dossier `frontend` contient une application mobile complète (Android/iOS).
*   **Fonctionnalités UI :**
    *   Écrans de création de soirée.
    *   Scanner de QR Code via caméra.
    *   Interface de prise de photo avec compte à rebours.
    *   Galerie partagée visuelle.
*   L'interface consomme directement les API REST exposées par le backend.

## 7. Vidéo Explicative /2
**Critère :** Architecture et choix technologiques.

**Support pour la vidéo :**
*   **Architecture :** Client Mobile (Flutter) <-> Serveur d'Application (WildFly) <-> Base de Données (SQL Server).
*   **Choix Technologiques (Justification) :**
    *   *WildFly* : Serveur robuste compatible Jakarta EE.
    *   *SQL Server* : SGBD d'entreprise performant.
    *   *SOAP* : Pour les contrats stricts (Validation, QR).
    *   *REST* : Pour la flexibilité de l'app mobile.

## 8. Choix du Sujet /2
**Critère :** Originalité et valeur ajoutée.

**Justification :**
*   **Sujet : PartySnap (Partage de photos événementiel éphémère).**
*   **Originalité :** Contrairement aux gestionnaires de tâches classiques, ce projet intègre des concepts temps réel (compte à rebours synchronisé), multimédia (upload/encodage photos Base64) et physique (scan QR Code).
*   **Complexité Métier :** Gestion d'un cycle de vie événementiel "Live" (Avant -> Pendant -> Après la fête).

## 9. Correspondance SW et Applications Réparties /2
**Critère :** Lien entre les concepts.

**Justification :**
*   **Couplage Faible :** Le client mobile ne connaît pas la logique interne du serveur (SQL, etc.), il ne connaît que l'interface (API Contract).
*   **Interopérabilité :** Le backend Java communique avec un frontend Flutter (Dart) via des standards universels (JSON/REST et XML/SOAP).
*   **Distribution :** Le serveur peut être déployé sur une machine (Cloud/Serveur dédié) et les clients sur des multiples terminaux mobiles distants.

---

### Résumé Technique
*   **Backend :** Java, Jakarta EE, Maven, WildFly 27.
*   **Data :** SQL Server 2022, Hibernate (JPA).
*   **Frontend :** Flutter (Dart).
*   **Protocoles :** REST (JSON), SOAP (XML).
