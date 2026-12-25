      *>--- conformance-case
      *> id: e85-read-updates-status
      *> rules: [1985-GR-VII.4.4.4-11, 1985-GR-IX.4.5.4-11,
      *>    1985-GR-VII.4.4.4-3, 1985-GR-IX.4.5.4-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.4.4 GR11a, §1985:IX.4.5.4 GR11a: when no exception
      *> condition occurs during a READ, "The file position indicator
      *> is set and the I-O status associated with file-name-1 is
      *> updated." The program moves 99 to the data item of the FILE
      *> STATUS clause before each READ of a sequential file and before
      *> a sequential and a random READ of an indexed file; after each
      *> successful READ the item holds 00. Two READ statements of the
      *> same file give the first and the second record. A compiler
      *> that sets the status item for OPEN or for an exception alone
      *> leaves 99.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85K03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "E85K03S.DAT"
               FILE STATUS IS ST1.
           SELECT X ASSIGN TO "E85K03X.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS X-K
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD  S.
       01  S-R PIC X(4).
       FD  X.
       01  X-R.
           05 X-K PIC X(2).
           05 X-V PIC X(2).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX.
       01  ST2 PIC XX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT S X.
           MOVE "SEQ1" TO S-R.
           WRITE S-R.
           MOVE "SEQ2" TO S-R.
           WRITE S-R.
           MOVE "K1V1" TO X-R.
           WRITE X-R INVALID KEY DISPLAY "W1 INVALID".
           MOVE "K2V2" TO X-R.
           WRITE X-R INVALID KEY DISPLAY "W2 INVALID".
           CLOSE S X.
           OPEN INPUT S X.
           PERFORM R1 2 TIMES.
           PERFORM R2 2 TIMES.
           MOVE "K1" TO X-K.
           MOVE "99" TO ST2.
           READ X INVALID KEY DISPLAY "INVALID".
           DISPLAY "RANDOM " ST2 " " X-R.
           CLOSE S X.
           STOP RUN.
       R1.
           MOVE "99" TO ST1.
           READ S AT END DISPLAY "EARLY END".
           DISPLAY "SEQUENTIAL " ST1 " " S-R.
       R2.
           MOVE "99" TO ST2.
           READ X NEXT RECORD AT END DISPLAY "EARLY END".
           DISPLAY "INDEXED " ST2 " " X-R.
