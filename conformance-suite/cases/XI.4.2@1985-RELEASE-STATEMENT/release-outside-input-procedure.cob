      *>--- conformance-case
      *> id: release-outside-input-procedure
      *> rules: [1985-SR-XI.4.2.3-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: release-outside-input-procedure-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLOUT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "RLOUT.srt".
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
           MOVE ZERO TO SK.
<<         RELEASE SR.
           DISPLAY "DONE".
           STOP RUN.
