      *>--- conformance-case
      *> id: record-size-counts-the-synchronized-filler-85
      *> rules: [1985-GR-VII.3.8.4-5]
      *> accept: [85]
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.8.4 GR5: the size of a record description is "the
      *> sum of the number of character positions in all elementary
      *> data items excluding redefinitions and renamings, plus any
      *> implicit FILLER due to synchronization." How many positions
      *> the implicit FILLER has is the implementor's, so the program
      *> shows no number: INSPECT counts the character positions of a
      *> group of the same description, the FILLER included
      *> (§1985:VI.5.13.4 GR8b), and the record read has as many. Its
      *> last item, END, stands behind the synchronized items, so it is
      *> at the end of the record. Fails if the size is the sum of the
      *> elementary items alone: the record is shorter than the group
      *> and loses its end. The FILLER is there only where the
      *> implementor generates one: with none, the two sizes are the
      *> same in any case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECSYNF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RECSYNF.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT G ASSIGN TO "RECSYNF.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           RECORD IS VARYING IN SIZE FROM 1 TO 60 CHARACTERS.
       01  R.
           05  A PIC X.
           05  B PIC S9(9) USAGE IS BINARY SYNCHRONIZED.
           05  C PIC X.
           05  D PIC S9(9) USAGE IS BINARY SYNCHRONIZED.
           05  E PIC X(3).
       FD  G
           RECORD IS VARYING IN SIZE FROM 1 TO 60 CHARACTERS
               DEPENDING ON L.
       01  G-R PIC X(60).
       WORKING-STORAGE SECTION.
       01  L PIC 99 VALUE 0.
       01  P PIC 99 VALUE 1.
       01  N PIC 99 VALUE 0.
       01  W.
           05  WA PIC X.
           05  WB PIC S9(9) USAGE IS BINARY SYNCHRONIZED.
           05  WC PIC X.
           05  WD PIC S9(9) USAGE IS BINARY SYNCHRONIZED.
           05  WE PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT W TALLYING N FOR CHARACTERS.
           OPEN OUTPUT F.
           MOVE "A" TO A.
           MOVE 1 TO B.
           MOVE "C" TO C.
           MOVE 2 TO D.
           MOVE "END" TO E.
           WRITE R.
           CLOSE F.
           OPEN INPUT G.
           READ G AT END DISPLAY "NO RECORD".
           IF L = N
               DISPLAY "THE SIZE COUNTS THE FILLER"
           ELSE
               DISPLAY "THE SIZE IS ANOTHER ONE".
           IF L > 3
               SUBTRACT 2 FROM L GIVING P.
           DISPLAY "[" G-R (P:3) "]".
           CLOSE G.
           STOP RUN.
