# Game of Life (Common Lisp + GUI)

Implementacija Game of Life u Common Lispu s grafičkim sučeljem (LTK/Tk).

## Značajke
- GUI prikaz mreže ćelija (žive/mrtve)
- Start/Stop simulacije
- Korak po korak (Step)
- Čišćenje mreže (Clear)
- Nasumično popunjavanje (Random)
- Umetanje uzoraka (Glider, Blinker)
- Podesiva brzina simulacije
- Prikaz generacije i statistike

## Preduvjeti
Za pokretanje je potrebno:
- **SBCL** (Steel Bank Common Lisp)
- **Quicklisp**
- **Tcl/Tk**
- **LTK** (Lisp binding za Tk)

## Pokretanje (GUI)
U root direktoriju projekta pokreni: 

sbcl --load src/life-gui.lisp


