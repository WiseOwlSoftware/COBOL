      *>--- conformance-case
      *> id: pb6854-seq-indirectly-contained-85
      *> rules: [1985-SR-VII.4.7.3-2, 1985-SR-VII.4.5.3-2]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6854 (PB6752's witness gap 2) - the WRITE and the REWRITE
      *> are in a program contained INDIRECTLY in the one that declares the
      *> file: PB6854IN is contained in PB6854MID, which is contained in
      *> PB6854I. The record SREC is a global name (its own GLOBAL clause) of a
      *> SEQUENTIAL file whose FD has no GLOBAL clause, and the FILE STATUS
      *> item SST is the outermost program's ordinary item.
      *> §1985:X.4.6.4 GR2: "A statement in a program contained directly or
      *> indirectly within a program which describes a global name may
      *> reference that name without describing it again." (cite.py --check
      *> OK); §1985:VII.4.7.3 SR2 asks only that record-name-1 be a logical
      *> record of the file. The file is the outermost program's, so each I-O
      *> statement's status is stored in SST.
      *> Expected, by the rules: WRITE of "FIRST" -> 00; a WRITE on the file
      *> opened INPUT -> 48 (§1985:VII.1.3.5 GRL2.4g); REWRITE of the record
      *> last read ("FIRST") with "CHANGED" -> 00. SST is set to "ZZ" before
      *> each call, so a status that never reaches SST shows as "ZZ".
      *> A compiler that gives the indirectly contained program no place for
      *> the record or for SST crashes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6854I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb6854i.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SST.
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  SREC IS GLOBAL PIC X(8).
       WORKING-STORAGE SECTION.
       01  SST PIC XX.
       01  STAGE PIC X(8) IS GLOBAL.
       01  WHICH PIC X IS GLOBAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SF.
           MOVE "FIRST   " TO STAGE.
           MOVE "ZZ" TO SST.
           MOVE "W" TO WHICH.
           CALL "PB6854IM".
           DISPLAY "W1 " SST.
           CLOSE SF.
           OPEN INPUT SF.
           MOVE "ZZ" TO SST.
           MOVE "W" TO WHICH.
           CALL "PB6854IM".
           DISPLAY "W2 " SST.
           CLOSE SF.
           OPEN I-O SF.
           READ SF AT END DISPLAY "EOF".
           MOVE "ZZ" TO SST.
           MOVE "R" TO WHICH.
           CALL "PB6854IM".
           DISPLAY "R1 " SST.
           CLOSE SF.
           OPEN INPUT SF.
           READ SF AT END DISPLAY "EOF".
           DISPLAY "[" SREC "]".
           CLOSE SF.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6854IM.
       PROCEDURE DIVISION.
       MID-PARA.
           CALL "PB6854IN".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6854IN.
       PROCEDURE DIVISION.
       IN-PARA.
           IF WHICH = "W"
               MOVE STAGE TO SREC
               WRITE SREC
           ELSE
               MOVE "CHANGED " TO SREC
               REWRITE SREC
           END-IF.
           EXIT PROGRAM.
       END PROGRAM PB6854IN.
       END PROGRAM PB6854IM.
       END PROGRAM PB6854I.
