      *>--- conformance-case
      *> id: set-content-later-item-numeric-edited
      *> rules: [SR-14.9.39.3-31, 2014-SR-14.9.35.2-31]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: set-content-later-item-numeric-edited-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR31 (§2014:14.9.35.2 SR31): "If
      *> FARTHEST-FROM-ZERO or NEAREST-TO-ZERO is specified,
      *> identifier-14 shall reference a numeric data item", and format
      *> 15 repeats identifier-14. A is numeric; the second item, E, is
      *> numeric-edited. Fails if only the first item is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETLNE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 999.
       01  E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET CONTENT OF A E TO FARTHEST-FROM-ZERO
           IF A = 999 AND E = 999
               DISPLAY "BOTH SET"
           END-IF
           STOP RUN.
