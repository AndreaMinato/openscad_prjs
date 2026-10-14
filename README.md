## Convenzioni

- Una cartella per progetto; dentro, il file `.scad` principale, `variants/` (pezzi da esportare) ed eventuali `images/`.
- La documentazione sta nel commento in testa a ogni `.scad`: cos'è, come si usa, note di stampa, stato.
- I parametri sono raggruppati per il Customizer di OpenSCAD (`/* [Gruppo] */`); il commento sopra o accanto a ogni parametro ne è la descrizione.
- Misure in millimetri. Il modello è centrato sull'origine.
- Gli STL esportati non si versionano (vedi `.gitignore`): si rigenerano dal `.scad`.

## Come usarli

### Anteprima live nel browser (`viewer/`)

Una pagina locale che mostra i `.scad` della repo in 3D e si aggiorna da sola
a ogni salvataggio. Usa il motore [OpenRSCAD](https://github.com/matthova/openrscad)
compilato in WebAssembly (`openrscad-engine`): niente da installare oltre a Node.

```bash
cd viewer
npm install      # la prima volta
npm run dev      # apre http://localhost:5174
```

- **File**: tutti i `.scad` nelle cartelle dei progetti, trovati da soli (anche quelli nuovi).
- **Live reload**: modifica il `.scad` nel tuo editor e salva: la pagina rifà il render mantenendo la vista.
- **Customizer**: parametri generati dai gruppi `/* [Gruppo] */` e dai commenti del file; quelli cambiati sono evidenziati, con "↺ default" per riportarli al valore del file. Restano salvati per file nel browser.
- **Variante**: applica una riga dei file in `variants/` (gli stessi di `export.sh`).
- **Scarica STL**: lo STL binario di quello che vedi.
- Sotto la vista: messaggi `echo`, warning ed errori.

Note: il render gira nel browser, un pannello 1×1 richiede meno di un secondo, un 4×4 con tutti i fori circa 15-20 s
(per lavorarci più veloce metti temporaneamente `vent_d = 0`).
OpenRSCAD è compatibile con OpenSCAD ma è un motore diverso: per gli STL definitivi `export.sh` usa OpenSCAD.

### File di varianti

`<progetto>/variants/<nome>.txt`, un pezzo per riga: nome dello STL e solo i
parametri che cambiano rispetto ai default del `.scad`. `qty=N` non va a OpenSCAD,
serve solo al riepilogo. `#` = commento.

```
# panel-snap-hinge/variants/copertura_27x41.txt
4x4_noLB        units_x=4 units_y=4 hinge_left=false hinge_bottom=false
1+20x4_noRB     units_x=1 extra_x=20 units_y=4 hinge_right=false hinge_bottom=false
4x4             units_x=4 units_y=4 qty=3
```

I file di varianti si versionano: sono la distinta di quello che hai stampato.

## Note di stampa (Bambu Studio)

Se lo slicing si ferma con **"Infill failed"**, imposta _Motivo superficie superiore_ su **Monotonic** invece di _Monotonic line_.
