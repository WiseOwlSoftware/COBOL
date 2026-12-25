      *>--- conformance-case
      *> id: e85-seq-write-advancing-zero-item
      *> rules: [1985-GR-VII.4.7.4-16]
      *> accept: [85]
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.7.4 GR16 c: "If integer-1 or the value of the data
      *> item referenced by identifier-2 is zero, no repositioning of the
      *> representation of the printed page is performed." LINAGE-COUNTER
      *> is the line at which the device is positioned within the page
      *> body (§1985:VII.3.7.4 GR9): it is 1 after OPEN, 3 after AFTER
      *> ADVANCING N with N = 2, and it stays 3 with N = 0, after and
      *> before the line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DADZ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "S7DADZ.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  F LINAGE IS 20 LINES.
       01  F-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  LC-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "LINE" TO F-R.
           WRITE F-R AFTER ADVANCING N LINES.
           MOVE LINAGE-COUNTER TO LC-E.
           DISPLAY "AFTER ADVANCING 2 " LC-E.
           MOVE 0 TO N.
           MOVE "LINE" TO F-R.
           WRITE F-R AFTER ADVANCING N LINES.
           MOVE LINAGE-COUNTER TO LC-E.
           DISPLAY "AFTER ADVANCING 0 " LC-E.
           MOVE "LINE" TO F-R.
           WRITE F-R BEFORE ADVANCING N LINES.
           MOVE LINAGE-COUNTER TO LC-E.
           DISPLAY "BEFORE ADVANCING 0 " LC-E.
           CLOSE F.
           STOP RUN.
