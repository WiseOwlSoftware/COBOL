      *>--- conformance-case
      *> id: pb485-level-77-unnamed-ok
      *> rules: [2002-SR-13.14.2-2, 2014-SR-13.16.2-2, SR-13.16.3-2,
      *>    1985-SR-VI.5.2.1-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb485-level-77-unnamed:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB485NC-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC X(3) VALUE "ABC".
       77  W PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY V
           STOP RUN.
