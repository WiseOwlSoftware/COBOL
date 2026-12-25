      *>--- conformance-case
      *> id: reference-modifier-without-its-colon-85-control
      *> rules: [1985-SR-IV.4.2.1-7, SR-8.3.5-7, 2014-SR-8.3.2-7,
      *>    2002-SR-8.3.2-7]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of reference-modifier-without-its-colon-85: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOCOLON-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-S PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY W-S (2:3).
           STOP RUN.
