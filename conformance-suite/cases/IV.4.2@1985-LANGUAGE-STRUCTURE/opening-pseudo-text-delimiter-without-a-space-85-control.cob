      *>--- conformance-case
      *> id: opening-pseudo-text-delimiter-without-a-space-85-control
      *> rules: [1985-SR-IV.4.2.1-8, 1985-SR-IV.4.2.1-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> opening-pseudo-text-delimiter-without-a-space-85: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSOPEN-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
       MAIN-PARA.
           REPLACE ==XX1== BY ==AAA==.
           DISPLAY XX1.
           STOP RUN.
