      *>--- conformance-case
      *> id: 2002-GR-14_8_27_3-7
      *> rules: [2002-GR-14.8.27.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.27.3 GR7 (PERFORM statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9(4) VALUE 3.
       01 C PIC 9(4) VALUE 0.
       01  C-E PIC ZZZ9.
       PROCEDURE DIVISION.
           PERFORM N TIMES
               ADD 1 TO C
               ADD 5 TO N
           END-PERFORM
           MOVE C TO C-E
           DISPLAY C-E
           MOVE -2 TO N
           MOVE 0 TO C
           PERFORM N TIMES
               ADD 1 TO C
           END-PERFORM
           MOVE C TO C-E
           DISPLAY C-E
           STOP RUN.
