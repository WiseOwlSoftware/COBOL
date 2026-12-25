      *>--- conformance-case
      *> id: g85_bf26_03-use-85
      *> rules: [1985-GR-VIII.4.6.4-13, 1985-GR-VIII.4.6.4-8,
      *>    2002-GR-14.8.33.3-20, 1985-GR-VIII.4.4.4-4,
      *>    1985-GR-VIII.4.6.4-1, 1985-GR-VIII.1.3.4-L2.5, 2002-GR-14.8.33.3-4,
      *>    2014-GR-14.9.26.3-2]
      *> accept: [85, 2002, 2014]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> kb/Work PB6888. The portable form of g85_bf26_03: its one critical status (49, the last I-O statement, a REWRITE with the
      *> file open INPUT) is displayed by the USE procedure, which ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what
      *> follows it to the implementor).
      *> §1985:VIII.4.6.4 GR13 - in the random access mode REWRITE
      *> replaces the record the relative key names, with no READ
      *> before it (RD1 shows UNO-01, RD2 shows TWO-02 untouched); for
      *> an absent record the invalid key condition exists (RW5 INV
      *> 23), the update does not take place (RD5 INV 23) and the
      *> record area is unaffected (AREA CINCO5).
      *> §1985:VIII.4.6.4 GR8 - every REWRITE updates the I-O status:
      *> 99 planted before each leg becomes 00 (RW1), 23 (RW5) and,
      *> with the file open INPUT, 49 (§1985:VIII.1.3.4, I-O Status =
      *> 49),
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85B2603U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "bf2603.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC 9(4).
       01  WS-STAT PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       REL-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON REL-FILE.
       REL-ERR-1.
           DISPLAY "USE " WS-STAT.
           STOP RUN.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT REL-FILE.
           MOVE 1 TO WS-KEY.
           MOVE "ONE-01" TO REL-REC.
           WRITE REL-REC.
           MOVE 2 TO WS-KEY.
           MOVE "TWO-02" TO REL-REC.
           WRITE REL-REC.
           CLOSE REL-FILE.
           OPEN I-O REL-FILE.
           MOVE 1 TO WS-KEY.
           MOVE "UNO-01" TO REL-REC.
           MOVE "99" TO WS-STAT.
           REWRITE REL-REC
               INVALID KEY DISPLAY "RW1 INV " WS-STAT
               NOT INVALID KEY DISPLAY "RW1 OK " WS-STAT
           END-REWRITE.
           MOVE 5 TO WS-KEY.
           MOVE "CINCO5" TO REL-REC.
           MOVE "99" TO WS-STAT.
           REWRITE REL-REC
               INVALID KEY DISPLAY "RW5 INV " WS-STAT
               NOT INVALID KEY DISPLAY "RW5 OK " WS-STAT
           END-REWRITE.
           DISPLAY "AREA " REL-REC.
           READ REL-FILE INVALID KEY DISPLAY "RD5 INV " WS-STAT.
           MOVE 1 TO WS-KEY.
           READ REL-FILE INVALID KEY DISPLAY "RD1 INV " WS-STAT.
           DISPLAY "RD1 " REL-REC.
           MOVE 2 TO WS-KEY.
           READ REL-FILE INVALID KEY DISPLAY "RD2 INV " WS-STAT.
           DISPLAY "RD2 " REL-REC.
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           MOVE 1 TO WS-KEY.
           MOVE "99" TO WS-STAT.
           REWRITE REL-REC.
           DISPLAY "NOT REACHED".
           CLOSE REL-FILE.
           STOP RUN.
