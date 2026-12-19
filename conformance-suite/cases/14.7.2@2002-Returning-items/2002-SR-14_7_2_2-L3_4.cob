      *>--- conformance-case
      *> id: 2002-SR-14_7_2_2-L3_4
      *> rules: [2002-SR-14.7.2.2-L3.4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.2.2 SRL3.4 (Returning items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 14.8.4.2 SR10 forbids an ANY LENGTH CALL RETURNING item, so
      *> MIDP's CALL RETURNING L-ARG is invalid. SRL3.4's permitted form
      *> needs a receiving item without ANY LENGTH; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-RES PIC X(5) VALUE SPACES.
       PROCEDURE DIVISION.
           CALL "SUBP" RETURNING W-RES
           DISPLAY "[" W-RES "]"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-RES PIC X(5).
       PROCEDURE DIVISION RETURNING L-RES.
           MOVE "HELLO" TO L-RES
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
