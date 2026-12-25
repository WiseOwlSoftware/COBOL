      *>--- conformance-case
      *> id: e85-linage-footing-beyond-body-control
      *> rules: [1985-GR-VII.3.7.4-3]
      *> accept: [85]
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.7.4 GR3: integer-2, the line of the page body at
      *> which the footing area begins, "must be greater than zero and
      *> not greater than integer-1". The body has 5 lines and the
      *> footing area begins at 5: the second line written, at line 5,
      *> meets the end-of-page condition and the first, at line 4, does
      *> not. The control of e85-linage-footing-beyond-body.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85D5C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "E85D5C.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  P
           LINAGE IS 5 LINES
               WITH FOOTING AT 5.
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
