      *>--- conformance-case
      *> id: commit_releases_record_lock
      *> rules: [GR-9.1.18.3-p1, GR-14.9.7.4-3, SR-12.4.5.9.3-1]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.3-32, A.4.3, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:9.1.18.3: "The commit also releases all record locks for
      *> the files to which it applies." F is subject to the APPLY
      *> COMMIT clause, so its READ locks record 2 (§2023:12.4.5.9.3
      *> SR1, §2023:9.1.16). G is another file connector of the file:
      *> its READ has the status 51 before the COMMIT and reads the
      *> record after it. Fails if the record lock outlives the COMMIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMRECLCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "cmreclck.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS KF
               SHARING WITH ALL OTHER.
           SELECT G ASSIGN TO "cmreclck.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS KG
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS SG.
       I-O-CONTROL.
           APPLY COMMIT ON F.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR PIC X(5).
       FD G.
       01 GR PIC X(5).
       WORKING-STORAGE SECTION.
       01 KF PIC 9.
       01 KG PIC 9.
       01 SG PIC XX.
       PROCEDURE DIVISION.
       M-P.
           OPEN OUTPUT F
           MOVE 1 TO KF
           MOVE "FIRST" TO FR
           WRITE FR
           MOVE 2 TO KF
           MOVE "AFTER" TO FR
           WRITE FR
           CLOSE F
           OPEN I-O F
           OPEN INPUT G
           MOVE 2 TO KF
           READ F
           MOVE 2 TO KG
           READ G
           DISPLAY "LOCKED " SG
           COMMIT
           MOVE SPACES TO GR
           MOVE 2 TO KG
           READ G
           DISPLAY "COMMITTED " SG " " GR
           CLOSE G F
           STOP RUN.
