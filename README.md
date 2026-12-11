# 🌍 Explorateur de voyages

## 📌 Présentation du projet

**Explorateur de voyages** est une application mobile développée avec **Flutter et Dart**. Elle permet de consulter des informations sur différents pays à partir de données récupérées depuis une API REST.

Le projet a pour objectif de faciliter la découverte des pays grâce à leurs informations et à leurs drapeaux.

## 🛠️ Technologies utilisées

- **Flutter** : développement de l'interface de l'application.
- **Dart** : langage de programmation.
- **API REST Flagdex** : récupération des données des pays.
- **HTTP** : communication avec l'API.
- **Provider** : gestion de l'état de l'application.
- **Shared Preferences** : stockage local des préférences.
- **FlagCDN** : affichage des drapeaux au format PNG.

## 🌐 API utilisée

L'application récupère les données des pays depuis l'API Flagdex :

https://flagdex.net/api/v1/countries.json

Les données reçues sont au format JSON et sont traitées afin de les rendre utilisables dans l'application.

Les drapeaux sont affichés à partir d'images PNG fournies par FlagCDN.

## 📂 Organisation du projet

Le dossier `lib` contient les principaux fichiers de l'application :

- `models/` : définition des modèles de données, notamment le modèle Country.
- `services/` : communication avec l'API et récupération des données.
- `providers/` : gestion de l'état et des données de l'application.
- `screens/` : écrans de l'application.
- `widgets/` : composants réutilisables de l'interface.

## ⚙️ Installation et exécution

### 1. Prérequis

- Flutter installé.
- Dart installé.
- Android Studio ou un environnement compatible avec Flutter.
- Une connexion Internet pour récupérer les données depuis l'API.

### 2. Récupération du projet

```bash
git clone URL_DU_DEPOT
cd travel_explorer
```

### 3. Installation des dépendances

```bash
flutter pub get
```

### 4. Lancement de l'application

```bash
flutter run
```

## 🔧 Corrections et améliorations

Les dernières corrections apportées concernent principalement :

- La récupération des données depuis l'API Flagdex.
- Le traitement et l'extraction de la liste des pays depuis le JSON.
- La génération des URL des drapeaux au format PNG.
- La correction de l'affichage des drapeaux dans l'application.
- L'amélioration de la gestion des erreurs lors des requêtes HTTP.
- Le classement alphabétique des pays.

## 👩‍💻 Développement

Projet réalisé dans le cadre d'un travail de développement mobile avec Flutter.

**Nom du projet :** Explorateur de voyages  
**Technologies principales :** Flutter et Dart


## 📸 Aperçu de l'application

### 1. Explore – Découverte des pays

![Écran Explore](./screenshot/Explore.png)

### 2. Comparaison des pays

![Écran Comparaison](./screenshot/Comparaison.png)

### 3. Détails d'un pays

![Écran Détails](./screenshot/detaille.png)

### 4. My Trip – Mes voyages

![Écran My Trip](./screenshot/My_Trip.png)