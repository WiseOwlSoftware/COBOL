      *>--- conformance-case
      *> id: 2002-SR-14_8_14_2-1
      *> rules: [2002-SR-14.8.14.2-1, 2014-SR-14.9.14.2-1,
      *>    2002-FMT-14.8.14.1, 2014-FMT-14.9.14.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.14.2 SR1 (FREE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FREEPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-PTR  USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ALLOCATE 16 CHARACTERS RETURNING WS-PTR
           FREE WS-PTR
           IF WS-PTR = NULL
               DISPLAY "PTR IS NULL"
           ELSE
               DISPLAY "PTR NOT NULL"
           END-IF
           DISPLAY "FREE DONE"
           STOP RUN.
