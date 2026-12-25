      *>--- conformance-case
      *> id: 2002-GR-8_5_2_6-2-ok
      *> rules: [2002-GR-8.5.2.6-2, 2014-GR-8.5.2.7-2, GR-8.5.2.8-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-GR-8_5_2_6-2: the arguments are numeric, so
      *> the function is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 PIC 9 VALUE 3.
       01 D2 PIC 9 VALUE 2.
       01 N PIC 9(4).
       01 NE PIC Z.
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION MAX(D1 D2) + 1
           MOVE N TO NE
           DISPLAY NE
           STOP RUN.
       END PROGRAM MAINPC.
