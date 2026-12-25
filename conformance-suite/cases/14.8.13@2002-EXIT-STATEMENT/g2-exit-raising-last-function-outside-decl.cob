      *>--- conformance-case
      *> id: g2-exit-raising-last-function-outside-decl
      *> rules: [2002-SR-14.8.13.2-6, 2014-SR-14.9.13.2-6]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: g2-exit-raising-last-function-outside-decl-ok
      *> source-format: fixed
      *>---
      *> §2014:14.9.13.2 SR6 (§2002:14.8.13.2 SR6): "The LAST phrase may
      *> be specified only in a declarative procedure." The control
      *> holds the same statement in a declarative procedure. Fails if
      *> EXIT FUNCTION with LAST outside one is accepted in silence.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2EXN63F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC X(4).
       PROCEDURE DIVISION RETURNING LR.
           MOVE "GOOD" TO LR.
<<         EXIT FUNCTION RAISING LAST EXCEPTION.
       END FUNCTION G2EXN63F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXN63D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION G2EXN63F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION G2EXN63F TO W.
           DISPLAY W.
           STOP RUN.
       END PROGRAM G2EXN63D.
