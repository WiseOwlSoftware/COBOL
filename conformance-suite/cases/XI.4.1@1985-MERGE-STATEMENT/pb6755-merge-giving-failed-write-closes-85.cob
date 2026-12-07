      *>--- conformance-case
      *> id: pb6755-merge-giving-failed-write-closes-85
      *> rules: [1985-GR-XI.4.1.4-11, 1985-GR-XI.4.4.4-12]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6755 - COBOL-85: the implicit WRITE of a GIVING file fails and no USE procedure applies. The merged
      *> records are AA01, AA03, BB02, BB04 (§1985:XI.4.1.4 GR4a: equal keys in the order of the USING files), so the
      *> sequentially written indexed F3 meets a repeated prime key twice. §1985:XI.4.1.4 GR11 terminates nothing
      *> (the sentence "otherwise the MERGE statement is terminated" is §2002:14.8.23.3 GR12b, with no 1985
      *> counterpart): each failed WRITE is "unsuccessful and the file is not affected" (§1985:IX.1.3.5), the MERGE
      *> writes the remaining records (GR11b) and closes F3 as if by CLOSE (GR11c). So S3 holds the as-if CLOSE's 00,
      *> the program's own CLOSE answers 42, and F3 holds AA01 and BB02. The SORT GIVING sibling (§1985:XI.4.4.4
      *> GR12, DUPLICATES IN ORDER for the same record order, GR3) does the same. docs/conformance/3/
      *> D-SORT-IMPLICIT-TRANSFERS.md (e). A MERGE terminated at the failed write (the 2002 rule) prints CLOSE 00 and
      *> one record; a MERGE that stopped writing but closed prints CLOSE 42 and one record.
      *> Not a portable test (kb/Work PB6880): the program's own CLOSE of the closed F3 ends '42', a critical status
      *> (§1985:IX.1.3.4), and the program goes on; what a run unit does next is the implementor's (§1985:C.2 item 43).
      *> The failed WRITE itself ('21') is not critical, so its sibling pb6755-merge-giving-failed-write-use-85 stays portable.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6755A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB6755A.tmp".
           SELECT F1 ASSIGN TO "PB6755A1.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK.
           SELECT F2 ASSIGN TO "PB6755A2.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK2.
           SELECT F3 ASSIGN TO "PB6755A3.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK3 FILE STATUS IS S3.
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05  SK PIC XX.
           05  SV PIC XX.
       FD  F1.
       01  FR1.
           05  IK PIC XX.
           05  IV PIC XX.
       FD  F2.
       01  FR2.
           05  IK2 PIC XX.
           05  IV2 PIC XX.
       FD  F3.
       01  FR3.
           05  IK3 PIC XX.
           05  IV3 PIC XX.
       WORKING-STORAGE SECTION.
       01  S3 PIC XX.
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT F1.
           MOVE "AA01" TO FR1. WRITE FR1 INVALID KEY DISPLAY "IK".
           MOVE "BB02" TO FR1. WRITE FR1 INVALID KEY DISPLAY "IK".
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "AA03" TO FR2. WRITE FR2 INVALID KEY DISPLAY "IK".
           MOVE "BB04" TO FR2. WRITE FR2 INVALID KEY DISPLAY "IK".
           CLOSE F2.
           MERGE SW ASCENDING KEY SK USING F1 F2 GIVING F3.
           DISPLAY "MERGE S3=" S3.
           CLOSE F3.
           DISPLAY "MERGE CLOSE S3=" S3.
           PERFORM LIST-F3.
           SORT SW ASCENDING KEY SK WITH DUPLICATES IN ORDER
               USING F1 F2 GIVING F3.
           DISPLAY "SORT S3=" S3.
           CLOSE F3.
           DISPLAY "SORT CLOSE S3=" S3.
           PERFORM LIST-F3.
           STOP RUN.
       LIST-F3.
           OPEN INPUT F3.
           DISPLAY "OPEN S3=" S3.
           MOVE SPACES TO FR3.
           PERFORM UNTIL FR3 = "ZZZZ"
               READ F3 AT END MOVE "ZZZZ" TO FR3 END-READ
               DISPLAY "F3=" FR3
           END-PERFORM.
           CLOSE F3.
