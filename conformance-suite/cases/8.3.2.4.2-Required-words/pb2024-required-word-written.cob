      *>--- conformance-case
      *> id: pb2024-required-word-written
      *> rules: [SR-8.3.2.4.2-1, SR-8.3.2.4.2-p1, GR-8.3.2.4.1-p2,
      *>    2014-SR-8.3.1.1.3.1-1, 2014-SR-8.3.1.1.3.1-p1,
      *>    2002-SR-8.3.1.1.3.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb2024-required-word-omitted: the MOVE
      *> statement with its keyword TO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2024RC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(4) VALUE "ABCD".
       01 WS-B PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE WS-A TO WS-B.
           DISPLAY WS-B.
           STOP RUN.
