      *>--- conformance-case
      *> id: r85-picture-repetition-of-each-symbol
      *> rules: [1985-GR-VI.5.9.4-7, 1985-GR-VI.5.9.4-8,
      *>    1985-SR-VI.5.9.6-p1, 1985-GR-VI.5.9.4-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.4 GR7: "An unsigned nonzero integer which is
      *> enclosed in parentheses following the symbols 'A', ',', 'X',
      *> '9', 'P', 'Z', '*', 'B', '/', '0', '+', '-', or the currency
      *> symbol indicates the number of consecutive occurrences of the
      *> symbol." Every symbol of the list is repeated, and each item
      *> edits as its expansion does.
      *> AAA of "ABCD": ABC. 9,,9 of 12: 1,,2. XXX of "WXYZ": WXY. 999/
      *> of 45: 045/. 9PP of 700 is 700 when moved to ZZZ9. ZZZ9 and
      *> ***9 of 7. 9BB9, 9//9 and 9009 of 12. +++9 and $$$9 of 5, ---9
      *> of -5: the symbol stands before the digit, behind two spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85REPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC A(3).
       01  E2 PIC 9,(2)9.
       01  E3 PIC X(3).
       01  E4 PIC 9(3)/.
       01  N5 PIC 9P(2).
       01  E5 PIC ZZZ9.
       01  E6 PIC Z(3)9.
       01  E7 PIC *(3)9.
       01  E8 PIC 9B(2)9.
       01  E9 PIC 9/(2)9.
       01  EA PIC 90(2)9.
       01  EB PIC +(3)9.
       01  EC PIC -(3)9.
       01  ED PIC $(3)9.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABCD" TO E1.
           MOVE 12 TO E2.
           MOVE "WXYZ" TO E3.
           MOVE 45 TO E4.
           MOVE 700 TO N5.
           MOVE N5 TO E5.
           MOVE 7 TO E6 E7.
           MOVE 12 TO E8 E9 EA.
           MOVE 5 TO EB ED.
           MOVE -5 TO EC.
           DISPLAY "[" E1 "][" E2 "][" E3 "][" E4 "][" E5 "]".
           DISPLAY "[" E6 "][" E7 "][" E8 "][" E9 "][" EA "]".
           DISPLAY "[" EB "][" EC "][" ED "]".
           STOP RUN.
