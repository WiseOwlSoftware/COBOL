      *>--- conformance-case
      *> id: 2002-GR-13_16_38_3-2
      *> rules: [2002-GR-13.16.38.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.3 GR2 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EDNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(4)V99 VALUE 1234.56.
       01 WS-NED PIC Z,ZZ9.99 USAGE NATIONAL.
       01 WS-AED PIC Z,ZZ9.99.
       PROCEDURE DIVISION.
           MOVE WS-NUM TO WS-NED
           MOVE WS-NUM TO WS-AED
           IF WS-NED = N"1,234.56"
               DISPLAY "NAT OK"
           ELSE
               DISPLAY "NAT BAD"
           END-IF
           IF WS-AED = "1,234.56"
               DISPLAY "ALP OK"
           ELSE
               DISPLAY "ALP BAD"
           END-IF
           STOP RUN.
