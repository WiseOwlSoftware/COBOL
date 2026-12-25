      *>--- conformance-case
      *> id: write-from-another-record-of-the-file
      *> rules: [2002-SR-14.8.47.2-4, 1985-SR-VII.4.7.3-1]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: write-from-another-record-of-the-file-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.2 SR4: "Record-name-1 and identifier-1 shall not
      *> reference the same storage area." §1985:VII.4.7.3 SR1 has the
      *> same sentence with "must". R1 and R2 are two record
      *> description entries of one file, so they share its record area
      *> under two names. Fails when a compiler compares only the
      *> names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WFANREC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "wfanrec.dat".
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
<<         WRITE R1 FROM R2.
           CLOSE F.
           OPEN INPUT F.
           READ F AT END DISPLAY "NO RECORD".
           DISPLAY R2.
           CLOSE F.
           STOP RUN.
