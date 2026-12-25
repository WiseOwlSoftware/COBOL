      *>--- conformance-case
      *> id: compute-boolean-later-receiver-alphanumeric-ok
      *> rules: [SR-14.9.8.3-2, 2014-SR-14.9.7.2-2,
      *>    2002-SR-14.8.7.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of compute-boolean-later-receiver-alphanumeric:
      *> both receivers are boolean, and each gets the value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMPLRB-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 1(4) VALUE B"1010".
       01 B PIC 1(4) VALUE B"0110".
       01 R PIC 1(4) VALUE B"0000".
       01 S PIC 1(4) VALUE B"0000".
       01 X PIC X(4) VALUE "0000".
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R S = A B-AND B
           IF R = B"0010" AND S = B"0000" DISPLAY "R ONLY" END-IF
           IF R = B"0010" AND S = B"0010" DISPLAY "BOTH" END-IF
           STOP RUN.
