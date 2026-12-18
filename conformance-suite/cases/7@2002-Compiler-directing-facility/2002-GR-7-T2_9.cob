      *>--- conformance-case
      *> id: 2002-GR-7-T2_9
      *> rules: [2002-GR-7-T2.9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7 Table 2 row 9 (Compiler directing facility). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>PROPAGATE OFF
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PROPTEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-A PIC 9(2) VALUE 7.
000600 01 WS-B PIC 9(2) VALUE 5.
000700 01 WS-C PIC 9(3) VALUE 0.
000800 PROCEDURE DIVISION.
000900 MAIN-PARA.
001000     ADD WS-A TO WS-B GIVING WS-C
001100     DISPLAY "SUM=" WS-C
001200     DISPLAY "PROPAGATE ACCEPTED"
001300     STOP RUN.
001400 END PROGRAM PROPTEST.
