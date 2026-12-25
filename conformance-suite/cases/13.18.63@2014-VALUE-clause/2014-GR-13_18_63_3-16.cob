      *>--- conformance-case
      *> id: 2014-GR-13_18_63_3-16
      *> rules: [2014-GR-13.18.63.3-16, GR-13.18.63.4-16,
      *>    GR-13.18.63.4-14, 2014-GR-13.18.63.3-14]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2014:13.18.63.3 GR16 (VALUE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S44GR16.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> a) TO in range raises the capacity to subscript-2
       01 A-G.
           05 A-T PIC X OCCURS DYNAMIC CAPACITY IN A-C FROM 1 TO 6
           VALUE "a" FROM (1) TO (3).
      *> a) TO below the minimum never lowers the capacity
       01 B-G.
           05 B-T PIC X OCCURS DYNAMIC CAPACITY IN B-C FROM 2 TO 4
           VALUE "b" FROM (1) TO (1).
      *> b) no TO phrase: the expected capacity; VALUE subordinate
      *> to the OCCURS entry
       01 C-G.
           05 C-ROW OCCURS DYNAMIC CAPACITY IN C-C FROM 1 TO 5.
           10 C-X PIC X VALUE "c" FROM (1).
      *> more than one VALUE clause: the maximum
       01 D-G.
           05 D-ROW OCCURS DYNAMIC CAPACITY IN D-C FROM 1 TO 9.
           10 D-X PIC X VALUE "d" FROM (1) TO (7).
           10 D-Y PIC X VALUE "e" FROM (1) TO (4).
       01 E-G.
           05 E-ROW OCCURS DYNAMIC CAPACITY IN E-C FROM 1 TO 9.
           10 E-X PIC X VALUE "d" FROM (1) TO (2).
           10 E-Y PIC X VALUE "e" FROM (1) TO (8).
       01 N PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE A-C TO N  DISPLAY "A[" N "]"
           MOVE B-C TO N  DISPLAY "B[" N "]"
           MOVE C-C TO N  DISPLAY "C[" N "] " C-X (5)
           MOVE D-C TO N  DISPLAY "D[" N "]"
           MOVE E-C TO N  DISPLAY "E[" N "]"
           STOP RUN.
