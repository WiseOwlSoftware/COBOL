      *>--- conformance-case
      *> id: g2-exit-function-in-global-declarative
      *> rules: [2002-SR-14.8.13.2-2, 2014-SR-14.9.13.2-2]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: g2-exit-function-in-global-declarative-ok
      *> source-format: fixed
      *>---
      *> §2014:14.9.13.2 SR2 (§2002:14.8.13.2 SR2): the EXIT statement
      *> shall not be specified in a declarative procedure whose USE
      *> statement has the GLOBAL phrase. The control is the same
      *> program without GLOBAL. Fails if EXIT FUNCTION on the marked
      *> line is accepted in silence.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2EXN2F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
       DECLARATIVES.
       D1 SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON INPUT.
       D1-P.
<<         EXIT FUNCTION.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           MOVE 7 TO R
           EXIT FUNCTION.
       END FUNCTION G2EXN2F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXN2FD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION G2EXN2F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION G2EXN2F TO W.
           IF W = 7 DISPLAY "SEVEN".
           STOP RUN.
       END PROGRAM G2EXN2FD.
