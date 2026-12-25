      *>--- conformance-case
      *> id: e85-rel-select-optional-words-omitted
      *> rules: [1985-FMT-VIII.2.3.2, 1985-FMT-VIII.2.4.2, 1985-SR-VIII.2.4.3-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VIII.2.3.2 and §1985:VIII.2.4.2, the general formats of
      *> the file control entry of a relative file and of its ACCESS MODE
      *> clause: TO, ORGANIZATION IS, MODE, IS, KEY, and FILE and IS of
      *> FILE STATUS are optional words. The three entries below leave
      *> them out, for ACCESS SEQUENTIAL without a RELATIVE KEY phrase,
      *> RANDOM and DYNAMIC. The three name one file: the first writes
      *> it, the second reads record 2 at random, the third reads record
      *> 2 at random and record 3 in sequence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DSEL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN "S7DSEL.DAT" RELATIVE
               ACCESS SEQUENTIAL
               STATUS ST.
           SELECT R ASSIGN "S7DSEL.DAT" RELATIVE
               ACCESS RANDOM RELATIVE K
               STATUS ST.
           SELECT D ASSIGN "S7DSEL.DAT" RELATIVE
               ACCESS DYNAMIC RELATIVE K
               STATUS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  S.
       01  S-R PIC X(4).
       FD  R.
       01  R-R PIC X(4).
       FD  D.
       01  D-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  K PIC 9(2).
       01  ST PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT S.
           MOVE "REC1" TO S-R.
           WRITE S-R INVALID KEY DISPLAY "INVALID".
           MOVE "REC2" TO S-R.
           WRITE S-R INVALID KEY DISPLAY "INVALID".
           MOVE "REC3" TO S-R.
           WRITE S-R INVALID KEY DISPLAY "INVALID".
           DISPLAY "WRITTEN " ST.
           CLOSE S.
           OPEN INPUT R.
           MOVE 2 TO K.
           READ R INVALID KEY DISPLAY "INVALID".
           DISPLAY "RANDOM " R-R " " ST.
           CLOSE R.
           OPEN INPUT D.
           MOVE 2 TO K.
           READ D INVALID KEY DISPLAY "INVALID".
           DISPLAY "DYNAMIC " D-R " " ST.
           READ D NEXT AT END DISPLAY "EARLY END".
           DISPLAY "DYNAMIC NEXT " D-R " " ST.
           CLOSE D.
           STOP RUN.
