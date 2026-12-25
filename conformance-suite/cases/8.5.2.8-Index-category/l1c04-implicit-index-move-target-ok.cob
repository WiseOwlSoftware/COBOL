      *>--- conformance-case
      *> id: l1c04-implicit-index-move-target-ok
      *> rules: [GR-8.5.2.8-1, 2014-GR-8.5.2.7-1, 2014-SR-14.9.24.2-1,
      *>    2002-GR-8.5.2.6-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of l1c04-implicit-index-move-target: I1 takes USAGE
      *> COMPUTATIONAL from its group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C04KC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G USAGE COMPUTATIONAL.
          05 I1 PIC 9(4).
          05 I2 PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 5 TO I1.
           IF I1 = 5 DISPLAY "OK" ELSE DISPLAY "BAD" END-IF.
           STOP RUN.
