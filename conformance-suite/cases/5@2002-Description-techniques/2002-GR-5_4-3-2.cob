      *>--- conformance-case
      *> id: 2002-GR-5_4-3-2
      *> rules: [2002-GR-5.4-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:5.4 GR3 (Description techniques). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 5.4 GR3b: with standard arithmetic an integer operand must equal
      * an intermediate data item with zeros right of the point. W-X - 2
      * is 2.00 (integer, subscript 2), then 1.50: not an integer, so
      * EC-BOUND-SUBSCRIPT is set (checking on, 2002 8.4.1.2.3 GR1b).
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTRULE.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-AREA VALUE "ABC".
          03 T-EL PIC X OCCURS 3.
       01 W-X PIC 9V99 VALUE 4.00.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY T-EL (W-X - 2)
           MOVE 3.50 TO W-X
           DISPLAY T-EL (W-X - 2)
           DISPLAY "NOT REACHED"
           STOP RUN.
