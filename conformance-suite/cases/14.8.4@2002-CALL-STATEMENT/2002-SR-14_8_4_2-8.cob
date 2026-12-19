      *>--- conformance-case
      *> id: 2002-SR-14_8_4_2-8
      *> rules: [2002-SR-14.8.4.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR8 (CALL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK: SR8
      *> governs identifier-3, the RETURNING item; the test has no
      *> RETURNING phrase and passes bit items only as identifier-2
      *> (USING), which SR6 governs; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BIT-TAB.
           05  B-ELEM PIC 1(8) USAGE BIT ALIGNED OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE B"00000000" TO B-ELEM (1)
           MOVE B"00000000" TO B-ELEM (2)
           MOVE B"00000000" TO B-ELEM (3)
           CALL "SUBP" RETURNING B-ELEM (1 + 1)
           END-CALL
           IF B-ELEM (2) = B"10100101"
              DISPLAY "RET STORED"
           ELSE
              DISPLAY "RET NOT STORED"
           END-IF
           IF B-ELEM (1) = B"00000000"
              DISPLAY "ELEM 1 KEPT"
           ELSE
              DISPLAY "ELEM 1 ALTERED"
           END-IF
           IF B-ELEM (3) = B"00000000"
              DISPLAY "ELEM 3 KEPT"
           ELSE
              DISPLAY "ELEM 3 ALTERED"
           END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-R PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION RETURNING LK-R.
       SUB-PARA.
           MOVE B"10100101" TO LK-R
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
