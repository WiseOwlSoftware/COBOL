      *>--- conformance-case
      *> id: l1c26_rewrite_relative_invalid_key-bounds-use-85
      *> rules: [1985-GR-IX.4.6.4-12]
      *> accept: [85, 2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-19]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.6.4 GR12: "the I-O status of the file associated
      *> with record-name-1 is set to a value indicating the cause of
      *> the condition" §1985:IX.1.3.4 p3: "any that begin with the
      *> digit 3 or 4" A REWRITE of a record of 8 characters (inside
      *> the VARYING bounds 5 to 12) succeeds; one of 13 is larger than
      *> the largest allowed, so it is unsuccessful with status 44
      *> (§1985:IX.1.3.4 GRL2.5d.1) and the USE procedure sees the
      *> record area as the program left it. The file itself is not
      *> read back: what the unsuccessful REWRITE left in it can only
      *> be seen by going on past a critical status. A use-ends-run
      *> test (kb/Work PB6888): the one critical status is shown inside
      *> the USE procedure, which ends the run unit with STOP RUN, so
      *> what the implementor does after a critical status
      *> (§1985:IX.1.3.4) decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688819.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VF ASSIGN TO "PB688819.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS V-KEY
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  VF
           RECORD IS VARYING IN SIZE FROM 5 TO 12 CHARACTERS
               DEPENDING ON VL.
       01  V-REC.
           05  V-KEY   PIC X(4).
           05  V-DATA  PIC X(8).
       WORKING-STORAGE SECTION.
       01  ST          PIC XX.
       01  VL          PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       VF-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON VF.
       VF-ERR-P.
           DISPLAY "USE " ST " " V-REC.
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       M-1.
           OPEN OUTPUT VF.
           MOVE "K001AAAAAAAA" TO V-REC.
           MOVE 12 TO VL.
           WRITE V-REC INVALID KEY DISPLAY "W1 INVALID".
           CLOSE VF.
           OPEN I-O VF.
           MOVE "K001BBBB" TO V-REC.
           MOVE 8 TO VL.
           REWRITE V-REC INVALID KEY DISPLAY "RW1 INVALID".
           DISPLAY "RW1 " ST.
           MOVE "K001ZZZZZZZZ" TO V-REC.
           MOVE 13 TO VL.
           REWRITE V-REC.
           STOP RUN.
