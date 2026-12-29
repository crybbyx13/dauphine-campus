# Dauphine Campus (v0.1)

Appli Flutter pour les étudiants de Dauphine :

- **Cours** : emploi du temps par jour (lun → sam), ajout d'un cours avec le bouton « + Cours », suppression en glissant vers la gauche (avec « Annuler »).
- **Sport** : un créneau suggéré par jour, calculé à partir des trous dans ton emploi du temps (20 min de marge autour des cours, priorité à 18 h). Si ta dernière nuit fait moins de 6 h 30, la séance du jour passe en version douce.
- **Sommeil** : heure de coucher conseillée selon ton premier cours du lendemain (8 h de sommeil, réveil 1 h 30 avant le cours), moyenne, dette de sommeil, graphique des 7 dernières nuits, ajout d'une nuit avec ressenti.

Les données restent sur le téléphone (shared_preferences). Au premier lancement, un emploi du temps et des nuits **d'exemple** sont chargés ; menu ⋮ de l'onglet Cours → « Tout effacer » pour partir de zéro, ou « Recharger les données d'exemple » pour revenir à l'état de départ.

## Lancer l'appli

1. Installer Flutter : https://docs.flutter.dev/get-started/install/macos
   (sur macOS 13, rester sur **Flutter 3.38.x** : les versions suivantes exigent macOS 14).
2. Dans ce dossier, générer les dossiers Android/iOS puis lancer :

```bash
flutter create . --project-name dauphine_campus --platforms=android,ios,web
flutter pub get
flutter run
```

`flutter create .` ne remplace pas les fichiers existants (lib/, test/).
Sans téléphone ni émulateur : `flutter run -d chrome`.

## Mise en ligne (GitHub Pages)

Chaque push sur `main` lance `.github/workflows/deploy.yml` : analyse, tests, puis publication du site.
À faire une seule fois : dans le dépôt GitHub, **Settings → Pages → Source : GitHub Actions**.

Projet étudiant indépendant, sans lien officiel avec l'université.

## Tests

```bash
flutter test
```

## Structure

```
lib/
  main.dart              navigation (3 onglets), thème, français
  models.dart            Course, SleepEntry, formatage des heures
  app_state.dart         état + sauvegarde locale
  sample_data.dart       données d'exemple
  logic/planner.dart     créneaux libres, suggestions sport, heure de coucher
  screens/               un écran par onglet
```
