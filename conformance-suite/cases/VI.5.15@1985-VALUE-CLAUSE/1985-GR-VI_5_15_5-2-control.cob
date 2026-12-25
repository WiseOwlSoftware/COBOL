      *>--- conformance-case
      *> id: 1985-GR-VI_5_15_5-2-control
      *> rules: [1985-GR-VI.5.15.5-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-GR-VI_5_15_5-2: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTHRUC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NUM PIC 99 VALUE 5.
           88  IN-RANGE VALUE 1 THRU 9.
       PROCEDURE DIVISION.
       P1.
           IF IN-RANGE DISPLAY "IN RANGE" ELSE DISPLAY "OUT OF RANGE".
           MOVE 10 TO WS-NUM.
           IF IN-RANGE DISPLAY "IN RANGE" ELSE DISPLAY "OUT OF RANGE".
           STOP RUN.
