      *>--- conformance-case
      *> id: 1985-GR-VII_2_7_4-6
      *> rules: [1985-GR-VII.2.7.4-6]
      *> flag: {kind: syntax, at: [85], why: "both entries and the EXTERNAL clause are in the program"}
      *> control: 1985-GR-VII_2_7_4-6-control
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.7.4 GR6: for an external file connector the
      *> PADDING CHARACTER clause: "If data-name-1 is specified, it
      *> must reference an external data item." Data-name-1 is an item
      *> of the Working-Storage Section without the EXTERNAL clause.
      *> The line marked << is the violation; the control
      *> 1985-GR-VII_2_7_4-6-control has a legal one there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85D9F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "E85D9F.DAT"
               ORGANIZATION IS SEQUENTIAL
<<             PADDING CHARACTER IS PAD-LOCAL.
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
