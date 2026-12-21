      *>--- conformance-case
      *> id: SR-14_9_49_3-15
      *> rules: [SR-14.9.49.3-15]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.49.3 SR15 (USE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ERRCLS INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS ERRCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EOTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ERRCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE ERRCLS.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER EO ERRCLS.
       ERR-PARA.
           DISPLAY "CAUGHT"
           RESUME AT DONE-PARA.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           INVOKE ERRCLS "NEW" RETURNING OBJ
           RAISE OBJ
           DISPLAY "NOT CAUGHT"
           STOP RUN.
       DONE-PARA.
           DISPLAY "RESUMED"
           STOP RUN.
       END PROGRAM EOTEST.
