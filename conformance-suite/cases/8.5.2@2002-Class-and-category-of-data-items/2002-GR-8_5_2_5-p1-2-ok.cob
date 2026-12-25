      *>--- conformance-case
      *> id: 2002-GR-8_5_2_5-p1-2-ok
      *> rules: [2002-GR-8.5.2.5-p1, 2014-GR-8.5.2.5-p1, GR-8.5.2.6-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-GR-8_5_2_5-p1-2: the pointer is compared with
      *> NULL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRNUMC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P0 USAGE POINTER.
       PROCEDURE DIVISION.
           SET P0 TO NULL
           IF P0 = NULL
               DISPLAY "EQ"
           END-IF
           STOP RUN.
