      *>--- conformance-case
      *> id: optional-phrases-out-of-sequence-85
      *> rules: [1985-SR-IV.2.1-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: optional-phrases-out-of-sequence-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.2.1 p1: "Clauses that are optional must appear in the
      *> sequence shown if they are used." The format of the UNSTRING
      *> statement (§1985:VI.6.27.2) shows the POINTER phrase before the
      *> TALLYING phrase; the marked line writes them the other way.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQOPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(5) VALUE "QR,ST".
       01  B PIC X(2) VALUE SPACES.
       01  N PIC 9 VALUE 3.
       01  P PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P1.
           UNSTRING A DELIMITED BY "," INTO B
<<             TALLYING IN N WITH POINTER P.
           DISPLAY B.
           IF N = 4 AND P = 4 DISPLAY "N AND P".
           STOP RUN.
