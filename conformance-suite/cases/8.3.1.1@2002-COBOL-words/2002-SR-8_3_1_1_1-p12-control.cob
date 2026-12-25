      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_1-p12-control
      *> rules: [2002-SR-8.3.1.1.1-p12, 2014-SR-8.3.1.1.1-p12]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_3_1_1_1-p12:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTREF-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ITEM IS EXTERNAL AS "SHARED-ITEM" PIC X(5).
       PROCEDURE DIVISION.
           MOVE "HELLO" TO WS-ITEM
           DISPLAY WS-ITEM
           STOP RUN.
