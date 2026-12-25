      *>--- conformance-case
      *> id: 1985-GR-III_2-p323-operands-85
      *> rules: [1985-GR-III.2-p323]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:III.2 p323: "A variable used in an arithmetic-expression
      *> must be a numeric elementary item." The variables here are such
      *> items: N of 5 and D1 of 3 (the two digits of the group G are
      *> items of their own). Expected: 5 + 1 = 6, 3 + 1 = 4.
      *> The control of 1985-GR-III_2-p323-alphanumeric-85 and
      *> 1985-GR-III_2-p323-group-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P323OP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N    PIC 99 VALUE 5.
       01  A    PIC X(2) VALUE "05".
       01  G.
           05  D1 PIC 9 VALUE 3.
           05  D2 PIC 9 VALUE 7.
       01  R    PIC 99.
       01  R-E  PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = N + 1.
           MOVE R TO R-E.
           DISPLAY "N + 1 =" R-E.
           COMPUTE R = D1 + 1.
           MOVE R TO R-E.
           DISPLAY "D1 + 1 =" R-E.
           DISPLAY "A " A " G " G.
           STOP RUN.
