      *>--- conformance-case
      *> id: SR-12_3_8_3-3
      *> rules: [SR-12.3.8.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.3.8.3 SR3 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:12.3.8.3 SR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Dummy.
       END CLASS Dummy.
       IDENTIFICATION DIVISION.
       CLASS-ID. Box USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Greet.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-OUT PIC X(5).
       PROCEDURE DIVISION USING LS-OUT.
           MOVE "HELLO" TO LS-OUT
           GOBACK.
       END METHOD Greet.
       END FACTORY.
       END CLASS Box.
       IDENTIFICATION DIVISION.
       CLASS-ID. Wrapper.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Dummy
           CLASS Box
           CLASS DBox EXPANDS Box USING Dummy.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. DoRun.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-OUT PIC X(5).
       PROCEDURE DIVISION USING LS-OUT.
           INVOKE DBox "Greet" USING LS-OUT
           GOBACK.
       END METHOD DoRun.
       END FACTORY.
       END CLASS Wrapper.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Wrapper.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OUT PIC X(5).
       PROCEDURE DIVISION.
           INVOKE Wrapper "DoRun" USING WS-OUT
           DISPLAY WS-OUT
           STOP RUN.
       END PROGRAM MAINPROG.
