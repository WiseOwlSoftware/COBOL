      *>--- conformance-case
      *> id: SR-14_2_2-1
      *> rules: [SR-14.2.2-1, 2014-SR-14.2.2-1, 2014-FMT-13.7.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR1 (Procedure division structure). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(4) VALUE "ABCD".
       01 WS-B PIC 9(3) VALUE 123.
       PROCEDURE DIVISION.
           CALL "SUBP" USING WS-A WS-B
           DISPLAY WS-A
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LK-B-E PIC ZZ9.
       LINKAGE SECTION.
       77 LK-B PIC 9(3).
       01 LK-A PIC X(4).
       01 LK-R REDEFINES LK-A.
          05 LK-R1 PIC X(2).
          05 LK-R2 PIC X(2).
       PROCEDURE DIVISION USING LK-A LK-B.
           DISPLAY LK-R1
           DISPLAY LK-R2
           MOVE LK-B TO LK-B-E
           DISPLAY LK-B-E
           MOVE "ZZ" TO LK-R2
           GOBACK.
       END PROGRAM SUBP.
