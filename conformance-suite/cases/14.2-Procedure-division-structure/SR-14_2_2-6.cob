      *>--- conformance-case
      *> id: SR-14_2_2-6
      *> rules: [SR-14.2.2-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.2.2 SR6 (Procedure division structure). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-IN  PIC 9(3) VALUE 21.
       01 WS-OUT PIC 9(3) VALUE 0.
       01  WS-OUT-E PIC ZZ9.
       01  WS-IN-E PIC ZZ9.
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING WS-IN RETURNING WS-OUT
           MOVE WS-OUT TO WS-OUT-E
           DISPLAY WS-OUT-E
           MOVE WS-IN TO WS-IN-E
           DISPLAY WS-IN-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-IN  PIC 9(3).
       01 L-OUT PIC 9(3).
       PROCEDURE DIVISION USING L-IN RETURNING L-OUT.
           COMPUTE L-OUT = L-IN * 2
           GOBACK.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
