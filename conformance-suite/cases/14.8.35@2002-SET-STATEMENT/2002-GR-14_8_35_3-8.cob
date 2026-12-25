      *>--- conformance-case
      *> id: 2002-GR-14_8_35_3-8
      *> rules: [2002-GR-14.8.35.3-8, 2014-GR-14.9.35.3-9, 2002-FMT-14.8.35.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.35.3 GR8 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. C INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETREF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O1 USAGE OBJECT REFERENCE.
       01 O2 USAGE OBJECT REFERENCE.
       01 R1 USAGE OBJECT REFERENCE.
       01 R2 USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE C "NEW" RETURNING O1
           INVOKE C "NEW" RETURNING O2
           SET R1 R2 TO O1
           IF R1 = O1 AND R2 = O1
               DISPLAY "BOTH O1"
           ELSE
               DISPLAY "WRONG 1"
           END-IF
           SET R1 R2 TO O2
           IF R1 = O2 AND R2 = O2
               DISPLAY "BOTH O2"
           ELSE
               DISPLAY "WRONG 2"
           END-IF
           IF R1 NOT = O1
               DISPLAY "NOT O1"
           ELSE
               DISPLAY "WRONG 3"
           END-IF
           STOP RUN.
       END PROGRAM SETREF.
