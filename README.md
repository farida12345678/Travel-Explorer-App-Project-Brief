# Travel Explorer 🌍

## 1. Présentation du projet

**Travel Explorer** est une application mobile développée avec Flutter permettant aux utilisateurs de découvrir différents pays du monde, de consulter leurs informations essentielles, de connaître leur météo actuelle et de comparer plusieurs destinations.

L'application facilite la découverte de destinations et permet d'enregistrer ses pays préférés dans une liste personnelle.

## 2. Fonctionnalités principales

- **Explorer les pays :** affichage des pays avec leurs drapeaux, noms et capitales.
- **Recherche :** rechercher un pays par son nom.
- **Filtrage :** filtrer les pays selon leur région géographique.
- **Détails d'un pays :** consulter sa capitale, sa région, sa population, sa monnaie et ses coordonnées GPS.
- **Météo :** consulter la température, la température ressentie, l'humidité et la vitesse du vent.
- **Favoris :** ajouter ou retirer des pays de ses favoris.
- **Mes voyages :** retrouver les destinations enregistrées.
- **Comparaison :** comparer deux pays selon leurs informations et leur météo.

## 3. Technologies utilisées

| Technologie | Utilisation |
|---|---|
| Flutter | Développement de l'application |
| Dart | Langage de programmation |
| REST Countries API | Récupération des informations des pays |
| Open-Meteo API | Récupération des données météorologiques |
| Provider | Gestion de l'état |
| SharedPreferences | Sauvegarde locale des favoris |
| HTTP | Communication avec les API |

## 4. Architecture du projet

```text
lib/
├── models/
│   ├── country.dart
│   └── weather.dart
├── providers/
│   └── country_provider.dart
├── services/
│   ├── country_service.dart
│   └── weather_service.dart
├── screens/
│   ├── country_detail_screen.dart
│   ├── my_trips_screen.dart
│   └── compare_countries_screen.dart
└── main.dart

test/
└── widget_test.dart
```

## 5. Installation et lancement

### Prérequis

- Flutter installé.
- Dart installé.
- Android Studio.
- Une connexion Internet.

### Installation

Cloner le dépôt :

```bash
git clone URL_DU_DEPOT
```

Accéder au projet :

```bash
cd travel_explorer
```

Installer les dépendances :

```bash
flutter pub get
```

### Configuration de la clé API

L'application utilise une clé API REST Countries.

Pour éviter d'intégrer cette clé directement dans le code source, elle est transmise au lancement avec une variable de compilation :

```bash
flutter run --dart-define=RC_API_KEY=VOTRE_CLE_API
```

Remplacer `VOTRE_CLE_API` par sa propre clé.

### Lancer sur Chrome

```bash
flutter run -d chrome --dart-define=RC_API_KEY=VOTRE_CLE_API
```

## 6. API utilisées

### REST Countries

Cette API permet de récupérer les informations des pays :

- Nom du pays.
- Drapeau.
- Capitale.
- Région.
- Population.
- Monnaie.
- Coordonnées géographiques.

Site : https://restcountries.com/

### Open-Meteo

Cette API permet de récupérer les données météorologiques à partir des coordonnées GPS d'un pays.

Informations récupérées :

- Température actuelle.
- Température ressentie.
- Humidité relative.
- Vitesse du vent.
- Code météorologique.

Site : https://open-meteo.com/

## 7. Tests

Les tests automatisés peuvent être exécutés avec :

```bash
flutter test
```

L'analyse statique du code peut être exécutée avec :

```bash
flutter analyze
```

## 8. Auteur

Projet réalisé dans le cadre d'un travail pratique de développement mobile avec Flutter.

**Nom du projet :** Travel Explorer  
**Version :** 1.0.0

## 9. Captures d'écran de l'application

### Écran Explorer
![Écran Explorer](screenshots/Explore.png)

### Détails d'un pays et météo
![Détails d'un pays](screenshots/detaille.png)

### Mes voyages
![Mes voyages](screenshots/My_Trip.png)

### Comparaison de deux pays
![Comparaison de pays](screenshots/Comparaison.png)
