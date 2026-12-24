      *>--- conformance-case
      *> id: pb6752-idx-write-rewrite-status
      *> rules: [1985-SR-IX.4.9.3-2]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> kb/Work PB6752 - a contained program WRITEs and REWRITEs a
      *> global-name record of an INDEXED file (FD without GLOBAL)
      *> whose FILE STATUS XST is the container's ordinary item. The
      *> RECORD KEY and ALTERNATE RECORD KEY lie inside the global
      *> record. §1985:IX.4.9.3 SR2 asks only that record-name-1 be a
      *> logical record of the file; §1985:X.4.6.4 GR2 lets the
      *> contained program reference it.
      *> Expected, by the rules: WRITE of keys A01 and B02 -> 00; WRITE
      *> of key A01 again (prime key already present) -> 22 and INVALID
      *> KEY runs; REWRITE of the record last read (A01) -> 00.
      *> Each leg fails if the compiler crashes (no place for XST) or
      *> the status of the contained statement is not stored.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752X.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "pb6752x.dat" ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC RECORD KEY IS XKEY
               ALTERNATE RECORD KEY IS XALT WITH DUPLICATES
               FILE STATUS IS XST.
       DATA DIVISION.
       FILE SECTION.
       FD  XF.
       01  XREC IS GLOBAL.
           05 XKEY PIC X(3).
           05 XALT PIC X(2).
           05 XDAT PIC X(5).
       WORKING-STORAGE SECTION.
       01  XST PIC XX.
       01  STAGE PIC X(10) IS GLOBAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT XF.
           MOVE "A01xxfirst" TO STAGE.
           CALL "PB6752XW".
           DISPLAY "W1 " XST.
           MOVE "B02yysecnd" TO STAGE.
           CALL "PB6752XW".
           DISPLAY "W2 " XST.
           MOVE "A01zzagain" TO STAGE.
           CALL "PB6752XW".
           DISPLAY "W3 " XST.
           CLOSE XF.
           OPEN I-O XF.
           MOVE "A01" TO XKEY.
           READ XF INVALID KEY DISPLAY "INV".
           CALL "PB6752XR".
           DISPLAY "R1 " XST.
           MOVE "A01" TO XKEY.
           READ XF INVALID KEY DISPLAY "INV".
           DISPLAY "[" XREC "]".
           MOVE "B02" TO XKEY.
           READ XF INVALID KEY DISPLAY "INV".
           DISPLAY "[" XREC "]".
           CLOSE XF.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752XW.
       PROCEDURE DIVISION.
       WR-PARA.
           MOVE STAGE TO XREC.
           WRITE XREC INVALID KEY DISPLAY "WINV".
           EXIT PROGRAM.
       END PROGRAM PB6752XW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752XR.
       PROCEDURE DIVISION.
       RW-PARA.
           MOVE "chgd!" TO XDAT.
           REWRITE XREC INVALID KEY DISPLAY "RINV".
           EXIT PROGRAM.
       END PROGRAM PB6752XR.
       END PROGRAM PB6752X.
