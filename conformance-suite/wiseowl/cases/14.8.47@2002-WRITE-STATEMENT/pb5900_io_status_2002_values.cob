      *>--- conformance-case
      *> id: pb5900_io_status_2002_values
      *> rules: [2002-GR-14.8.47.3-10, 2002-GR-14.8.47.3-13,
      *>    2002-GR-14.8.33.3-13, 2002-GR-14.8.33.3-14, DOC-A.1-150,
      *>    2014-DOC-A.1-101, 2014-SR-12.4.4.10.2-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:9.1.12 lists the I-O status values of COBOL-2002 (and
      *> §2014:9.1.12 the same values); neither lists '71', the value
      *> §2023:9.1.13.10 GR1 adds for "an attempt was made to rewrite
      *> or write a record to a line sequential file and the record
      *> area contains one or more characters not in the
      *> implementor-defined character set". A condition the
      *> implementor adds is a 9x: "This condition shall not duplicate
      *> any condition specified by the I-O status values 00 through
      *> 61" (§2002:9.1.12.9 GR1). LSF is a sequential file framed
      *> by the implementor-name LINE-SEQUENTIAL (kb/Work PB5844,
      *> DOC-A.1-150), whose record may not hold the line delimiter.
      *> This implementation reports that refusal by its documented 9x,
      *> 99, at every edition before 2023 (kb/Work PB5900;
      *> docs/FILES_DESIGN.md D33; the conformance statement's section
      *> 3.13), never 71, a value the edition does not have:
      *> - W1: a WRITE whose record holds the line delimiter is
      *>   unsuccessful: 99. The USE procedure runs and sees 99 before
      *>   the statement after the WRITE.
      *> - W2: the next WRITE is successful, 00.
      *> - R1: the only record is GOOD (the unsuccessful WRITE wrote
      *>   nothing), 00.
      *> - RW1: a REWRITE of a record of the same size holding the line
      *>   delimiter is refused the same way: 99, and its USE runs.
      *> - RW2: the next REWRITE follows an unsuccessful REWRITE, not a
      *>   successful READ: §2002:9.1.12.6 GR3's '43'.
      *> - R2: the file still holds GOOD (neither REWRITE replaced it),
      *>   00, and the next READ is at end.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5900LS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS LFC IS 11.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LSF ASSIGN TO "P5900LS.DAT"
               ORGANIZATION IS SEQUENTIAL
               RECORD DELIMITER IS LINE-SEQUENTIAL
               FILE STATUS IS FSL.
       DATA DIVISION.
       FILE SECTION.
       FD  LSF
           RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
               DEPENDING ON LL.
       01  LREC        PIC X(8).
       WORKING-STORAGE SECTION.
       01  FSL         PIC XX.
       01  LL          PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       LSF-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON LSF.
       LSF-ERR-PARA.
           DISPLAY "USE " FSL.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT LSF.
           MOVE 5 TO LL.
           MOVE "AB" TO LREC (1:2).
           MOVE LFC TO LREC (3:1).
           MOVE "CD" TO LREC (4:2).
           WRITE LREC.
           DISPLAY "W1 " FSL.
           MOVE 4 TO LL.
           MOVE "GOOD" TO LREC.
           WRITE LREC.
           DISPLAY "W2 " FSL.
           CLOSE LSF.
           OPEN I-O LSF.
           READ LSF.
           DISPLAY "R1 " FSL " " LREC (1:4).
           MOVE "G" TO LREC (1:1).
           MOVE LFC TO LREC (2:1).
           REWRITE LREC.
           DISPLAY "RW1 " FSL.
           MOVE "BEST" TO LREC.
           REWRITE LREC.
           DISPLAY "RW2 " FSL.
           CLOSE LSF.
           OPEN INPUT LSF.
           READ LSF.
           DISPLAY "R2 " FSL " " LREC (1:4).
           READ LSF AT END DISPLAY "EOF".
           CLOSE LSF.
           STOP RUN.
