      *>--- conformance-case
      *> id: 2002-GR-14_8_22_3-7
      *> rules: [2002-GR-14.8.22.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.22.3 GR7 (INVOKE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CNT.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. BUMP.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  N-E PIC X.
       LINKAGE SECTION.
       01 N PIC 9.
       PROCEDURE DIVISION USING N.
           MOVE N TO N-E
           DISPLAY "IN " N-E.
           ADD 1 TO N.
           GOBACK.
       END METHOD BUMP.
       END FACTORY.
       END CLASS CNT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
       01  X-E PIC X.
       PROCEDURE DIVISION.
           MOVE X TO X-E
           DISPLAY "BEFORE " X-E.
           INVOKE CNT "BUMP" USING BY REFERENCE X.
           MOVE X TO X-E
           DISPLAY "OUT " X-E.
           STOP RUN.
       END PROGRAM MAIN.
