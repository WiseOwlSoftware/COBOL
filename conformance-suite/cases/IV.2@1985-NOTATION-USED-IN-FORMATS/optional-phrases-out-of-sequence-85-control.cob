      *>--- conformance-case
      *> id: optional-phrases-out-of-sequence-85-control
      *> rules: [1985-SR-IV.2.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of optional-phrases-out-of-sequence-85: the same
      *> program with the two phrases in the sequence of the format. One
      *> receiving item is acted upon, so N goes from 3 to 4; the first
      *> three characters QR, are examined, so P is 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQOPT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(5) VALUE "QR,ST".
       01  B PIC X(2) VALUE SPACES.
       01  N PIC 9 VALUE 3.
       01  P PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P1.
           UNSTRING A DELIMITED BY "," INTO B
               WITH POINTER P TALLYING IN N.
           DISPLAY B.
           IF N = 4 AND P = 4 DISPLAY "N AND P".
           STOP RUN.
