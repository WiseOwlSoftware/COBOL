      *>--- conformance-case
      *> id: 2014-SR-8_8_3_2-1-2-control
      *> rules: [2014-SR-8.8.3.2-1, 2002-SR-8.8.3.2-1, SR-8.8.3.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_8_3_2-1-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMIX-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
           MOVE "1" & "0" TO W
           DISPLAY W
           STOP RUN.
