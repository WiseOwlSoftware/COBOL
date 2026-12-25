      *>--- conformance-case
      *> id: 1985-GR-VII_2_7_4-6-control
      *> rules: [1985-GR-VII.2.7.4-6]
      *> accept: [85]
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.7.4 GR6: for an external file connector the
      *> PADDING CHARACTER clause: "If data-name-1 is specified, it
      *> must reference an external data item." Data-name-1 is an
      *> external item. The external file is written and read back. The
      *> control of 1985-GR-VII_2_7_4-6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85D9C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "E85D9C.DAT"
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS PAD-EXT.
       DATA DIVISION.
       FILE SECTION.
       FD  F IS EXTERNAL.
       01  F-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  PAD-LOCAL PIC X.
       01  PAD-EXT PIC X IS EXTERNAL.
       PROCEDURE DIVISION.
       P1.
           MOVE "*" TO PAD-LOCAL PAD-EXT.
           OPEN OUTPUT F.
           MOVE "ONE1" TO F-R.
           WRITE F-R.
           CLOSE F.
           MOVE SPACES TO F-R.
           OPEN INPUT F.
           READ F AT END DISPLAY "EARLY END".
           DISPLAY F-R.
           CLOSE F.
           STOP RUN.
