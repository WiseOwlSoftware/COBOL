      *>--- conformance-case
      *> id: GR-14_8_3_3-2
      *> rules: [GR-14.8.3.3-2, GR-14.8.3.1-p3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> Fails if the returned reference is not that of the object
      *> the method returns.
      *> §2023:14.8.3.3 GR2 (Returning items). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. COUNTER INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS COUNTER.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. BUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           ADD 1 TO CNT
           SET R TO SELF
           GOBACK.
       END METHOD BUMP.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY CNT (1:)
           GOBACK.
       END METHOD SHOW.
       END OBJECT.
       END CLASS COUNTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS COUNTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C1 USAGE OBJECT REFERENCE COUNTER.
       01 C2 USAGE OBJECT REFERENCE COUNTER.
       PROCEDURE DIVISION.
           INVOKE COUNTER "NEW" RETURNING C1
           INVOKE C1 "BUMP" RETURNING C2
           INVOKE C2 "BUMP" RETURNING C1
           INVOKE C1 "SHOW"
           IF C1 = C2
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
       END PROGRAM MAINPROG.
