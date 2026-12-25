      *>--- conformance-case
      *> id: r85-return-into-numeric-identifier-control
      *> rules: [1985-GR-XI.4.3.4-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-return-into-numeric-identifier: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7G08C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "R7ERIN".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  S-R.
           05  S-K PIC X.
           05  S-V PIC X(3).
       01  S-N PIC X(4).
       WORKING-STORAGE SECTION.
       01  W PIC X(4).
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       P1.
           SORT SF ON ASCENDING KEY S-K
               INPUT PROCEDURE IS IN-S
               OUTPUT PROCEDURE IS OUT-S.
           STOP RUN.
       IN-S SECTION.
       P1.
           MOVE "1234" TO S-R.
           RELEASE S-R.
       OUT-S SECTION.
       P1.
           RETURN SF INTO W AT END DISPLAY "EARLY END".
           DISPLAY "(" W ")".
