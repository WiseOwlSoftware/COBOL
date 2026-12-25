      *>--- conformance-case
      *> id: g85-continuation-line-text-in-area-a-control
      *> rules: [1985-SR-IV.7.2.2-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of g85-continuation-line-text-in-area-a:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTAREABK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ABC PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-A
      -    BC.
           STOP RUN.
