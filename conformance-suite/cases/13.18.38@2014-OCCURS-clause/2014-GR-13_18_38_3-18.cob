      *>--- conformance-case
      *> id: 2014-GR-13_18_38_3-18
      *> rules: [2014-GR-13.18.38.3-18]
      *> accept: [2014]
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2014:13.18.38.3 GR18 (OCCURS clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> FILLER in a new element is initialized too (8.5.1.6.3.4, WITH FILLER).
      *> Elements 2 and 4 are referenced by no statement that creates
      *> them, and of element 3 only X is, so by §2014:8.5.1.6.3.4 the
      *> rest is "initialized as though" by INITIALIZE WITH FILLER ALL TO
      *> VALUE THEN TO DEFAULT. Fails if a FILLER keeps another content.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 T OCCURS DYNAMIC CAPACITY IN C FROM 1 INITIALIZED.
             10 X PIC X.
             10 FILLER PIC X(3) VALUE "-+-".
             10 FILLER PIC 99.
             10 Z PIC X.
       01 W PIC X(7).
       PROCEDURE DIVISION.
       MAIN.
           MOVE "A" TO X (3).
           MOVE T (3) TO W.
           DISPLAY "3[" W "]".
           MOVE T (2) TO W.
           DISPLAY "2[" W "]".
           SET C UP BY 1.
           MOVE T (4) TO W.
           DISPLAY "4[" W "]".
           STOP RUN.
