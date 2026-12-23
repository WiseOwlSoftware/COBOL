      *>--- conformance-case
      *> id: SR-7_2_1-p2-falsepath-control
      *> rules: [SR-7.2.1-p2, 2014-SR-7.2-p2]
      *> accept: {from: 2014}
      *> files: [FPLIB.cpy]
      *> source-format: fixed
      *>---
      *> The control of the SR-7_2_1-p2-falsepath tests: each element
      *> in the false path is syntactically correct (§2023:7.2.1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TMFPCTL.
       >>DEFINE X AS 1
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>IF X = 2
       COPY FPLIB.
       01 C-NUM CONSTANT FROM X.
       01 W-OPEN PIC X(4) VALUE "OPEN".
       >>END-IF
       PROCEDURE DIVISION.
           DISPLAY "CLOSED"
           STOP RUN.
