      *>--- conformance-case
      *> id: e85-seq-write-smallest-and-largest-record
      *> rules: [1985-GR-VII.4.7.4-8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.7.4 GR8: the number of character positions of the
      *> record "must not be larger than the largest or smaller than the
      *> smallest number of character positions allowed by the RECORD IS
      *> VARYING clause". The numbers 4 and 10 themselves are allowed:
      *> both records are written, and a READ gives their lengths back. A
      *> compiler that refuses a record at one of the limits shows
      *> another status or length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DWLM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "S7DWLM.DAT"
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           RECORD IS VARYING IN SIZE FROM 4 TO 10 CHARACTERS
               DEPENDING ON N.
       01  F-R PIC X(10).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       01  N PIC 9(2).
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "ABCDEFGHIJ" TO F-R.
           MOVE 4 TO N.
           WRITE F-R.
           DISPLAY "WRITE 4 " ST.
           MOVE "KLMNOPQRST" TO F-R.
           MOVE 10 TO N.
           WRITE F-R.
           DISPLAY "WRITE 10 " ST.
           CLOSE F.
           OPEN INPUT F.
           PERFORM P2 2 TIMES.
           CLOSE F.
           STOP RUN.
       P2.
           MOVE 0 TO N.
           READ F AT END DISPLAY "EARLY END".
           MOVE N TO N-E.
           DISPLAY N-E " " F-R (1:N).
