      *>--- conformance-case
      *> id: 2002-SR-8_8_4_1_1-3
      *> rules: [2002-SR-8.8.4.1.1-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1 SR3 (Simple conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALNCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-SHORT   PIC X(3) VALUE "ABC".
       01  WS-LONG    PIC X(5) VALUE "ABC".
       01  WS-OTHER   PIC X(5) VALUE "ABD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-SHORT = WS-LONG
               DISPLAY "PADDED EQUAL"
           ELSE
               DISPLAY "PADDED NOT EQUAL"
           END-IF
           IF WS-SHORT NOT = WS-OTHER
               DISPLAY "DIFFERENT"
           ELSE
               DISPLAY "SAME"
           END-IF
           IF WS-LONG = "ABC  "
               DISPLAY "LITERAL EQUAL"
           ELSE
               DISPLAY "LITERAL NOT EQUAL"
           END-IF
           STOP RUN.
