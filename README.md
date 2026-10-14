# openscad_prjs

Progetti OpenSCAD parametrici per la stampa 3D.

## Progetti

| Progetto | Descrizione | Stato |
|---|---|---|
| [panel-pin-hinge](panel-pin-hinge/panel_pin_hinge.scad) | Pannello forato modulare su griglia da 5 cm, cerniere con perno in filamento da 1,75 mm. | v1, stampato: il perno entra stretto |
| [panel-snap-hinge](panel-snap-hinge/panel_snap_hinge.scad) | Stesso pannello con cerniere a clip C: si monta a pressione, nessun pezzo extra. | v2, geometria verificata, da stampare |

Le due versioni **non sono compatibili** tra loro.

![Giunto a clip](panel-snap-hinge/images/joint.png)

## Convenzioni

- Una cartella per progetto; dentro, il file `.scad` principale ed eventuali `images/`.
- La documentazione sta nel commento in testa a ogni `.scad`: cos'è, come si usa, note di stampa, stato.
- I parametri sono raggruppati per il Customizer di OpenSCAD (`/* [Gruppo] */`); il commento sopra o accanto a ogni parametro ne è la descrizione.
- Misure in millimetri. Il modello è centrato sull'origine.
- Gli STL esportati non si versionano (vedi `.gitignore`): si rigenerano dal `.scad`.

## Come usarli

- **OpenSCAD desktop**: apri il `.scad`, imposta i valori nel Customizer, Render (F6), esporta STL.
- **Online**, senza installare nulla: incolla il codice in [OpenSCAD Playground](https://www.devtoolsdaily.com/openscad/playground/).

Per i pannelli modulari: un STL per ogni variante (dimensione + lati con/senza cerniera).

## Note di stampa (Bambu Studio)

Se lo slicing si ferma con **"Infill failed"**, imposta *Motivo superficie superiore* su **Monotonic** invece di *Monotonic line*.
