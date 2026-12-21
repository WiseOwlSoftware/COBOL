      *>--- conformance-case
      *> id: SR-12_3_8_3-8
      *> rules: [SR-12.3.8.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR8 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:12.3.8.3 SR8) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE I1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 99.
       PROCEDURE DIVISION RETURNING R.
       END METHOD GETV.
       END INTERFACE I1.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE I1.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS I1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 99.
       PROCEDURE DIVISION RETURNING R.
           MOVE 42 TO R.
       END METHOD GETV.
       END OBJECT.
       END CLASS C1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1
           INTERFACE I1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OR1 USAGE OBJECT REFERENCE I1.
       01 V PIC 99.
       01  V-E PIC Z9.
       PROCEDURE DIVISION.
           INVOKE C1 "NEW" RETURNING OR1.
           INVOKE OR1 "GETV" RETURNING V.
           MOVE V TO V-E
           DISPLAY V-E.
           DISPLAY "SELF-INTERFACE OK".
           STOP RUN.
       END PROGRAM MAINP.
