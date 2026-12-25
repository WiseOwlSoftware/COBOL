      *>--- conformance-case
      *> id: pb511-externalized-name-not-unique
      *> rules: [SR-13.18.22.3-2, 2014-SR-13.18.22.2-2,
      *>    2002-SR-13.16.20.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb511-externalized-name-not-unique-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.22.3 SR2 (§2014:13.18.22.2 SR2, §2002:13.16.20.2
      *> SR2): "In the same source element, the externalized name of the
      *> subject of the entry that includes the EXTERNAL clause shall
      *> not be the same as the externalized name of any other entry
      *> that includes the EXTERNAL clause."
      *> The two data-names differ. The literal of the AS phrase gives
      *> both entries one externalized name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB511DUP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DUP-A IS EXTERNAL AS "PB511DUP" PIC X(3).
<<     01  DUP-B IS EXTERNAL AS "PB511DUP" PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
