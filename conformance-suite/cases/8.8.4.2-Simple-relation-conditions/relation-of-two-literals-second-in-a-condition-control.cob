      *>--- conformance-case
      *> id: relation-of-two-literals-second-in-a-condition-control
      *> rules: [SR-8.8.4.2.1-p7, 2014-SR-8.8.4.1.1-p6,
      *>    2002-SR-8.8.4.1.1-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of relation-of-two-literals-second-in-a-condition:
      *> the second relation condition has a data item for its first
      *> literal. Both are false.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M10RL2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 5.
       01  X PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
             IF A = 1 OR X = "B" DISPLAY "NO" END-IF
           DISPLAY "END"
           STOP RUN.
