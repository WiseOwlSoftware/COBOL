      *>--- conformance-case
      *> id: s14-compute-boolean-into-alphanumeric-ok
      *> rules: [2002-SR-14.8.7.2-2, 2014-SR-14.9.7.2-2, SR-14.9.8.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of s14-compute-boolean-into-alphanumeric:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CBALPH-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 1(4) VALUE B"1010".
       01 B PIC 1(4) VALUE B"0110".
       01 R PIC 1(4).
       01 NR PIC 9(4).
       01 XR PIC X(4).
       01 G.
          05 GB PIC 1(4).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = A B-AND B
           IF R = B"0010" DISPLAY "AND" END-IF
           STOP RUN.
