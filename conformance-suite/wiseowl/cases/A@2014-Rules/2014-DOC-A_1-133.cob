      *>--- conformance-case
      *> id: 2014-DOC-A_1-133
      *> rules: [2014-DOC-A.1-133]
      *> accept: [2014]
      *> files: [d14a133t.cbl]
      *> build: ["d14a133t.cbl > D14A133T", "{self}"]
      *> source-format: fixed
      *>---
      *> §2014:9.1.15: "The implementor may specify circumstances other than a
      *> locked logical record that result in the return of a locked record
      *> status." 2014-DOC-A.1-133 specifies one, the holding of a
      *> transaction. A program compiled at 2014 cannot hold a record so
      *> (APPLY COMMIT is a 2023 clause), but it shares a file with one that
      *> can: D14A133T is compiled at 2023 (wiseowl/options holds its
      *> edition), deletes record 1 and rewrites record 2 under APPLY COMMIT
      *> and returns with the transaction active.
      *>  WRITE1 51  record 1 no longer exists and no connector locks it, yet
      *>             its identity is held.
      *>  READ2 51   record 2, changed by the transaction.
      *>  WRITE3 00  no part of the transaction: no holding, no lock.
      *> A compiler whose only circumstance is a locked record would answer
      *> 00 to WRITE1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A1133.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d14a133.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K
               FILE STATUS IS FS
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 K PIC 9(4).
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE 1 TO K. MOVE "ONE " TO F-REC. WRITE F-REC.
           MOVE 2 TO K. MOVE "TWO " TO F-REC. WRITE F-REC.
           CLOSE F.
           CALL "D14A133T".
           OPEN I-O F.
           DISPLAY "OPEN " FS.
           MOVE 1 TO K. MOVE "NEW " TO F-REC. WRITE F-REC.
           DISPLAY "WRITE1 " FS.
           MOVE 2 TO K. READ F.
           DISPLAY "READ2 " FS.
           MOVE 3 TO K. MOVE "THR " TO F-REC. WRITE F-REC.
           DISPLAY "WRITE3 " FS.
           CLOSE F.
           STOP RUN.
