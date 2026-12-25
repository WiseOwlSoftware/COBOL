      *>--- conformance-case
      *> id: r85-move-of-an-index-data-item
      *> rules: [1985-SR-VI.6.19.3-4, 2002-SR-14.8.24.2-1,
      *>    2014-SR-14.9.24.2-1, SR-14.9.25.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: move-index-item-sender-control
      *>---
      *> §1985:VI.6.19.3 SR4: "An index data item must not appear as an
      *> operand of a MOVE statement." Here it is the sending operand;
      *> in move-index-item-sender it is the receiving one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C45.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IDX USAGE INDEX.
       01 N PIC 9(4) VALUE 1.
       01 M PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE IDX TO M.
           DISPLAY "DONE".
           STOP RUN.
