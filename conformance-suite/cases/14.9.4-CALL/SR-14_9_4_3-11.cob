      *>--- conformance-case
      *> id: SR-14_9_4_3-11
      *> rules: [SR-14.9.4.3-11]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.4.3 SR11 (CALL statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.4.3 SR11) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "AAAAA".
       01 WS-B PIC X(5) VALUE "BBBBB".
       PROCEDURE DIVISION.
           CALL "SUBP" USING BY REFERENCE WS-A BY CONTENT WS-B
           DISPLAY WS-A
           DISPLAY WS-B
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA PIC X(5).
       01 LB PIC X(5).
       PROCEDURE DIVISION USING LA LB.
           MOVE LB TO LA
           MOVE "YYYYY" TO LB
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
