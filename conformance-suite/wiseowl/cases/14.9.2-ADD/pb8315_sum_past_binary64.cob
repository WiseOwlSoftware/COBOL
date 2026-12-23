*>--- conformance-case
*> id: pb8315_sum_past_binary64
*> rules: [DOC-A.1-123, GR-14.9.2.4-4, GR-14.9.44.4-4]
*> accept: {from: 2014}
*> requires: [A.3-22]
*> source-format: free
*>---
      *> kb/Work PB8315: the carrier of the sum of an ADD or SUBTRACT statement (A.1 item 123).
      *>
      *> ISO 14.9.2.4 GR4 and 14.9.44.4 GR4 ask for "enough places" only when "none of the operands is described with usage"
      *> FLOAT-LONG and its like. The syntax rule on the composite counts the items after GIVING among the operands in the
      *> statement, so a FLOAT-LONG resultant leaves the precision to the implementor.
      *> WiseOwl COBOL forms the sum in binary64 when an addend, or every resultant, is such an item, and exactly otherwise:
      *> - in binary64 a sum past the range is the infinity;
      *> - an exact sum past the range is truncated into the resultant, whose largest finite value is 1.7976931348623157E+308.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8315SUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P FLOAT-BINARY-64 VALUE 1.7E+308.
       01 M FLOAT-BINARY-64 VALUE -1.7E+308.
       01 L FLOAT-LONG.
       01 B FLOAT-BINARY-64.
       01 N PIC 9(5).
       01 C1 PIC 9V99 VALUE 0.04.
       01 C2 PIC 9V99 VALUE 0.06.
       01 G1.
          02 X FLOAT-BINARY-64 VALUE 1.7E+308.
          02 Y FLOAT-LONG VALUE 1.7E+308.
          02 Z FLOAT-BINARY-64 VALUE 1.7E+308.
       01 G2.
          02 X FLOAT-BINARY-64 VALUE 1.7E+308.
          02 Y FLOAT-BINARY-64 VALUE 1.7E+308.
          02 Z FLOAT-LONG VALUE 1.7E+308.
       01 G3.
          02 X FLOAT-BINARY-64 VALUE -1.7E+308.
          02 Y FLOAT-BINARY-64 VALUE -1.7E+308.
          02 Z FLOAT-LONG VALUE -1.7E+308.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD P P GIVING L
           DISPLAY "01 " L
           ADD P P GIVING B
           DISPLAY "02 " B
           ADD P P GIVING N L
           DISPLAY "03 " L
           MOVE P TO L ADD P TO L
           DISPLAY "04 " L
           MOVE P TO B ADD P TO B
           DISPLAY "05 " B
           SUBTRACT P FROM M GIVING L
           DISPLAY "06 " L
           SUBTRACT P FROM M GIVING B
           DISPLAY "07 " B
           MOVE M TO L SUBTRACT P FROM L
           DISPLAY "08 " L
           MOVE M TO B SUBTRACT P FROM B
           DISPLAY "09 " B
           ADD CORRESPONDING G1 TO G2
           DISPLAY "10 " X IN G2
           DISPLAY "10 " Y IN G2
           DISPLAY "10 " Z IN G2
           SUBTRACT CORRESPONDING G1 FROM G3
           DISPLAY "11 " X IN G3
           DISPLAY "11 " Y IN G3
           DISPLAY "11 " Z IN G3
           ADD C1 C2 GIVING L
           DISPLAY "12 " L
           ADD C1 C2 GIVING B
           DISPLAY "13 " B
           STOP RUN.
