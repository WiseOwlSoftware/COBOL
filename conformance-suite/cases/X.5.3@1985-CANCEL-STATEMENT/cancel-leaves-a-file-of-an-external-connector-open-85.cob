      *>--- conformance-case
      *> id: cancel-leaves-a-file-of-an-external-connector-open-85
      *> rules: [1985-GR-X.5.3.4-10, 1985-GR-X.2.4.1-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.5.3.4 GR10: "During execution of an explicit or
      *> implicit CANCEL statement, an implicit CLOSE statement without
      *> any optional phrases is executed for each file in the open
      *> mode that is associated with an internal file connector in the
      *> program named in the explicit CANCEL statement." Both programs
      *> describe the file connector of EXF as external and the called
      *> program an internal one, INF, besides. The main program opens
      *> EXF for input and reads REC1, the called program reads REC2
      *> and opens INF for output; both files are open when the program
      *> is canceled. EXF stays open, so the READ after the CANCEL
      *> reads REC3 and the next one meets the end (status 10). INF is
      *> closed, so the OPEN of the next call is successful. Fails if
      *> the CANCEL closes the external file too (the READ then finds
      *> no open file, status 47) or closes none (status 41).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3CXM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXF ASSIGN TO "P3CXE.DAT"
               FILE STATUS IS W-S.
       DATA DIVISION.
       FILE SECTION.
       FD  EXF IS EXTERNAL.
       01  EX-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  W-S PIC XX.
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
           CALL "P3CXS".
           CANCEL "P3CXS".
           MOVE "NONE" TO W-S.
           READ EXF AT END DISPLAY "END".
           DISPLAY "STATUS " W-S.
           IF W-S = "00" DISPLAY "MAIN " EX-R.
           READ EXF AT END DISPLAY "END".
           DISPLAY "STATUS " W-S.
           CLOSE EXF.
           OPEN INPUT EXF.
           CALL "P3CXS".
           CLOSE EXF.
           STOP RUN.
       END PROGRAM P3CXM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3CXS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXF ASSIGN TO "P3CXE.DAT"
               FILE STATUS IS S-E.
           SELECT INF ASSIGN TO "P3CXI.DAT"
               FILE STATUS IS S-S.
       DATA DIVISION.
       FILE SECTION.
       FD  EXF IS EXTERNAL.
       01  EX-R PIC X(4).
       FD  INF.
       01  IN-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  S-S PIC XX.
       01  S-E PIC XX.
       PROCEDURE DIVISION.
       P1.
           READ EXF AT END DISPLAY "END".
           DISPLAY "SUB " EX-R.
           OPEN OUTPUT INF.
           DISPLAY "OPEN " S-S.
           EXIT PROGRAM.
       END PROGRAM P3CXS.
