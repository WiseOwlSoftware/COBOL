      *>--- conformance-case
      *> id: e85-not-phrase-branches-away
      *> rules: [1985-GR-IX.1.3.5-L2.2, 1985-GR-IX.4.5.4-11,
      *>     1985-GR-VII.4.4.4-11, 1985-GR-VIII.1.3.5-L2.2,
      *>     1985-GR-VIII.4.5.4-11]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.1.3.5 GRL2.2, §1985:VIII.1.3.5 GRL2.2, §1985:IX.4.5.4
      *> GR11c, §1985:VII.4.4.4 GR11c, §1985:VIII.4.5.4
      *> GR11c: "If a procedure branching or conditional statement
      *> which causes explicit transfer of control is executed, control
      *> is transferred in accordance with the rules for that
      *> statement". The NOT INVALID KEY phrase of a WRITE and of a
      *> random READ of an indexed and of a relative file and the NOT AT END phrase of a sequential READ of
      *> an indexed, a sequential and a relative file hold a GO TO. A compiler
      *> that returns to the end of the input-output statement displays
      *> a line FELL THROUGH; one that skips the phrase does so too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "E85A01S.DAT".
           SELECT X ASSIGN TO "E85A01X.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS X-K.
           SELECT R ASSIGN TO "E85A01R.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS R-K.
           SELECT L ASSIGN TO "E85A01L.DAT"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD  S.
       01  S-R PIC X(4).
       FD  X.
       01  X-R.
           05 X-K PIC X(2).
           05 X-V PIC X(2).
       FD  R.
       01  R-R PIC X(4).
       FD  L.
       01  L-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  R-K PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT X.
           MOVE "K1V1" TO X-R.
           WRITE X-R
               INVALID KEY DISPLAY "WRITE INVALID"
               NOT INVALID KEY GO TO P2.
           DISPLAY "WRITE FELL THROUGH".
       P1-B.
           DISPLAY "P1-B REACHED".
       P2.
           DISPLAY "P2 AFTER WRITE".
           CLOSE X.
           OPEN INPUT X.
           MOVE "K1" TO X-K.
           READ X
               INVALID KEY DISPLAY "READ INVALID"
               NOT INVALID KEY GO TO P3.
           DISPLAY "RANDOM READ FELL THROUGH".
       P2-B.
           DISPLAY "P2-B REACHED".
       P3.
           DISPLAY "P3 AFTER RANDOM READ " X-R.
           CLOSE X.
           OPEN INPUT X.
           READ X NEXT RECORD
               AT END DISPLAY "NEXT AT END"
               NOT AT END GO TO P4.
           DISPLAY "READ NEXT FELL THROUGH".
       P3-B.
           DISPLAY "P3-B REACHED".
       P4.
           DISPLAY "P4 AFTER READ NEXT " X-R.
           CLOSE X.
           OPEN OUTPUT S.
           MOVE "SEQ1" TO S-R.
           WRITE S-R.
           CLOSE S.
           OPEN INPUT S.
           READ S
               AT END DISPLAY "READ AT END"
               NOT AT END GO TO P5.
           DISPLAY "READ FELL THROUGH".
       P4-B.
           DISPLAY "P4-B REACHED".
       P5.
           DISPLAY "P5 AFTER READ " S-R.
           CLOSE S.
           OPEN OUTPUT R.
           MOVE "REL1" TO R-R.
           WRITE R-R
               INVALID KEY DISPLAY "RELATIVE WRITE INVALID"
               NOT INVALID KEY GO TO P6.
           DISPLAY "RELATIVE WRITE FELL THROUGH".
       P5-B.
           DISPLAY "P5-B REACHED".
       P6.
           DISPLAY "P6 AFTER RELATIVE WRITE".
           CLOSE R.
           OPEN INPUT R.
           READ R
               INVALID KEY DISPLAY "RELATIVE READ INVALID"
               NOT INVALID KEY GO TO P7.
           DISPLAY "RELATIVE READ FELL THROUGH".
       P6-B.
           DISPLAY "P6-B REACHED".
       P7.
           DISPLAY "P7 AFTER RELATIVE READ " R-R.
           CLOSE R.
           OPEN OUTPUT L.
           MOVE "REL1" TO L-R.
           WRITE L-R INVALID KEY DISPLAY "WRITE INVALID".
           CLOSE L.
           OPEN INPUT L.
           READ L
               AT END DISPLAY "RELATIVE READ AT END"
               NOT AT END GO TO P8.
           DISPLAY "RELATIVE READ FELL THROUGH".
       P7-B.
           DISPLAY "P7-B REACHED".
       P8.
           DISPLAY "P8 AFTER RELATIVE READ " L-R.
           CLOSE L.
           STOP RUN.
