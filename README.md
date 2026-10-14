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

### Installazione (macOS)

```bash
brew install --cask openscad@snapshot
```

Usa la versione *snapshot*: ha il motore **Manifold**, molto più veloce della stabile 2021.01.
Attivalo in *Preferences → Advanced → 3D Rendering Backend → Manifold*.

### Anteprima locale (playground in locale)

1. Apri il `.scad` in OpenSCAD.
2. Attiva *Design → Automatic Reload and Preview*.
3. Modifica il file nel tuo editor (VS Code, ecc.): a ogni salvataggio OpenSCAD ricarica e aggiorna l'anteprima (F5).
4. *Window → Customizer* mostra i parametri come slider e caselle, raggruppati come nel codice.
5. Render completo (F6), poi *File → Export → STL*.

### Da riga di comando

Il binario è dentro l'app (verifica il nome esatto in `/Applications`):

```bash
alias openscad="/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD"
```

Esportare un STL con parametri diversi dai default:

```bash
openscad --backend=manifold -o pannello_4x4.stl \
  -D units_x=4 -D units_y=4 -D hinge_left=false -D hinge_bottom=false \
  panel-snap-hinge/panel_snap_hinge.scad
```

Anteprima PNG senza aprire la GUI:

```bash
openscad --backend=manifold --render --imgsize=1200,800 --viewall --autocenter \
  -o anteprima.png panel-snap-hinge/panel_snap_hinge.scad
```

I valori stringa vanno quotati così: `-D 'nome="valore"'`.

### Online

Senza installare nulla: incolla il codice in [OpenSCAD Playground](https://www.devtoolsdaily.com/openscad/playground/).

Per i pannelli modulari: un STL per ogni variante (dimensione + lati con/senza cerniera).

## Note di stampa (Bambu Studio)

Se lo slicing si ferma con **"Infill failed"**, imposta *Motivo superficie superiore* su **Monotonic** invece di *Monotonic line*.
