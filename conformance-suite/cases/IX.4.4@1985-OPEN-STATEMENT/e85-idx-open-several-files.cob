      *>--- conformance-case
      *> id: e85-idx-open-several-files
      *> rules: [1985-FMT-IX.4.4.2]
      *> accept: [85]
      *> requires: [A.3-34]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.4.2 (THE OPEN STATEMENT), the general format: after
      *> each of the phrases INPUT, OUTPUT, I-O and EXTEND one or more
      *> file-names, and one or more phrases in a statement. OPEN INPUT
      *> X1 X2 OUTPUT X3 opens three indexed files: X1 and X2 are read
      *> and the records written to X3, which is read back. A compiler
      *> that takes one file-name a phrase, or gives a file the mode of
      *> another phrase, does not show both records.
      *> OPEN EXTEND X1 X2 then opens both files again, and a record
      *> with a higher key is added to each: each file holds its first
      *> record and the new one. A compiler that takes one file-name
      *> after EXTEND, or extends the first file alone, does not show
      *> them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A23.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X1 ASSIGN TO "E85A23A.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS K1.
           SELECT X2 ASSIGN TO "E85A23B.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS K2.
           SELECT X3 ASSIGN TO "E85A23C.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS K3.
       DATA DIVISION.
       FILE SECTION.
       FD  X1.
       01  R1.
           05 K1 PIC X(2).
           05 V1 PIC X(2).
       FD  X2.
       01  R2.
           05 K2 PIC X(2).
           05 V2 PIC X(2).
       FD  X3.
       01  R3.
           05 K3 PIC X(2).
           05 V3 PIC X(2).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT X1 X2.
           MOVE "K1A1" TO R1.
           WRITE R1 INVALID KEY DISPLAY "X1 INVALID".
           MOVE "K2B2" TO R2.
           WRITE R2 INVALID KEY DISPLAY "X2 INVALID".
           CLOSE X1 X2.
           OPEN INPUT X1 X2 OUTPUT X3.
           READ X1 AT END DISPLAY "X1 END".
           WRITE R3 FROM R1 INVALID KEY DISPLAY "X3 INVALID".
           READ X2 AT END DISPLAY "X2 END".
           WRITE R3 FROM R2 INVALID KEY DISPLAY "X3 INVALID".
           CLOSE X1 X2 X3.
           OPEN INPUT X3.
           READ X3 AT END DISPLAY "X3 END".
           DISPLAY R3.
           READ X3 AT END DISPLAY "X3 END".
           DISPLAY R3.
           CLOSE X3.
           OPEN EXTEND X1 X2.
           MOVE "K3A3" TO R1.
           WRITE R1 INVALID KEY DISPLAY "X1 INVALID".
           MOVE "K4B4" TO R2.
           WRITE R2 INVALID KEY DISPLAY "X2 INVALID".
           CLOSE X1 X2.
           OPEN INPUT X1 X2.
           PERFORM SHOW-1 2 TIMES.
           PERFORM SHOW-2 2 TIMES.
           CLOSE X1 X2.
           STOP RUN.
       SHOW-1.
           READ X1 AT END DISPLAY "X1 END".
           DISPLAY "X1 " R1.
       SHOW-2.
           READ X2 AT END DISPLAY "X2 END".
           DISPLAY "X2 " R2.
