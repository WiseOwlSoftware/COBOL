      *>--- conformance-case
      *> id: 2014-GR-14_9_44_3-8
      *> rules: [2014-GR-14.9.44.3-8, GR-14.9.48.4-8,
      *>    2002-GR-14.8.44.3-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.44.3 GR8 (UNSTRING statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r21 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(6) VALUE "AB,,CD".
       01 A1 PIC A(3).
       01 A2 PIC A(3) VALUE "QQQ".
       01 A3 PIC A(3).
       01 NS PIC N(6) VALUE N"AB,,CD".
       01 N1 PIC N(3).
       01 N2 PIC N(3) VALUE N"QQQ".
       01 N3 PIC N(3).
       PROCEDURE DIVISION.
           UNSTRING S DELIMITED BY "," INTO A1 A2 A3
           DISPLAY "A [" A1 "][" A2 "][" A3 "]"
           UNSTRING NS DELIMITED BY N"," INTO N1 N2 N3
           IF N2 = SPACES AND N3 = N"CD " DISPLAY "N OK"
           ELSE DISPLAY "N BAD"
           END-IF
           STOP RUN.
