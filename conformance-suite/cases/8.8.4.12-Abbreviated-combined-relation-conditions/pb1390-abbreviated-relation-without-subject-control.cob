      *>--- conformance-case
      *> id: pb1390-abbreviated-relation-without-subject-control
      *> rules: [2002-GR-8.8.4.2.4.3-1, 2014-GR-8.8.4.2.4.3-1,
      *>    GR-8.8.4.12.4-1, 2014-SR-8.8.4.2.4-1, SR-8.8.4.12.1-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb1390-abbreviated-relation-without-subject:
      *> the same program with the relation after the class condition
      *> stated in full. 1 is not 3, X is no digit, and 1 is less than
      *> 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOSUBJ-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC X VALUE "X".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A = 3 OR B IS NUMERIC OR A < 2
               DISPLAY "TRUE"
           ELSE
               DISPLAY "FALSE"
           END-IF
           STOP RUN.
