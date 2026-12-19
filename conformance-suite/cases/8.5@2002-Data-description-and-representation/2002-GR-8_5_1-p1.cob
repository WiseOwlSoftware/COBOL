      *>--- conformance-case
      *> id: 2002-GR-8_5_1-p1
      *> rules: [2002-GR-8.5.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1 p1 (Data description and representation). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: "the clauses of the data description entries
      *> determine the specific representation of the data in storage";
      *> only the value survives USAGE changes, so only values are
      *> portable; what the text leaves to the implementor, which this
      *> test does not show: "Each implementor shall provide a complete
      *> specification of the possible representations" leaves storage
      *> form open. BINARY and PACKED-DECIMAL depend on the
      *> architecture. The test DISPLAYs unedited numeric R-ITEM
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-3); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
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
