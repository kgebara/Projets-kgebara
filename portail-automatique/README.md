# Portail automatique : module Passage

Automate séquentiel synchrone qui suit le passage d'un véhicule à travers deux faisceaux infrarouges, pour décider quand refermer un portail automatique.

- **Cadre :** cours d'automatisme, Mines Paris (ISUPFERE), juin 2026
- **Travail :** projet en équipes, mon équipe était responsable du module Passage
- **Outils :** Fizzim (diagrammes d'états), Verilog, Xilinx ISE / ISim
- **Compte rendu complet :** [CR_Portail_automatique_Passage.pdf](docs/CR_Portail_automatique_Passage.pdf)

## Le projet

Le portail s'ouvre par radio ou par une clef. Il est découpé en trois parties, chacune confiée à une équipe :

- **Barriere** : commande l'ouverture, la fermeture et le clignotant ;
- **Danger** : arrête le mouvement si un obstacle est détecté ;
- **Passage** : suit le véhicule une fois le portail ouvert, et envoie `Refermer` quand il est passé.

![Architecture du portail](docs/schemas/fig_architecture.png)

## Le module Passage

Le module regroupe l'automate `AutoPassage` et un temporisateur. Quand l'automate doit attendre, il envoie une impulsion `OnDelai`. Le temporisateur compte 10 périodes d'horloge, puis renvoie `finDelai`.

![Module Passage](docs/schemas/fig_module_passage.png)

## L'automate AutoPassage

Le sens de passage se déduit de l'ordre de coupure des faisceaux (1 = faisceau reçu, 0 = faisceau coupé) :

| Étape | Entrée d'un véhicule | Sortie d'un véhicule |
| --- | --- | --- |
| 1 | `detectBarriere` coupé : Entree | `detectInterne` coupé : Sortie |
| 2 | `detectInterne` coupé : PassageOK | `detectBarriere` coupé : PassageOK |
| 3 | Les deux faisceaux libres : DelaiOk | Les deux faisceaux libres : DelaiOk |
| 4 | Fin de la temporisation : Referme | Fin de la temporisation : Referme |

Si la séquence est perturbée, l'automate passe en Anomalie, attend que les deux faisceaux soient libres, puis lance une temporisation.

![Diagramme d'états AutoPassage](docs/schemas/fig_autopassage.png)

## Contenu du dossier

```
portail-automatique/
├── fizzim/
│   └── Autopassage.fzm        diagramme d'états (Fizzim)
├── verilog/
│   ├── Autopassage_V5.v       automate généré par fizzim.pl (version finale)
│   └── Passage.v              module d'intégration (automate + temporisateur)
└── docs/
    ├── CR_Portail_automatique_Passage.pdf
    └── schemas/               schémas en PNG et en .drawio (modifiables sur app.diagrams.net)
```

Le fichier Verilog de l'automate est généré automatiquement à partir du diagramme Fizzim : toute modification se fait dans le diagramme, jamais dans le `.v`.

Les modules fournis par l'enseignant (`Temporisateur`, `Diviseur`) et les modules des autres équipes ne sont pas inclus dans ce dépôt.

## Limites connues

En simulant la version finale (V5), on remarque plusieurs limites :

- Dans EtatInit, la transition vers Anomalie est vraie dès que les deux faisceaux sont libres : l'automate boucle entre EtatInit, Anomalie et DelaiAnomalie avant l'arrivée du véhicule.
- Entree et Sortie ne durent qu'un coup d'horloge : le deuxième faisceau doit être coupé au front suivant, ce qui n'est pas réaliste pour un vrai véhicule.
- En sortant de DelaiAnomalie, l'impulsion `OnDelai` arrive quand le temporisateur (non redéclenchable) se termine : la deuxième temporisation ne démarre pas.
- L'automate garde le nom de module `template` du modèle Fizzim, comme celui de l'équipe Danger, ce qui crée un conflit à l'intégration.

Pistes de correction : rester dans EtatInit tant que les faisceaux sont libres, rester dans Entree ou Sortie tant que le deuxième faisceau n'est pas coupé, décaler le relancement de la temporisation, et renommer le module `AutoPassage`.
