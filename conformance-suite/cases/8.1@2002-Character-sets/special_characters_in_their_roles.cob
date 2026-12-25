      *>--- conformance-case
      *> id: special_characters_in_their_roles
      *> rules: [2014-GR-8.1.2-T2.3, 2002-GR-8.1.2-T2.3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2014:8.1.2 Table 2 (§2002:8.1.2): the basic special
      *> characters, each in the role the table gives it: + - * / = as
      *> arithmetic operators and equal sign, $ as currency sign, < less
      *> than and > greater than.
      *> (12 / 4 + 5 - 1) * 2 is 14, edited by $ZZ9.99 as $ 14.00. 12 is
      *> less than 13 and greater than 11; a compiler that exchanges the
      *> two relations displays the wrong words.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARROLE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M PIC $ZZ9.99.
       01 N PIC 99 VALUE 12.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE M = (N / 4 + 5 - 1) * 2.
           DISPLAY "[" M "]".
           IF N < 13 DISPLAY "LESS" ELSE DISPLAY "WRONG".
           IF N > 11 DISPLAY "GREATER" ELSE DISPLAY "WRONG".
           IF N < 11 DISPLAY "WRONG" ELSE DISPLAY "NOT LESS".
           STOP RUN.
