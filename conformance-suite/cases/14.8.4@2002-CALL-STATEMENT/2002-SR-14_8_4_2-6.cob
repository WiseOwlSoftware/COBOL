      *>--- conformance-case
      *> id: 2002-SR-14_8_4_2-6
      *> rules: [2002-SR-14.8.4.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR6 (CALL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPRG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BTAB.
          05 BB PIC 1(8) USAGE BIT OCCURS 2 TIMES.
       PROCEDURE DIVISION.
           MOVE B"00001111" TO BB(1)
           MOVE B"10100000" TO BB(2)
           CALL "SUBPRG" USING BY REFERENCE BB(2)
           IF BB(2) = B"11110000"
              DISPLAY "UPDATED"
           ELSE
              DISPLAY "NOT UPDATED"
           END-IF
           IF BB(1) = B"00001111"
              DISPLAY "FIRST INTACT"
           ELSE
              DISPLAY "FIRST CHANGED"
           END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPRG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-B PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING LS-B.
           IF LS-B = B"10100000"
              DISPLAY "MATCH"
           ELSE
              DISPLAY "NO MATCH"
           END-IF
           MOVE B"11110000" TO LS-B
           EXIT PROGRAM.
       END PROGRAM SUBPRG.
       END PROGRAM MAINPRG.
