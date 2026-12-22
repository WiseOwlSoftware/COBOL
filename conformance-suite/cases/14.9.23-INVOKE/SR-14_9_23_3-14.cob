      *>--- conformance-case
      *> id: SR-14_9_23_3-14
      *> rules: [SR-14.9.23.3-14, 2014-SR-14.9.22.2-14]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.23.3 SR14 (INVOKE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INCR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(3) VALUE 5.
       01  X-E PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE INCR "BUMP" USING X
           MOVE X TO X-E
           DISPLAY X-E
           STOP RUN.
       END PROGRAM INVTEST.
       IDENTIFICATION DIVISION.
       CLASS-ID. INCR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INCR.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. BUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(3).
       PROCEDURE DIVISION USING N.
           ADD 1 TO N
           GOBACK.
       END METHOD BUMP.
       END FACTORY.
       END CLASS INCR.
