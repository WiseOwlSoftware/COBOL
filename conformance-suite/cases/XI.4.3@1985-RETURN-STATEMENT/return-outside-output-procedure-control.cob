      *>--- conformance-case
      *> id: return-outside-output-procedure-control
      *> rules: [1985-SR-XI.4.3.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> return-outside-output-procedure:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RTOUT-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "RTOUT.srt".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SK PIC 9(4).
       WORKING-STORAGE SECTION.
       01 WS PIC X.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           CONTINUE.
           DISPLAY "DONE".
           STOP RUN.
