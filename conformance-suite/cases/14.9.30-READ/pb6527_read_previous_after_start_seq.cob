      *>--- conformance-case
      *> id: pb6527_read_previous_after_start_seq
      *> rules: [GR-14.9.30.4-21, SR-14.9.41.3-2, 2014-GR-9.1.7.1-p1,
      *>    2014-GR-14.9.29.3-19, 2002-GR-14.8.29.3-18,
      *>    GR-9.1.13.7-6, 2014-GR-9.1.12.6-6, 2002-GR-9.1.12.6-6,
      *>    2002-GR-9.1.7.1-p1, GR-9.1.7.2-p1]
      *> accept: {from: 2002}
      *> constructs: [start-first-last-2002]
      *> requires: [A.3-39, A.4.12]
      *> source-format: fixed
      *>---
      *> ISO §2023:14.9.30.4 GR21, "When the file is a sequential file",
      *> rule b: a file position indicator established by a prior
      *> successful OPEN or START statement selects the record it
      *> names "regardless of whether NEXT or PREVIOUS is specified"
      *> (kb/Work PB6527). §2023:14.9.41.3 SR2 admits START FIRST/LAST
      *> on a sequential file. Five records R1..R5 are written.
      *> The values below are read off the general rules:
      *>   START LAST selects record 5, so READ PREVIOUS delivers R5
      *>   (rule b), and the next READ PREVIOUS, now after a READ,
      *>   delivers the record whose number is less: R4 (rule c).
      *>   START FIRST selects record 1, so READ PREVIOUS delivers R1
      *>   (rule b) and READ NEXT then delivers R2 (rule c).
      *>   READ PREVIOUS then delivers R1 (rule c) and one more READ
      *>   PREVIOUS finds no record numbered below 1: rule e, the at
      *>   end condition, I-O status '10' (GR24 a).
      *>   START LAST then READ NEXT delivers R5 (rule b), and the next
      *>   READ NEXT is at end: '10'.
      *>   On an empty file START LAST finds no record: the invalid key
      *>   condition, '23' (§2023:14.9.41.4 GR21), and the READ PREVIOUS
      *>   after that unsuccessful START is unsuccessful with '46'
      *>   (GR21's opening sentence); it is not the at end condition.
      *>   The USE procedure of EMPF resumes after that statement.
      *>   EMPF is opened again: the first READ PREVIOUS is at end, '10',
      *>   and the second follows an unsuccessful READ: '46', not '10'
      *>   again (§2023:9.1.13.7 GR6 b), §2014:9.1.12.6 GR6 b),
      *>   §2002:9.1.12.6 GR6 b)).
      *> Every other statement succeeds: I-O status '00'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6527RP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQF ASSIGN TO "pb6527rp.dat"
               ORGANIZATION SEQUENTIAL ACCESS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT EMPF ASSIGN TO "pb6527rpe.dat"
               ORGANIZATION SEQUENTIAL ACCESS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD SEQF.
       01 SEQ-REC PIC X(4).
       FD EMPF.
       01 EMP-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 N PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EMP-USE SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON EMPF.
       EMP-USE-P.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT SEQF
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 5
               MOVE SPACES TO SEQ-REC
               STRING "R" N DELIMITED BY SIZE INTO SEQ-REC
               WRITE SEQ-REC
           END-PERFORM
           CLOSE SEQF
           OPEN INPUT SEQF
           START SEQF LAST
           DISPLAY "START LAST " FS
           READ SEQF PREVIOUS
           DISPLAY "PREV " FS " " SEQ-REC
           READ SEQF PREVIOUS
           DISPLAY "PREV " FS " " SEQ-REC
           START SEQF FIRST
           READ SEQF PREVIOUS
           DISPLAY "FIRST PREV " FS " " SEQ-REC
           READ SEQF NEXT
           DISPLAY "NEXT " FS " " SEQ-REC
           READ SEQF PREVIOUS
           DISPLAY "PREV " FS " " SEQ-REC
           READ SEQF PREVIOUS AT END DISPLAY "AT END " FS
           END-READ
           START SEQF LAST
           READ SEQF NEXT
           DISPLAY "LAST NEXT " FS " " SEQ-REC
           READ SEQF NEXT AT END DISPLAY "AT END " FS
           END-READ
           CLOSE SEQF
           OPEN OUTPUT EMPF
           CLOSE EMPF
           OPEN INPUT EMPF
           START EMPF LAST INVALID KEY DISPLAY "INVALID " FS
           END-START
           READ EMPF PREVIOUS AT END DISPLAY "AT END"
           END-READ
           DISPLAY "EMPTY PREV " FS
           CLOSE EMPF
           OPEN INPUT EMPF
           READ EMPF PREVIOUS AT END DISPLAY "EMPTY AT END " FS
           END-READ
           READ EMPF PREVIOUS
           DISPLAY "PREV AFTER AT END " FS
           CLOSE EMPF
           STOP RUN.
