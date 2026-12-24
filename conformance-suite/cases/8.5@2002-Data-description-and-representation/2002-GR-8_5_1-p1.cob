      *>--- conformance-case
      *> id: 2002-GR-8_5_1-p1
      *> rules: [2002-GR-8.5.1-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.5.1 p1: "the clauses of the data description entries
      *> determine the specific representation of the data in storage".
      *> The representations are the implementor's. The value of an
      *> item does not depend on them: it is moved from usage display
      *> to usage computational, changed there, moved to an edited
      *> item, and compared with the item of usage display.
      *> A compiler that moves the representation in place of the
      *> value, or compares the two representations, displays another
      *> number or NOT EQUAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D-ITEM  PIC 9(4) VALUE 1234.
       01  C-ITEM  PIC 9(4) USAGE COMPUTATIONAL VALUE ZERO.
       01  E-ITEM  PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE D-ITEM TO C-ITEM
           ADD 1 TO C-ITEM
           MOVE C-ITEM TO E-ITEM
           DISPLAY E-ITEM
           SUBTRACT 1 FROM C-ITEM
           IF C-ITEM = D-ITEM
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
