      *>--- conformance-case
      *> id: 2002-SR-8_8_3_2-1-control
      *> rules: [2002-SR-8.8.3.2-1, SR-8.8.3.2-1, 2014-SR-8.8.3.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_8_3_2-1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CATMIX-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(4) VALUE "AB" & "CD".
       PROCEDURE DIVISION.
           DISPLAY WS-A
           STOP RUN.
