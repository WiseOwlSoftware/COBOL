      *>--- conformance-case
      *> id: linage_footing_area_from_line_one_85
      *> rules: [1985-GR-VII.3.7.4-3]
      *> accept: [85]
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.7.4 GR3: integer-2, the line of the page body at
      *> which the footing area begins, "must be greater than zero", so
      *> 1 is the smallest legal value. The footing area is then the
      *> whole page body of 5 lines, and the first line written, at
      *> line 2, meets the end-of-page condition already
      *> (§1985:VII.4.7.4 GR18). Each of the three lines does.
      *> Fails if FOOTING AT 1 is refused, or if the footing area is
      *> only the last line of the body.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85D7A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "E85D7A.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  P
           LINAGE IS 5 LINES
               WITH FOOTING AT 1.
       01  P-R PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT P.
           MOVE "ONE1" TO P-R.
           WRITE P-R AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "END OF PAGE AFTER 1".
           MOVE "TWO2" TO P-R.
           WRITE P-R AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "END OF PAGE AFTER 2".
           MOVE "TRE3" TO P-R.
           WRITE P-R AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "END OF PAGE AFTER 3".
           CLOSE P.
           DISPLAY "CLOSED".
           STOP RUN.
