      *>--- conformance-case
      *> id: rollback_releases_record_lock
      *> rules: [GR-14.9.36.4-3]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.3-32, A.4.3, A.4.7]
      *> source-format: fixed
      *>---
      *> Fails if a record lock set after the COMMIT outlives the
      *> ROLLBACK.
      *> §2023:14.9.36.4 GR3: the files of the APPLY COMMIT clauses "are
      *> restored to the state they were in at the execution of the last
      *> COMMIT statement ... This includes the setting of all file and
      *> record locks on those files."
      *> F is subject to the clause, so its READ locks record 2
      *> (§2023:12.4.5.9.3 SR1, §2023:9.1.16). At the COMMIT no record
      *> was locked. G is another file connector of the file: its READ
      *> has the status 51 before the ROLLBACK and reads the record
      *> after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RBRECLCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rbreclck.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS KF
               SHARING WITH ALL OTHER.
           SELECT G ASSIGN TO "rbreclck.dat"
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
           COMMIT
           OPEN INPUT G
           MOVE 2 TO KF
           READ F
           MOVE 2 TO KG
           READ G
           DISPLAY "LOCKED " SG
           ROLLBACK
           MOVE SPACES TO GR
           MOVE 2 TO KG
           READ G
           DISPLAY "ROLLED BACK " SG " " GR
           CLOSE G F
           STOP RUN.
