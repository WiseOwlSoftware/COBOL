      *>--- conformance-case
      *> id: record-item-as-from-or-into-operand-control
      *> rules: [2002-SR-14.8.47.2-4, 1985-SR-VII.4.7.3-1,
      *>    2002-SR-14.8.29.2-2, 1985-SR-VII.4.4.3-1]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> The control of write-from-the-item-that-is-the-whole-record and
      *> of read-into-the-item-that-is-the-whole-record: identifier-1 is
      *> an item of the working-storage section in both statements
      *> (§1985:VII.4.7.3 SR1, §1985:VII.4.4.3 SR1). WORK goes to the
      *> file and comes back.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609RIC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m609ric.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC.
           05  F-ITEM PIC X(4).
       WORKING-STORAGE SECTION.
       01  W1 PIC X(4) VALUE "WORK".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           WRITE F-REC FROM W1.
           CLOSE F.
           MOVE "GONE" TO W1.
           OPEN INPUT F.
           READ F INTO W1 AT END DISPLAY "NO RECORD".
           DISPLAY W1.
           CLOSE F.
           STOP RUN.
