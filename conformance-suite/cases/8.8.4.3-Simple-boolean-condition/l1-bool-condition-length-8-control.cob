      *>--- conformance-case
      *> id: l1-bool-condition-length-8-control
      *> rules: [2002-SR-8.8.4.1.2.2-1, 2014-SR-8.8.4.1.2.2-1,
      *>    SR-8.8.4.3.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of l1-bool-condition-length-8: the same program
      *> with a boolean item of length 1, which holds 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLEN8-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B8 PIC 1(8) VALUE B"00000001".
       01  B1 PIC 1 VALUE B"1".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF B1
               DISPLAY "TRUE"
           ELSE
               DISPLAY "FALSE"
           END-IF
           STOP RUN.
