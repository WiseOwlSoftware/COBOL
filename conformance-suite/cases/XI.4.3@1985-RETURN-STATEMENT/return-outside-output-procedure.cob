      *>--- conformance-case
      *> id: return-outside-output-procedure
      *> rules: [1985-SR-XI.4.3.3-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: return-outside-output-procedure-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RTOUT.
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
<<         RETURN SW AT END CONTINUE END-RETURN.
           DISPLAY "DONE".
           STOP RUN.
