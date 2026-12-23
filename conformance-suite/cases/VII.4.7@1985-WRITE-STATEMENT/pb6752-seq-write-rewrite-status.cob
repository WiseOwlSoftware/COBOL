      *>--- conformance-case
      *> id: pb6752-seq-write-rewrite-status
      *> rules: [1985-SR-VII.4.7.3-2, 1985-SR-VII.4.5.3-2]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6752 - a contained program WRITEs and REWRITEs a
      *> record that is a global name (its own GLOBAL clause) of a
      *> SEQUENTIAL file whose FD has no GLOBAL clause and whose
      *> FILE STATUS item is the container's ordinary item.
      *> §1985:VII.4.7.3 SR2: "Record-name-1 is the name of a logical
      *> record in the File Section of the Data Division and may be
      *> qualified." §1985:X.4.6.4 GR2: a contained program "may
      *> reference that name without describing it again"; no 1985
      *> rule asks the FD to be GLOBAL (that rule begins at 2002,
      *> §2023:14.9.51.3 SR21, see the refusal pb6752-seq-status-
      *> refused). The file is the container's, so the status of each
      *> I-O statement is stored in the container's SST.
      *> Expected, by the rules: WRITE of "FIRST" and "SECOND" -> 00;
      *> REWRITE of the record last read ("FIRST") with "CHANGED" -> 00;
      *> a WRITE on a file open INPUT -> 48 (§1985:VII.1.3.5 GRL2.4g: "The
      *> execution of a WRITE statement is attempted on a file not open in
      *> the output or extend mode."); a REWRITE with no READ before it
      *> -> 43 (§1985:VII.1.3.5 GRL2.4c: "the last input-output statement
      *> executed for the associated file prior to the execution of a
      *> REWRITE statement was not a successfully executed READ
      *> statement"). The two failed statements change no record.
      *> Every leg sets SST to "ZZ" before the contained program runs, so
      *> a status that never reaches the container's item shows as "ZZ"
      *> (a leg that follows an OPEN or READ would print "00" either way
      *> otherwise); each leg fails if the compiler crashes (no place for
      *> SST) or leaves SST unset. W3 and R2 end non-zero, so they show
      *> the store of an unsuccessful statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb6752s.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SST.
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  SREC IS GLOBAL PIC X(8).
       WORKING-STORAGE SECTION.
       01  SST PIC XX.
       01  STAGE PIC X(8) IS GLOBAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SF.
           MOVE "FIRST   " TO STAGE.
           MOVE "ZZ" TO SST.
           CALL "PB6752SW".
           DISPLAY "W1 " SST.
           MOVE "SECOND  " TO STAGE.
           MOVE "ZZ" TO SST.
           CALL "PB6752SW".
           DISPLAY "W2 " SST.
           CLOSE SF.
           OPEN I-O SF.
           READ SF AT END DISPLAY "EOF".
           MOVE "ZZ" TO SST.
           CALL "PB6752SR".
           DISPLAY "R1 " SST.
           CLOSE SF.
           OPEN INPUT SF.
           READ SF AT END DISPLAY "EOF".
           DISPLAY "[" SREC "]".
           READ SF AT END DISPLAY "EOF".
           DISPLAY "[" SREC "]".
           CLOSE SF.
           OPEN INPUT SF.
           MOVE "THIRD   " TO STAGE.
           MOVE "ZZ" TO SST.
           CALL "PB6752SW".
           DISPLAY "W3 " SST.
           CLOSE SF.
           OPEN I-O SF.
           MOVE "ZZ" TO SST.
           CALL "PB6752SR".
           DISPLAY "R2 " SST.
           CLOSE SF.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752SW.
       PROCEDURE DIVISION.
       WR-PARA.
           MOVE STAGE TO SREC.
           WRITE SREC.
           EXIT PROGRAM.
       END PROGRAM PB6752SW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752SR.
       PROCEDURE DIVISION.
       RW-PARA.
           MOVE "CHANGED " TO SREC.
           REWRITE SREC.
           EXIT PROGRAM.
       END PROGRAM PB6752SR.
       END PROGRAM PB6752S.
