      *>--- conformance-case
      *> id: 2002-SR-14_1_2-1
      *> rules: [2002-SR-14.1.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.2 SR1 (Procedure division structure). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(6) VALUE "ABCDEF".
       01 WS-N PIC 9(3) VALUE 42.
       01  WS-N-E PIC ZZ9.
       PROCEDURE DIVISION.
           CALL "SUBP" USING WS-A WS-N
           DISPLAY WS-A
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       77 L-N PIC 9(3).
       01 L-A PIC X(6).
       01 L-R REDEFINES L-A.
          05 L-R1 PIC X(3).
          05 L-R2 PIC X(3).
       PROCEDURE DIVISION USING L-A L-N.
           DISPLAY L-R1
           DISPLAY L-R2
           ADD 1 TO L-N
           MOVE "XYZ" TO L-R2
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
