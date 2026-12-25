*>--- conformance-case
*> id: pb1467-variable-length-group-incompatible-relation
*> rules: [GR-8.8.4.2.1-13, GR-8.5.1.12.1-p1, GR-8.8.4.2.1-p6,
*>    2014-SR-8.8.4.1.1-12, 2014-GR-8.5.1.9-p1, 2014-GR-8.5.1.9-p2,
*>    SR-8.5.1.12.1-p2]
*> flag: {kind: syntax, at: {from: 2014}, why: "the two descriptions are in the text"}
*> control: pb1467-variable-length-group-incompatible-relation-control
*> source-format: free
*>---
      *> ISO 8.5.1.12.1 - "a variable-length group is not equivalent to an alphanumeric data item and may not
      *> undergo a comparison or a move operation, in either direction, explicitly or otherwise, unless the other
      *> operand is a compatible group." X1 is an elementary item, so the relation is refused (COBOL2492); before
      *> kb/Work PB1467 it compiled clean and aborted the run unit on a whole-group image G1 does not have. (A
      *> variable-length group is declarable only from COBOL-2014 - DYNAMIC LENGTH, 13.18.19.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1467-VLG-BAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 G1A PIC X(2) VALUE "AB".
          05 G1D PIC X DYNAMIC LENGTH.
       01 X1 PIC X(5).
       01 G2.
          05 G2A PIC X(2) VALUE "AB".
          05 G2D PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "CDE" TO X1 G1D G2D
           IF G1 = X1 *> <<
              DISPLAY "Y" ELSE DISPLAY "N" END-IF
           STOP RUN.
