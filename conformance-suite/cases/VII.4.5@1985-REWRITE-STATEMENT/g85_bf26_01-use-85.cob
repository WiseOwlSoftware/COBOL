      *>--- conformance-case
      *> id: g85_bf26_01-use-85
      *> rules: [1985-GR-VII.4.5.4-7, 1985-GR-VII.1.3.5-L2.4,
      *>     1985-GR-VII.4.5.4-2, 1985-GR-VII.1.3.5-p1]
      *> accept: [85, 2002, 2014]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.5.4 GR7: "causes the value of the I-O status of
      *> the file-name associated with record-name-1 to be updated"
      *> §1985:VII.4.5.4 GR2: "must have been a successfully executed
      *> READ statement"
      *> REWRITE updates the I-O status: a status set to 99
      *> beforehand reads 00 after a successful REWRITE; a second
      *> REWRITE with no READ between ends 43, set before the USE
      *> procedure runs.
      *> Sibling of the withdrawn g85_bf26_01 (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2601U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ-FILE ASSIGN TO "bf2601u.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SQ-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ-FILE.
       01  SQ-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  SQ-STAT PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       SQ-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SQ-FILE.
       SQ-ERR-1.
           DISPLAY "USE " SQ-STAT.
           STOP RUN.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT SQ-FILE.
           MOVE "AAAAAA" TO SQ-REC.
           WRITE SQ-REC.
           MOVE "BBBBBB" TO SQ-REC.
           WRITE SQ-REC.
           CLOSE SQ-FILE.
           OPEN I-O SQ-FILE.
           READ SQ-FILE.
           MOVE "CCCCCC" TO SQ-REC.
           MOVE "99" TO SQ-STAT.
           REWRITE SQ-REC.
           DISPLAY "R2 " SQ-STAT.
           MOVE "XXXXXX" TO SQ-REC.
           REWRITE SQ-REC.
           DISPLAY "UNREACHED".
           STOP RUN.
