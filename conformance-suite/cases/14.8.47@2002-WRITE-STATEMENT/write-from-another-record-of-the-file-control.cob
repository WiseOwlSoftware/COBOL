      *>--- conformance-case
      *> id: write-from-another-record-of-the-file-control
      *> rules: [2002-SR-14.8.47.2-4, 1985-SR-VII.4.7.3-1]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.2 SR4: "Record-name-1 and identifier-1 shall not
      *> reference the same storage area." §1985:VII.4.7.3 SR1 has the
      *> same sentence with "must". The control of
      *> write-from-another-record-of-the-file: identifier-1 is an item
      *> of the working-storage section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WFANRECK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "wfanreck.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R1 PIC X(4).
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  W1 PIC X(4) VALUE "WORK".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           WRITE R1 FROM W1.
           CLOSE F.
           OPEN INPUT F.
           READ F AT END DISPLAY "NO RECORD".
           DISPLAY R2.
           CLOSE F.
           STOP RUN.
