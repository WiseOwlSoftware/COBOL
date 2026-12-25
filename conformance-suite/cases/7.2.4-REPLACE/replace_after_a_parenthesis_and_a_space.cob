      *>--- conformance-case
      *> id: replace_after_a_parenthesis_and_a_space
      *> rules: [SR-7.2.4.3-2, 2014-SR-7.2.3.2-2, 2002-SR-7.1.3.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of replace-directly-after-a-parenthesis: a space
      *> precedes the REPLACE statement, which puts 3 for QQ, so N is 3
      *> times 10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPPARC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = ( REPLACE ==QQ== BY ==3==. QQ) * 10.
           IF N = 30 DISPLAY "THIRTY" ELSE DISPLAY "OTHER" END-IF.
           STOP RUN.
