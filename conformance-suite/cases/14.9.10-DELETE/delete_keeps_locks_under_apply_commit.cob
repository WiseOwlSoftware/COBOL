      *>--- conformance-case
      *> id: delete_keeps_locks_under_apply_commit
      *> rules: [GR-14.9.10.4-7]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.3-31, A.3-32, A.4.3, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.10.4 GR7: the lock releases of a DELETE RECORD
      *> statement take place "If record locks are in effect and the
      *> file is not subject to an active APPLY COMMIT clause". F is
      *> subject to the clause, so its READ locks record 1
      *> (§2023:12.4.5.9.3 SR1), its DELETE of record 2 does not
      *> release that lock, and the COMMIT does (§2023:14.9.7.4 GR3). G
      *> is another file connector of the file: its READ of record 1
      *> has the status 51 before and after the DELETE and 00 after the
      *> COMMIT. A compiler that lets the DELETE release the earlier
      *> lock, as under single record locking, displays 00 for the
      *> second.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3DLAC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "A3DLAC.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS KF
               SHARING WITH ALL OTHER FILE STATUS IS SF.
           SELECT G ASSIGN TO "A3DLAC.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS KG
               SHARING WITH ALL OTHER LOCK MODE IS MANUAL
               FILE STATUS IS SG.
       I-O-CONTROL.
           APPLY COMMIT ON F.
       DATA DIVISION.
       FILE SECTION.
       FD  F BLOCK CONTAINS 1 RECORDS.
       01  FR PIC X(4).
       FD  G BLOCK CONTAINS 1 RECORDS.
       01  GR PIC X(4).
       WORKING-STORAGE SECTION.
       01  KF PIC 9.
       01  KG PIC 9 VALUE 1.
       01  SF PIC XX.
       01  SG PIC XX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F
           MOVE 1 TO KF
           MOVE "ONE1" TO FR
           WRITE FR
           MOVE 2 TO KF
           MOVE "TWO2" TO FR
           WRITE FR
           CLOSE F
           COMMIT
           OPEN I-O F
           OPEN INPUT G
           MOVE 1 TO KF
           READ F
           READ G
           DISPLAY "RECORD 1 READ " SG
           MOVE 2 TO KF
           DELETE F RECORD
           DISPLAY "DELETE OF RECORD 2 " SF
           MOVE "--" TO SG
           READ G
           DISPLAY "RECORD 1 AFTER THE DELETE " SG
           COMMIT
           READ G
           DISPLAY "RECORD 1 AFTER THE COMMIT " SG " " GR
           CLOSE G F
           STOP RUN.
