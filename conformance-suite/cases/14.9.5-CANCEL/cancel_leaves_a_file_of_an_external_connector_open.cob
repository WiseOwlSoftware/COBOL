      *>--- conformance-case
      *> id: cancel_leaves_a_file_of_an_external_connector_open
      *> rules: [GR-14.9.5.4-9, 2014-GR-14.9.5.3-9, 2002-GR-14.8.5.3-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.5.3 GR9 (§2014:14.9.5.3 GR9, §2023:14.9.5.4 GR9):
      *> "During execution of a CANCEL statement, an implicit CLOSE
      *> statement without any optional phrases is executed for each
      *> file-name associated with an internal file connector that
      *> is open in the program referenced in the CANCEL statement."
      *> Both programs describe the file connector of EXF as external,
      *> with one external data item for its I-O status, and the
      *> called program an internal one, INF, besides. Both files
      *> are open when the program is canceled. EXF stays open, so
      *> the READ after the CANCEL reads REC3 and the next one meets
      *> the end (status 10). INF is closed, so the OPEN of the next
      *> call is successful.
      *> Fails if the CANCEL closes the external file too (the READ
      *> then finds no open file) or closes none (the second OPEN of
      *> INF finds it open).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNLXFM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXF ASSIGN TO "cnlxfe.dat"
               FILE STATUS IS W-S.
       DATA DIVISION.
       FILE SECTION.
       FD  EXF IS EXTERNAL.
       01  EX-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  W-S PIC XX EXTERNAL.
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT EXF.
           MOVE "REC1" TO EX-R.
           WRITE EX-R.
           MOVE "REC2" TO EX-R.
           WRITE EX-R.
           MOVE "REC3" TO EX-R.
           WRITE EX-R.
           CLOSE EXF.
           OPEN INPUT EXF.
           READ EXF AT END DISPLAY "END".
           DISPLAY "MAIN " EX-R.
           CALL "CNLXFS".
           CANCEL "CNLXFS".
           MOVE "NONE" TO W-S.
           READ EXF AT END DISPLAY "END".
           DISPLAY "STATUS " W-S.
           IF W-S = "00" DISPLAY "MAIN " EX-R.
           READ EXF AT END DISPLAY "END".
           DISPLAY "STATUS " W-S.
           CLOSE EXF.
           OPEN INPUT EXF.
           CALL "CNLXFS".
           CLOSE EXF.
           STOP RUN.
       END PROGRAM CNLXFM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNLXFS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXF ASSIGN TO "cnlxfe.dat"
               FILE STATUS IS W-S.
           SELECT INF ASSIGN TO "cnlxfi.dat"
               FILE STATUS IS S-S.
       DATA DIVISION.
       FILE SECTION.
       FD  EXF IS EXTERNAL.
       01  EX-R PIC X(4).
       FD  INF.
       01  IN-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  S-S PIC XX.
       01  W-S PIC XX EXTERNAL.
       PROCEDURE DIVISION.
       P1.
           READ EXF AT END DISPLAY "END".
           DISPLAY "SUB " EX-R.
           OPEN OUTPUT INF.
           DISPLAY "OPEN " S-S.
           GOBACK.
       END PROGRAM CNLXFS.
