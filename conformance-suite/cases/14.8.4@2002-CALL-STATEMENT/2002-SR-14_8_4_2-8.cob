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
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BIT-TAB.
           05  B-ELEM PIC 1(8) USAGE BIT ALIGNED OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE B"00001111" TO B-ELEM (1)
           MOVE B"10100101" TO B-ELEM (2)
           MOVE B"00001111" TO B-ELEM (3)
           CALL "SUBP" USING BY REFERENCE B-ELEM (1 + 1)
                             BY CONTENT B-ELEM (3)
           IF B-ELEM (2) = B"11110000"
              DISPLAY "REF CHANGED"
           ELSE
              DISPLAY "REF UNCHANGED"
           END-IF
           IF B-ELEM (3) = B"00001111"
              DISPLAY "CONTENT KEPT"
           ELSE
              DISPLAY "CONTENT ALTERED"
           END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-A PIC 1(8) USAGE BIT.
       01  LK-B PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING LK-A LK-B.
       SUB-PARA.
           IF LK-A = B"10100101"
              DISPLAY "A IN OK"
           ELSE
              DISPLAY "A IN BAD"
           END-IF
           IF LK-B = B"00001111"
              DISPLAY "B IN OK"
           ELSE
              DISPLAY "B IN BAD"
           END-IF
           MOVE B"11110000" TO LK-A
           MOVE B"11111111" TO LK-B
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
