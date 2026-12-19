      *>--- conformance-case
      *> id: SR-14_9_23_3-13
      *> rules: [SR-14.9.23.3-13]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.23.3 SR13 (INVOKE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.2.3 GR8) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. GRPCLS.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  LS-B-E PIC Z9.
       LINKAGE SECTION.
       01 LS-GRP.
          05 LS-A PIC X(3).
          05 LS-B PIC 9(2).
       PROCEDURE DIVISION USING LS-GRP.
           DISPLAY LS-A
           MOVE LS-B TO LS-B-E
           DISPLAY LS-B-E
           MOVE "XYZ" TO LS-A
           GOBACK.
       END METHOD SHOWIT.
       END FACTORY.
       END CLASS GRPCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GRPCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-GRP.
          05 WS-A PIC X(3) VALUE "ABC".
          05 WS-B PIC 9(2) VALUE 42.
       PROCEDURE DIVISION.
           INVOKE GRPCLS "SHOWIT" USING BY REFERENCE WS-GRP
           DISPLAY WS-A
           STOP RUN.
       END PROGRAM MAINPG.
