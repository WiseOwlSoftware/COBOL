      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_28-p1
      *> rules: [2002-GR-8.3.1.1.1.28-p1, 2014-GR-8.3.1.1.1.28-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1.28 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYMCHR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET MY-ALPHA IS "A" "B" "C"
           SYMBOLIC CHARACTERS SYM-B IS 2 IN MY-ALPHA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(3).
       PROCEDURE DIVISION.
           MOVE SYM-B TO WS-X
           DISPLAY WS-X
           DISPLAY SYM-B
           IF WS-X = SYM-B
               DISPLAY "EQ"
           ELSE
               DISPLAY "NE"
           END-IF
           STOP RUN.
