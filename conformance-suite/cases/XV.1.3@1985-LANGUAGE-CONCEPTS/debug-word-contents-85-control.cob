      *>--- conformance-case
      *> id: debug-word-contents-85-control
      *> rules: [1985-GR-XV.1.3.2-p1]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of debug-word-contents-85: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGRCONTC.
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
<<         MOVE DEBUG-CONTENTS TO SHOW.
       END DECLARATIVES.
       M SECTION.
       M-P.
           PERFORM N-P.
           STOP RUN.
       N-P.
           DISPLAY "PERFORMED".
