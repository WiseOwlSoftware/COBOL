      *>--- conformance-case
      *> id: g85_bf26_04-use-85
      *> rules: [1985-GR-VIII.4.7.4-1, 1985-GR-VIII.1.3.4-L2.5]
      *> accept: [85, 2002, 2014]
      *> requires: [A.3-32]
      *> source-format: fixed
      *>---
      *> kb/Work PB6888. The portable form of g85_bf26_04. §1985:VIII.4.7.4 GR1: "The file referenced by file-name-1 must be open in
      *> the input or I-O mode at the time that the START statement is executed." Opened INPUT and I-O, START succeeds with 00 and
      *> positions the file for READ NEXT; the one critical status of the run, 47, is the START of the CLOSED file, whose record 1
      *> exists (§1985:VIII.1.3.4 "attempted on a file not open in the input or I-O mode"), the last statement, shown by the USE
      *> procedure, which ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to the implementor). Not a
      *> START of the file open OUTPUT: that file holds no record, so the invalid key condition (23) could apply as well, and
      *> "If more than one value applies, the implementor determines" which (§1985:VIII.1.3.4 p5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85B2604U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "bf2604.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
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
           MOVE "REC-01" TO REL-REC.
           WRITE REL-REC.
           MOVE 2 TO WS-KEY.
           MOVE "REC-02" TO REL-REC.
           WRITE REL-REC.
           MOVE 3 TO WS-KEY.
           MOVE "REC-03" TO REL-REC.
           WRITE REL-REC.
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           MOVE 2 TO WS-KEY.
           MOVE "99" TO WS-STAT.
           START REL-FILE KEY IS NOT LESS THAN WS-KEY.
           DISPLAY "S-IN " WS-STAT.
           READ REL-FILE NEXT RECORD.
           DISPLAY "NEXT " REL-REC.
           CLOSE REL-FILE.
           OPEN I-O REL-FILE.
           MOVE 3 TO WS-KEY.
           MOVE "99" TO WS-STAT.
           START REL-FILE KEY IS EQUAL TO WS-KEY.
           DISPLAY "S-IO " WS-STAT.
           READ REL-FILE NEXT RECORD.
           DISPLAY "NEXT " REL-REC.
           CLOSE REL-FILE.
           MOVE 1 TO WS-KEY.
           MOVE "99" TO WS-STAT.
           START REL-FILE KEY IS EQUAL TO WS-KEY.
           DISPLAY "NOT REACHED".
           STOP RUN.
