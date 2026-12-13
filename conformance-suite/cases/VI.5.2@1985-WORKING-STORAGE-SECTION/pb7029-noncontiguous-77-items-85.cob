      *>--- conformance-case
      *> id: pb7029-noncontiguous-77-items-85
      *> rules: [1985-SR-VI.5.2.1-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.2.1, "Each of these items is defined in a separate data description entry which begins
      *> with the special level-number, 77. The following data clauses are required in each data description
      *> entry: 1. level-number 77 2. data-name 3. the PICTURE clause or the USAGE IS INDEX clause."
      *> Every 77-level entry below carries a data-name and a PICTURE (W-A, W-B, W-C), or USAGE IS INDEX
      *> (W-I); the optional clauses (VALUE, JUSTIFIED, SIGN, OCCURS-free) complete them.
      *> Expected: W-A "AB" (JUSTIFIED RIGHT moves "Q" to " Q" in two positions), W-B 25 plus 5 is 30,
      *> W-C -3 times 2 is -6, and the index data item takes 4 from the index-name of the table and gives
      *> it back: "W-I=4".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NONCONTIG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  W-A PIC XX JUSTIFIED RIGHT VALUE "AB".
       77  W-B PIC 99 VALUE 25.
       77  W-C PIC S99 SIGN LEADING SEPARATE VALUE -3.
       77  W-I USAGE IS INDEX.
       77  W-POS PIC 9.
       01  W-TAB.
           05  W-ENT PIC X OCCURS 6 TIMES INDEXED BY W-IX.
       01  W-OUT.
           05  W-EDIT PIC -99.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "W-A=" W-A.
           MOVE "Q" TO W-A.
           DISPLAY "W-A=" W-A.
           ADD 5 TO W-B.
           MOVE W-B TO W-EDIT.
           DISPLAY "W-B=" W-OUT.
           MULTIPLY 2 BY W-C.
           MOVE W-C TO W-EDIT.
           DISPLAY "W-C=" W-OUT.
           SET W-IX TO 4.
           SET W-I TO W-IX.
           SET W-IX TO 1.
           SET W-IX TO W-I.
           SET W-POS TO W-IX.
           IF W-POS = 4
               DISPLAY "W-I=4"
           ELSE
               DISPLAY "W-I BAD".
           STOP RUN.
