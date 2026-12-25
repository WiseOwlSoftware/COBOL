      *>--- conformance-case
      *> id: raise-alphanumeric-item
      *> rules: [2002-SR-14.8.28.2-2, 2014-SR-14.9.28.2-2,
      *>    SR-14.9.29.3-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: raise-alphanumeric-item-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSALN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         RAISE X.
           DISPLAY "DONE".
           STOP RUN.
