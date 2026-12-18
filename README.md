# Royal Farm

Flutter application locale de gestion d'elevage avicole, interface principalement en malagasy.

## Fonctions presentes dans cette base
- Fiches individuelles des volailles avec photo (galerie), sexe, race, date de naissance et notes.
- Journal par animal : ponte, vaccination, soins et vermifuge, avec champ de dose.
- Tableau de bord et calendrier mensuel de ponte avec total quotidien et mensuel.
- Sauvegarde JSON partageable et restauration après confirmation.
- Donnees locales via SharedPreferences.

## Construction Android
Prerequis : Flutter stable et Android SDK. Depuis la racine du projet :

```sh
flutter create --platforms=android --org com.royalfarm .
flutter pub get
flutter analyze
flutter build apk --release
```

APK attendu : `build/app/outputs/flutter-apk/app-release.apk`.

## Limites connues
- Le calendrier affiche les enregistrements de ponte, sans saisie d'une date passée (la date est celle de l'enregistrement).
- La sauvegarde JSON actuelle n'embarque pas les fichiers photo.
- La restauration remplace les listes locales après confirmation.
- Cette version doit encore être compilée et testée sur un appareil Android avant toute diffusion.
