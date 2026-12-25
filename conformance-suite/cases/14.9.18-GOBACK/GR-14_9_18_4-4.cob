      *>--- conformance-case
      *> id: GR-14_9_18_4-4
      *> rules: [GR-14.9.18.4-4, GR-14.9.18.1-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.18.4 GR4 (GOBACK statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. GBCLS.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-RESULT PIC 9(3).
       PROCEDURE DIVISION RETURNING LS-RESULT.
       P-MAIN.
           MOVE 42 TO LS-RESULT
           GOBACK.
       P-AFTER.
           MOVE 99 TO LS-RESULT
           DISPLAY "AFTER GOBACK".
       END METHOD GETVAL.
       END FACTORY.
       END CLASS GBCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GBMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GBCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-VAL PIC 9(3) VALUE 0.
       01  WS-VAL-E PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE GBCLS "GETVAL" RETURNING WS-VAL
           MOVE WS-VAL TO WS-VAL-E
           DISPLAY "RESULT " WS-VAL-E
           DISPLAY "BACK IN CALLER"
           STOP RUN.
       END PROGRAM GBMAIN.
