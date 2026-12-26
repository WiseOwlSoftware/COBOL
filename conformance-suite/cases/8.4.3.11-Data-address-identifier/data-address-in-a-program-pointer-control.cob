      *>--- conformance-case
      *> id: data-address-in-a-program-pointer-control
      *> rules: [GR-8.4.3.11.4-1, 2014-GR-8.4.2.11.3-1,
      *>    2002-GR-8.4.2.11.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of data-address-in-a-program-pointer: the same
      *> program with a data-pointer as the receiving item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DADDRPPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DP USAGE POINTER.
       01 PP USAGE PROGRAM-POINTER.
       01 X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           SET DP TO NULL.
           SET PP TO NULL.
           SET DP TO ADDRESS OF X.
           IF DP NOT = NULL DISPLAY "SET" END-IF.
           STOP RUN.
