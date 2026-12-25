      *>--- conformance-case
      *> id: g2-invoke-literal1-numeric-control
      *> rules: [2002-SR-14.8.22.2-2, 2014-SR-14.9.22.2-2,
      *>    SR-14.9.23.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> g2-invoke-literal1-numeric:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INV02-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN.
           IF O NOT = NULL
               INVOKE O "NEW"
           END-IF.
           DISPLAY "COMPILED".
           STOP RUN.
       END PROGRAM G2INV02-C.
