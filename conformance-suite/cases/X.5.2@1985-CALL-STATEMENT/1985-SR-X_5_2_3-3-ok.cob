      *>--- conformance-case
      *> id: 1985-SR-X_5_2_3-3-ok
      *> rules: [1985-SR-X.5.2.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-X_5_2_3-3:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALGRP-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  GRP.
               10  FLD-A PIC X VALUE "A".
               10  FLD-B PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "CALGRPS-C" USING REC.
           STOP RUN.
       END PROGRAM CALGRP-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALGRPS-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC X(2).
       PROCEDURE DIVISION USING L.
       S-P.
           DISPLAY "IN".
           EXIT PROGRAM.
       END PROGRAM CALGRPS-C.
