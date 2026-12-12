# AI_LOG.md

# Journal d'utilisation de l'intelligence artificielle

## Projet : Travel Explorer

Ce fichier présente les différentes interventions de l'intelligence artificielle utilisées pour accompagner le développement et l'amélioration de l'application mobile **Travel Explorer**.

## 1. Assistance au développement Flutter

L'intelligence artificielle a été utilisée pour :
- Comprendre et organiser la structure du projet Flutter.
- Expliquer le fonctionnement de certains widgets Flutter.
- Améliorer et corriger certaines parties du code.
- Faciliter la compréhension des méthodes et des propriétés utilisées dans l'application.

## 2. Intégration et utilisation de l'API REST

Une API REST a été intégrée afin de récupérer les informations des pays et de les afficher dans l'application.

**API utilisée :**
- Nom : Flagdex
- Endpoint : `https://flagdex.net/api/v1/countries.json`
- Format des données : JSON

L'assistance de l'IA a permis de :
- Comprendre le fonctionnement des requêtes HTTP.
- Récupérer les données provenant de l'API REST.
- Comprendre le traitement des données JSON.
- Corriger les problèmes rencontrés lors de la récupération des données.
- Améliorer l'intégration des informations des pays dans l'application Flutter.

## 3. Correction de l'affichage des drapeaux

Des corrections ont été apportées au chargement et à l'affichage des drapeaux des pays.

Les modifications comprennent :
- L'utilisation d'URL d'images PNG provenant de FlagCDN à partir du code ISO à deux lettres du pays.
- La correction des problèmes liés à l'affichage de certains drapeaux.
- L'ajout d'un indicateur de chargement avec `CircularProgressIndicator`.
- L'utilisation de `errorBuilder` pour afficher une icône de remplacement en cas d'erreur.
- L'utilisation de `BoxFit.contain` pour afficher les drapeaux sans les couper.

## 4. Modifications de l'interface utilisateur

L'interface de l'application a également été modifiée.

Les changements comprennent :
- La suppression de la barre de navigation inférieure (`bottomNavigationBar`).
- La suppression de la méthode `_bottomAction`, devenue inutile.
- Le maintien des accès aux fonctionnalités Comparer et Mes voyages dans la barre supérieure (`AppBar`).
- La conservation des fonctionnalités de recherche, de filtrage par région, de consultation des détails des pays et de gestion des favoris.

## 5. Compréhension et apprentissage du code

L'IA a également servi d'outil pédagogique pour expliquer plusieurs éléments du code, notamment :
- `Image.network()` : affichage d'une image depuis Internet.
- `BoxFit.contain` : adaptation de l'image sans déformation ni découpage.
- `errorBuilder` : gestion des erreurs de chargement.
- `loadingBuilder` : personnalisation de l'affichage pendant le chargement.
- `CircularProgressIndicator` : indication visuelle du chargement.

## 6. Rôle de l'intelligence artificielle

L'intelligence artificielle a été utilisée comme un outil d'assistance pour :
- Proposer des pistes de correction.
- Expliquer les erreurs et les fonctionnalités du code.
- Accompagner l'intégration de l'API REST.
- Améliorer l'affichage et l'organisation de l'interface.

Les modifications proposées ont été étudiées et intégrées dans le projet selon les besoins.

**Remarque :** l'IA a été utilisée comme aide au développement et à l'apprentissage. Elle ne remplace pas la compréhension, la vérification et les tests réalisés sur le projet.