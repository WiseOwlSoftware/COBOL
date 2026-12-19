      *>--- conformance-case
      *> id: 2002-RV-15_16-p2
      *> rules: [2002-RV-15.16-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.16 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALNUMFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-Y   PIC X(25) VALUE ALL "*".
       01 WS-LEN PIC 99.
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE FUNCTION CURRENT-DATE TO WS-Y
           IF WS-Y (22:4) = SPACES
              DISPLAY "PADDED"
           ELSE
              DISPLAY "NOT PADDED"
           END-IF
           IF WS-Y (1:16) IS NUMERIC
              DISPLAY "DIGITS OK"
           ELSE
              DISPLAY "DIGITS BAD"
           END-IF
           MOVE FUNCTION LENGTH (FUNCTION CURRENT-DATE) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           STOP RUN.
