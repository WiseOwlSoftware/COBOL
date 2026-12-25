      *>--- conformance-case
      *> id: copy_after_a_parenthesis_and_a_space
      *> rules: [SR-7.2.3.3-2, 2014-SR-7.2.2.2-2, 2002-SR-7.1.2.2-2]
      *> accept: {from: 2002}
      *> files: [CPTHREE.cpy]
      *> source-format: fixed
      *>---
      *> The control of copy-directly-after-a-parenthesis: a space
      *> precedes the COPY statement, whose library text is the literal
      *> 3, so N is 3 times 10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPPARC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = ( COPY CPTHREE. ) * 10.
           IF N = 30 DISPLAY "THIRTY" ELSE DISPLAY "OTHER" END-IF.
           STOP RUN.
