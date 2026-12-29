# ProTrainer-IV

ProTrainer-IV est un mod menu Lua pour GTA IV, exécuté via
[LuaModLoader](https://github.com/Zalgo-Dev/LuaModLoader). Il utilise les
natives du jeu : aucun `.asi`, aucun `.sco`, tout tourne dans le moteur Lua
du loader.

## Prérequis

- GTA IV **Complete Edition** (build 1.2.0.59, Steam/Rockstar).
- [LuaModLoader](https://github.com/Zalgo-Dev/LuaModLoader/releases) installé
  dans le dossier du jeu (voir sa documentation).

## Installation

1. Télécharge ce dépôt (**Code → Download ZIP**, ou `git clone`) et place le
   contenu dans un dossier `ProTrainer-IV` à l'intérieur du dossier `mods/`
   de LuaModLoader (à côté de `GTAIV.exe`), pour obtenir
   `mods/ProTrainer-IV/manifest.lua`.
2. Lance le jeu. Le mod démarre tout seul une fois en jeu
   (`autostart = true` dans le manifest).
3. Appuie sur **F4** pour ouvrir le menu.

## Contrôles

| Touche | Action |
| :--- | :--- |
| **F4** (ou LB + B à la manette) | Ouvrir / fermer le menu |
| **Haut / Bas** | Déplacer la sélection |
| **Gauche / Droite** | Ajuster une option (sliders, listes) |
| **Entrée** | Valider / activer |
| **Retour arrière** | Revenir au menu précédent / fermer |
| Souris | Survol, clic, molette (activable dans SETTINGS) |

## Fonctionnalités

- **PLAYER** : invincibilité, niveau de recherche, argent, vitesse, noclip,
  invisibilité, changement de modèle (dont les personnages de l'histoire)…
- **VEHICLE** : spawn (catalogue complet + véhicules sauvegardés), réparation,
  god mode, couleurs, livrées, cruise control…
- **WEAPON** : toutes les armes, munitions infinies, type de munitions
  (projectiles)…
- **TELEPORT** : lieux sauvegardés, téléportation aux points d'intérêt…
- **WORLD** : météo, heure, densité des peds/véhicules, HUD…
- **PED / OBJECT** : spawn de peds et d'objets (catalogue complet des objets
  du jeu).
- **MULTIPLAYER** : noms des joueurs, spectate, synchronisation météo/heure…
- **SETTINGS** : position, largeur et transparence du menu, contrôle souris.

## Structure du mod

```
ProTrainer-IV/
├── manifest.lua        -- déclaration du mod (autostart)
├── main.lua            -- boucle principale
├── menus.lua           -- arbre des menus
├── core/               -- config, état, moteur de menu, utilitaires
├── features/           -- une fonctionnalité par fichier
├── data/               -- catalogues, paramètres et sauvegardes
└── assets/             -- police Pricedown (header du menu)
```

La police du header est
[Pricedown](https://typodermicfonts.com/pricedown/) de Typodermic Fonts,
freeware, incluse non modifiée.
