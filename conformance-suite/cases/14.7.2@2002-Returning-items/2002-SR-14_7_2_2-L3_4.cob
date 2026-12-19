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
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK:
      *> SRL3.4 governs only a receiving operand "described with the ANY
      *> LENGTH clause"; no item here has ANY LENGTH, so any compiler
      *> prints [HELLO] whatever it does with this rule; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-ARG PIC X(5) VALUE SPACES.
       PROCEDURE DIVISION.
           CALL "MIDP" USING W-ARG
           DISPLAY "[" W-ARG "]"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-ARG PIC X ANY LENGTH.
       PROCEDURE DIVISION USING L-ARG.
           CALL "SUBP" RETURNING L-ARG
           GOBACK.
       END PROGRAM MIDP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-RES PIC X ANY LENGTH.
       PROCEDURE DIVISION RETURNING L-RES.
           MOVE "HELLO" TO L-RES
           GOBACK.
       END PROGRAM SUBP.
