      *>--- conformance-case
      *> id: GR-14_9_23_4-9
      *> rules: [GR-14.9.23.4-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.23.4 GR9 (INVOKE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS TESTCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "AAA".
       01 B PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
           INVOKE TESTCLS "CHK" USING A B
           INVOKE TESTCLS "CHK" USING A OMITTED
           INVOKE TESTCLS "CHK" USING A
           STOP RUN.
       END PROGRAM MAINPROG.

       IDENTIFICATION DIVISION.
       CLASS-ID. TESTCLS.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. CHK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC X(3).
       01 P2 PIC X(3).
       PROCEDURE DIVISION USING BY REFERENCE P1 OPTIONAL P2.
           IF P2 IS OMITTED
               DISPLAY P1 " P2 OMITTED"
           ELSE
               DISPLAY P1 " P2 " P2
           END-IF
           GOBACK.
       END METHOD CHK.
       END FACTORY.
       END CLASS TESTCLS.
