      *>--- conformance-case
      *> id: external-file-and-data-after-the-exit-of-an-initial-program-85
      *> rules: [1985-GR-X.5.2.4-8, 1985-GR-X.5.3.4-9]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.5.4.4 GR3: EXIT PROGRAM in a called program with the
      *> initial attribute "is equivalent also to executing a CANCEL
      *> statement referencing that program".
      *> §1985:X.5.2.4 GR8: "The process of calling a program or
      *> exiting from a called program does not alter the status or
      *> positioning of a file associated with any external file
      *> connector." The main program reads record 1, the initial
      *> program record 2, and the main program then reads record 3
      *> with the status 00.
      *> §1985:X.5.3.4 GR9: "The contents of data items in external
      *> data records described by a program are not changed when that
      *> program is cancelled." The initial program finds A in EXT-D
      *> and leaves B there. The main program finds B, and so does the
      *> second call.
      *> W-N, an internal item, is 1 at each call. Fails if the exit
      *> closes every open file, or puts every item that the program
      *> describes into its initial state.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M18IA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXF ASSIGN TO "M18IA.DAT"
               FILE STATUS IS S.
       DATA DIVISION.
       FILE SECTION.
       FD  EXF IS EXTERNAL.
       01  EX-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  EXT-D IS EXTERNAL PIC X.
       01  S PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT EXF.
           MOVE "REC1" TO EX-R.
           WRITE EX-R.
           MOVE "REC2" TO EX-R.
           WRITE EX-R.
           MOVE "REC3" TO EX-R.
           WRITE EX-R.
           MOVE "REC4" TO EX-R.
           WRITE EX-R.
           CLOSE EXF.
           OPEN INPUT EXF.
           READ EXF AT END DISPLAY "END".
           DISPLAY "MAIN " EX-R.
           MOVE "A" TO EXT-D.
           CALL "M18IB".
           DISPLAY "MAIN DATA " EXT-D.
           MOVE "NO" TO S.
           READ EXF AT END DISPLAY "END".
           DISPLAY "MAIN STATUS " S.
           IF S = "00" DISPLAY "MAIN " EX-R.
           CALL "M18IB".
           CLOSE EXF.
           STOP RUN.
       END PROGRAM M18IA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M18IB IS INITIAL PROGRAM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXF ASSIGN TO "M18IA.DAT"
               FILE STATUS IS S.
       DATA DIVISION.
       FILE SECTION.
       FD  EXF IS EXTERNAL.
       01  EX-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  EXT-D IS EXTERNAL PIC X.
       01  W-N PIC 9 VALUE 0.
       01  W-A PIC X.
       01  S PIC XX.
       PROCEDURE DIVISION.
       SUB-P.
           ADD 1 TO W-N.
           MOVE W-N TO W-A.
           DISPLAY "SUB COUNT " W-A " DATA " EXT-D.
           READ EXF AT END DISPLAY "END".
           DISPLAY "SUB " EX-R.
           MOVE "B" TO EXT-D.
       SUB-EXIT.
           EXIT PROGRAM.
       END PROGRAM M18IB.
