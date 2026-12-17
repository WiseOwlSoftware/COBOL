      *>--- conformance-case
      *> id: 2002-GR-8_8_3_3-3
      *> rules: [2002-GR-8.8.3.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.3.3 GR3 (Concatenation expressions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONCAT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(6) VALUE "ABC" & "DEF".
       PROCEDURE DIVISION.
           DISPLAY WS-A
           DISPLAY "GH" & "IJ"
           IF WS-A = "AB" & "CDEF"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
