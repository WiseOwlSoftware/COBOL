      *>--- conformance-case
      *> id: perform-varying-item-not-numeric
      *> rules: [2002-SR-14.8.27.2-2, 2014-SR-14.9.27.2-2,
      *>    SR-14.9.28.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: perform_varying_item_numeric
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.3 SR2 (§2014:14.9.27.2, §2002:14.8.27.2): "Each identifier
      *> shall reference a numeric elementary item described in the
      *> data division." P is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRFNNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P PIC X.
       01 C PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
<<       PERFORM VARYING P FROM 1 BY 1 UNTIL C = "Y"
               MOVE "Y" TO C
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
