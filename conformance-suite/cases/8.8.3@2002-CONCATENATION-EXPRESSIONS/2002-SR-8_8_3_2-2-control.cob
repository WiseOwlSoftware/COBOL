      *>--- conformance-case
      *> id: 2002-SR-8_8_3_2-2-control
      *> rules: [2002-SR-8.8.3.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_8_3_2-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAT161-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A  PIC X(161) VALUE
           "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" &
           "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" &
           "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB" &
           "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB".
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
