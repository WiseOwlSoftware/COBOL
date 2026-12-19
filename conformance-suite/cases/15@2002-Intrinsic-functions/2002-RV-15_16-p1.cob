      *>--- conformance-case
      *> id: 2002-RV-15_16-p1
      *> rules: [2002-RV-15.16-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.16 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LEN  PIC 99.
       01 WS-BIG  PIC X(30).
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(FUNCTION CURRENT-DATE) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           MOVE ALL "*" TO WS-BIG
           MOVE FUNCTION CURRENT-DATE TO WS-BIG
           IF WS-BIG(22:9) = SPACES
               DISPLAY "PADDED"
           ELSE
               DISPLAY "NOT PADDED"
           END-IF
           STOP RUN.
