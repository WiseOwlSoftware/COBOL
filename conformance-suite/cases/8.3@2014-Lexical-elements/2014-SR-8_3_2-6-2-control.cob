      *>--- conformance-case
      *> id: 2014-SR-8_3_2-6-2-control
      *> rules: [2014-SR-8.3.2-6, 2002-SR-8.3.2-6, SR-8.3.5-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_3_2-6-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTUNB-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
           REPLACE ==XX1== BY ==AAA==.
           DISPLAY XX1.
           STOP RUN.
