      *>--- conformance-case
      *> id: pb5203_add_giving_two_addends
      *> rules: [FMT-14.9.2.2, 2014-FMT-14.9.2.1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> ISO 14.9.2.2 Format 2 (and 1985 VI.6.6.2 Format 2) prints
      *> ADD {identifier-1 | literal-1} ... TO {identifier-2 |
      *> literal-2} GIVING, where only the word TO is optional: the
      *> braces make identifier-2 or literal-2 required (14.9.2.2;
      *> 5.2.6.3 "shall be explicitly specified"). So TO may be left
      *> out and the last operand before GIVING is then identifier-2.
      *> Each leg fails if an addend is dropped: A B GIVING D stores
      *> 5 + 7 = 12 (a lost B stores 5); A 1 TO B GIVING D stores
      *> 5 + 1 + 7 = 13; the literal leg 2 TO 3 GIVING D stores 5.
      *> The refused one-addend form is pb5203-add-giving-one-operand.
      *> Each sum is moved to an alphanumeric item to be displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5203A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 5.
       01 B PIC 9(3) VALUE 7.
       01 D PIC 9(3) VALUE 0.
       01 T PIC X(3).
       PROCEDURE DIVISION.
       P1.
           ADD A B GIVING D.
           MOVE D TO T.
           DISPLAY T.
           ADD A 1 TO B GIVING D.
           MOVE D TO T.
           DISPLAY T.
           ADD 2 TO 3 GIVING D.
           MOVE D TO T.
           DISPLAY T.
           STOP RUN.
