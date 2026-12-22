      *>--- conformance-case
      *> id: 2002-DOC-B_1-68
      *> rules: [2002-DOC-B.1-68]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.2.3 GR5c with docs/conformance 2002-DOC-B.1-68:
      *> a function activated recursively without end exhausts the
      *> resource the implementation checks, and EC-PROGRAM-RESOURCES
      *> is set to exist.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. S07REC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-RESOURCES.
       D-PARA.
           DISPLAY "CAUGHT " FUNCTION EXCEPTION-STATUS.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
       >>TURN EC-PROGRAM-RESOURCES CHECKING ON
           MOVE FUNCTION S07REC() TO R.
           GOBACK.
       END FUNCTION S07REC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S07FNR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION S07REC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "START".
           MOVE FUNCTION S07REC() TO W.
           DISPLAY "UNREACHED".
           STOP RUN.
       END PROGRAM S07FNR.
