      *>--- conformance-case
      *> id: g85_bf11_02-control
      *> rules: [1985-SR-VI.5.8.3-13]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.8.3 SR13: "An INDEXED BY phrase is required if the
      *> subject of this entry, or an entry subordinate to this entry,
      *> is to be referenced by indexing." The program without the
      *> violation; the control of g85_bf11_02.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TAR.
           05  TA PIC X OCCURS 4 TIMES INDEXED BY IA.
       01  TNR.
           05  TN PIC X OCCURS 4 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IA TO 2.
           MOVE "B" TO TN (2).
           DISPLAY "DONE".
           STOP RUN.
