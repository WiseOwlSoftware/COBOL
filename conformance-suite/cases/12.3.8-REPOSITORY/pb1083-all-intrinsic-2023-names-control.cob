      *>--- conformance-case
      *> id: pb1083-all-intrinsic-2023-names-control
      *> rules: [SR-12.3.8.3-13]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of pb1083-all-intrinsic-2023-names:
      *> the item has a name that is no function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1083E3K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FIND-STRING-1 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
