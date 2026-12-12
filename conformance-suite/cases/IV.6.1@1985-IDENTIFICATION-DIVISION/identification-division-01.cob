      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IV_6_1_1-p1
      *> rules: [1985-GR-IV.6.1.1-p1]
      *> accept: [85]
      *>---
      *> §1985:IV.6.1.1 p1 (IDENTIFICATION DIVISION). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-06.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-IV.6.1.1-p1 / 1985-SR-IV.6.1.2-p1: PROGRAM-ID first,
      * then the optional paragraphs in the order of the format.
      * Expect: ID OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDPARAS.
       AUTHOR. A WRITER.
       INSTALLATION. A SHOP.
       DATE-WRITTEN. 1985-01-01.
       DATE-COMPILED. ANY TEXT.
       SECURITY. NONE.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "ID OK".
           EXIT PROGRAM.
       END PROGRAM IDPARAS.
      *>--- test
      *> id: 1985-SR-IV_6_1_2-p1
      *> rules: [1985-SR-IV.6.1.2-p1]
      *> portable: unverified
      *>---
      *> §1985:IV.6.1.2 p1 (IDENTIFICATION DIVISION). A refusal: the
      *> rule forbids line 7 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL2987 there; a compiler that accepts it
      *> fails. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-06.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-SR-IV.6.1.2-p1 REFUSAL: DATE-WRITTEN precedes AUTHOR,
      * against the order of presentation of the format.
      * Control: p05 (AUTHOR before DATE-WRITTEN).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDBAD.
       DATE-WRITTEN. 1985-01-01.
       AUTHOR. A WRITER.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "ID OK".
           STOP RUN.
      *>--- test
      *> id: pb5924-program-id-first-85
      *> rules: [1985-SR-IV.6.1.2-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.6.1.2 (cite.py: OK): "The name of the program must be given in the first paragraph"
      *> AUTHOR precedes PROGRAM-ID; the program name is not in the first paragraph: refused.
       IDENTIFICATION DIVISION.
       AUTHOR. SOMEONE.
       PROGRAM-ID. PIDFIRST.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "X".
           STOP RUN.
