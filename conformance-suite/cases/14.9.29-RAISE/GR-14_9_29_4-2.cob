      *>--- conformance-case
      *> id: GR-14_9_29_4-2
      *> rules: [GR-14.9.29.4-2, 2014-GR-14.6.12.1.4-p2,
      *>    2014-SR-14.9.28.2-2, 2014-GR-14.9.28.3-2,
      *>    GR-14.6.13.1.5-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.29.4 GR2 (RAISE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. EXCLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RAISEPGM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE EXCLS.
       PROCEDURE DIVISION.
           INVOKE EXCLS "NEW" RETURNING OBJ
           DISPLAY "BEFORE"
           RAISE OBJ
           DISPLAY "AFTER"
           IF EXCEPTION-OBJECT = OBJ
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
       END PROGRAM RAISEPGM.
