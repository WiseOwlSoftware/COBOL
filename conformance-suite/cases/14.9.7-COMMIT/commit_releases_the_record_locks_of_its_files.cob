      *>--- conformance-case
      *> id: commit_releases_the_record_locks_of_its_files
      *> rules: [GR-14.9.7.4-3]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.3-32, A.3-35, A.4.3, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.7.4 GR3: "The execution of the COMMIT statement
      *> permanently applies any changes made to the files specified
      *> in all the active APPLY COMMIT clauses and releases all
      *> record locks associated with those files."
      *> F is subject to an APPLY COMMIT clause, G is another file
      *> connector of the same physical file. F rewrites record 1 and
      *> keeps its lock, so the READ of G is refused with status 51,
      *> also after F has moved on to record 2. After the COMMIT, with
      *> F still open, the READ of G succeeds and gives the change.
      *> Fails if the lock lasts until F is closed.
      *> H and K are two file connectors of another physical file, in
      *> no APPLY COMMIT clause. H holds the lock of its record over
      *> the COMMIT, so the READ of K gives 51 after it, and 00 once
      *> H is closed. Fails if COMMIT releases the record locks of
      *> every file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMTLOCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "comtlock.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS KF
               SHARING WITH ALL OTHER
               FILE STATUS IS FS.
           SELECT G ASSIGN TO "comtlock.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS KG
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS GS.
           SELECT H ASSIGN TO "comtloch.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS KH
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS HS.
           SELECT K ASSIGN TO "comtloch.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS KK
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS KS.
       I-O-CONTROL.
           APPLY COMMIT ON F.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       FD G.
       01 G-REC PIC X(4).
       FD H.
       01 H-REC PIC X(4).
       FD K.
       01 K-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 KF PIC 9 VALUE 1.
       01 KG PIC 9 VALUE 1.
       01 FS PIC XX.
       01 GS PIC XX.
       01 KH PIC 9 VALUE 1.
       01 KK PIC 9 VALUE 1.
       01 HS PIC XX.
       01 KS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE 1 TO KF
           WRITE F-REC FROM "OLD1"
           MOVE 2 TO KF
           WRITE F-REC FROM "OLD2"
           CLOSE F
           COMMIT
           OPEN OUTPUT H
           WRITE H-REC FROM "HOLD"
           CLOSE H
           OPEN I-O H
           OPEN INPUT K
           READ H WITH LOCK
           DISPLAY "H " HS
           OPEN I-O F
           OPEN INPUT G
           MOVE 1 TO KF
           READ F
           REWRITE F-REC FROM "NEW1"
           DISPLAY "F " FS
           READ G
           DISPLAY "G " GS
           MOVE 2 TO KF
           READ F
           READ G
           DISPLAY "G " GS
           COMMIT
           READ G
           DISPLAY "G " GS " " G-REC
           READ K
           DISPLAY "K " KS
           CLOSE H
           READ K
           DISPLAY "K " KS " " K-REC
           CLOSE G F K
           STOP RUN.
