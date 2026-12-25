      *>--- conformance-case
      *> id: 2002-SR-13_14_2-12-ok
      *> rules: [2002-SR-13.14.2-12, 2014-SR-13.16.2-12, SR-13.16.3-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-13_14_2-12:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEAS1-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5).
       01 WS-B SAME AS WS-A.
       PROCEDURE DIVISION.
           MOVE "HELLO" TO WS-B
           DISPLAY WS-B
           STOP RUN.
