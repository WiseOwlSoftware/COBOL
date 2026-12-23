      *>--- conformance-case
      *> id: 2014-GR-14_9_44_3-7
      *> rules: [2014-GR-14.9.44.3-7]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.44.3 GR7 (UNSTRING statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r21 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D11.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NS PIC N(5) VALUE N"AB;CD".
       01 N1 PIC N(3).
       01 N2 PIC N(3).
       01 ND PIC N(2) VALUE N"**".
       01 S PIC X(9) VALUE "AB,,,CD,E".
       01 DL PIC X VALUE ",".
       01 X1 PIC X(3).
       01 X2 PIC X(3).
       01 D1 PIC X(3) VALUE "***".
       PROCEDURE DIVISION.
           UNSTRING NS DELIMITED BY N";" INTO N1 DELIMITER IN ND N2
           IF ND = N"; " AND N1 = N"AB " AND N2 = N"CD "
               DISPLAY "NAT OK"
           ELSE
               DISPLAY "NAT BAD"
           END-IF
           UNSTRING S DELIMITED BY ALL DL INTO X1 DELIMITER IN D1 X2
           DISPLAY "ALL [" X1 "][" D1 "][" X2 "]"
           STOP RUN.
