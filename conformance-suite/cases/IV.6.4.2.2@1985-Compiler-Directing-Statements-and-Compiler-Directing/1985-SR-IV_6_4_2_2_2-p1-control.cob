      *>--- conformance-case
      *> id: 1985-SR-IV_6_4_2_2_2-p1-control
      *> rules: [1985-SR-IV.6.4.2.2.2-p1]
      *> accept: [85]
      *> files: [P05CPY]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-IV_6_4_2_2_2-p1: the same program with
      *> the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P06DNP-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A  PIC X(8) VALUE "ORIGINAL".
       PROCEDURE DIVISION.
       MAIN-P.
           COPY P05CPY. DISPLAY "DONE".
           STOP RUN.
