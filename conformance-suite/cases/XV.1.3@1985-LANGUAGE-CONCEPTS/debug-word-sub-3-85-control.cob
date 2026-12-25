      *>--- conformance-case
      *> id: debug-word-sub-3-85-control
      *> rules: [1985-GR-XV.1.3.2-p1]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of debug-word-sub-3-85: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGRSUB3C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SHOW PIC X(30).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE FOR DEBUGGING ON N-P.
       D-P.
<<         MOVE DEBUG-SUB-3 TO SHOW.
       END DECLARATIVES.
       M SECTION.
       M-P.
           PERFORM N-P.
           STOP RUN.
       N-P.
           DISPLAY "PERFORMED".
