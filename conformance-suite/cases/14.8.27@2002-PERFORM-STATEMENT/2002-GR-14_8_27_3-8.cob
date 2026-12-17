      *>--- conformance-case
      *> id: 2002-GR-14_8_27_3-8
      *> rules: [2002-GR-14.8.27.3-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.27.3 GR8 (PERFORM statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 5.
       01 C PIC 9 VALUE 0.
       01 I PIC 9 VALUE 1.
       01 T VALUE "00700".
          05 E PIC 9 OCCURS 5 TIMES.
       PROCEDURE DIVISION.
           PERFORM UNTIL N = 5
               ADD 1 TO C
           END-PERFORM
           DISPLAY "BEFORE " C
           PERFORM WITH TEST AFTER UNTIL N = 5
               ADD 1 TO C
           END-PERFORM
           DISPLAY "AFTER " C
           MOVE 0 TO N
           PERFORM WITH TEST BEFORE UNTIL N = 3
               ADD 1 TO N
           END-PERFORM
           DISPLAY "LOOP " N
           PERFORM UNTIL E (I) = 7
               ADD 1 TO I
           END-PERFORM
           DISPLAY "INDEX " I
           STOP RUN.
