      *>--- conformance-case
      *> id: SR-14_9_23_3-17
      *> rules: [SR-14.9.23.3-17]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.23.3 SR17 (INVOKE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. DEMOCLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(2).
       PROCEDURE DIVISION USING P.
           DISPLAY "GOT " P.
       END METHOD SHOW.
       END FACTORY.
       END CLASS DEMOCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DEMOCLS.
       PROCEDURE DIVISION.
           INVOKE DEMOCLS "SHOW" USING BY CONTENT "AB".
           INVOKE DEMOCLS "SHOW" USING BY CONTENT "XY".
           STOP RUN.
       END PROGRAM INVTEST.
