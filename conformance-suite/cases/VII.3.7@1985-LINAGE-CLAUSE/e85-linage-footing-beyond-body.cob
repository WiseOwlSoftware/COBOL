      *>--- conformance-case
      *> id: e85-linage-footing-beyond-body
      *> rules: [1985-GR-VII.3.7.4-3, 1985-SR-VII.3.7.3-3]
      *> flag: {kind: syntax, at: [85], why: "both integers are written in the clause"}
      *> control: e85-linage-footing-beyond-body-control
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.7.4 GR3: integer-2, the line of the page body at
      *> which the footing area begins, "must be greater than zero and
      *> not greater than integer-1". The body has 5 lines and the
      *> footing area begins at 6. The line marked << is the violation;
      *> the control e85-linage-footing-beyond-body-control has a legal
      *> one there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85D5F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "E85D5F.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  P
           LINAGE IS 5 LINES
<<             WITH FOOTING AT 6.
       01  P-R PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT P.
           MOVE "ONE1" TO P-R.
           WRITE P-R AFTER ADVANCING 3 LINES
               AT END-OF-PAGE DISPLAY "END OF PAGE AFTER 1".
           MOVE "TWO2" TO P-R.
           WRITE P-R AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "END OF PAGE AFTER 2".
           CLOSE P.
           DISPLAY "CLOSED".
           STOP RUN.
