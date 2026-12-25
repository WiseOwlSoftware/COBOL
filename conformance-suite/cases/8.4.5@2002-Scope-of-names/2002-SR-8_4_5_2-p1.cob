      *>--- conformance-case
      *> id: 2002-SR-8_4_5_2-p1
      *> rules: [2002-SR-8.4.5.2-p1, 2014-SR-8.4.5.2-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: 2002-SR-8_4_5_2-p1-control
      *>---
      *> §2002:8.4.5.2 p1 (Scope of names). A refusal: the rule forbids
      *> line 14 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL2214 there; a compiler that accepts it fails. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       PROCEDURE DIVISION.
           CALL "INNERA"
           DISPLAY "BACK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERA.
       PROCEDURE DIVISION.
           DISPLAY "INNER"
           EXIT PROGRAM.
       END PROGRAM INNERA.
       IDENTIFICATION DIVISION.
<<     PROGRAM-ID. INNERA.
       PROCEDURE DIVISION.
           EXIT PROGRAM.
       END PROGRAM INNERA.
       END PROGRAM OUTERP.
