      *>--- conformance-case
      *> id: pb6752-rel-write-rewrite-status
      *> rules: [1985-SR-VIII.4.9.3-2, 1985-SR-VIII.4.6.3-2]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> kb/Work PB6752 - a contained program WRITEs and REWRITEs a
      *> global-name record of a RELATIVE file (FD without GLOBAL)
      *> whose RELATIVE KEY RK and FILE STATUS XST are the container's
      *> ordinary items. §1985:VIII.4.9.3 SR2 and §1985:VIII.4.6.3 SR2
      *> ask only that record-name-1 be a logical record of the file;
      *> §1985:X.4.6.4 GR2 lets the contained program reference it.
      *> Expected, by the rules: WRITE at key 1 and key 2 -> 00; WRITE
      *> at key 1 again (record already present) -> 22 and INVALID KEY
      *> runs; REWRITE of the record last read (key 2) -> 00.
      *> Each leg fails if the compiler crashes (no place for RK or
      *> XST) or the status of the contained statement is not stored.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "pb6752r.dat" ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS RK
               FILE STATUS IS XST.
       DATA DIVISION.
       FILE SECTION.
       FD  XF.
       01  XREC IS GLOBAL PIC X(8).
       WORKING-STORAGE SECTION.
       01  XST PIC XX.
       01  STAGE PIC X(8) IS GLOBAL.
       01  RK  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT XF.
           MOVE 1 TO RK.
           MOVE "ONE     " TO STAGE.
           CALL "PB6752RW".
           DISPLAY "W1 " XST.
           MOVE 2 TO RK.
           MOVE "TWO     " TO STAGE.
           CALL "PB6752RW".
           DISPLAY "W2 " XST.
           MOVE 1 TO RK.
           MOVE "AGAIN   " TO STAGE.
           CALL "PB6752RW".
           DISPLAY "W3 " XST.
           CLOSE XF.
           OPEN I-O XF.
           MOVE 2 TO RK.
           READ XF INVALID KEY DISPLAY "INV".
           CALL "PB6752RR".
           DISPLAY "R1 " XST.
           MOVE 1 TO RK.
           READ XF INVALID KEY DISPLAY "INV".
           DISPLAY "[" XREC "]".
           MOVE 2 TO RK.
           READ XF INVALID KEY DISPLAY "INV".
           DISPLAY "[" XREC "]".
           CLOSE XF.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752RW.
       PROCEDURE DIVISION.
       WR-PARA.
           MOVE STAGE TO XREC.
           WRITE XREC INVALID KEY DISPLAY "WINV".
           EXIT PROGRAM.
       END PROGRAM PB6752RW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752RR.
       PROCEDURE DIVISION.
       RW-PARA.
           MOVE "CHANGED " TO XREC.
           REWRITE XREC INVALID KEY DISPLAY "RINV".
           EXIT PROGRAM.
       END PROGRAM PB6752RR.
       END PROGRAM PB6752R.
