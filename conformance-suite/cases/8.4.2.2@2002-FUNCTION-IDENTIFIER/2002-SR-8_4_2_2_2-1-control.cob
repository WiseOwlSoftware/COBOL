      *>--- conformance-case
      *> id: 2002-SR-8_4_2_2_2-1-control
      *> rules: [2002-SR-8.4.2.2.2-1, 2014-SR-8.4.2.2.2-1,
      *>    SR-8.4.3.2.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_4_2_2_2-1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNRECV-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) VALUE "abcde".
       PROCEDURE DIVISION.
           MOVE "HELLO" TO WS-X.
           DISPLAY WS-X.
           STOP RUN.
