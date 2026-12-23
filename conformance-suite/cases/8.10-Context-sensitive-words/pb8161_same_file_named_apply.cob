      *>--- conformance-case
      *> id: pb8161_same_file_named_apply
      *> rules: [GR-8.10-p1, 2002-GR-8.10-p1, 2014-GR-8.10-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8161 - a file named APPLY in the list of a SAME
      *> clause. The APPLY COMMIT clause of COBOL-2023 is the first of
      *> the I-O-CONTROL paragraph, so no format prints APPLY after a
      *> file-name of the list, and the earlier editions have no such
      *> word.
      *> §2002:8.10, §2014:8.10, §2023:8.10: "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8161A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-1 ASSIGN TO "pb8161a1.dat".
           SELECT APPLY ASSIGN TO "pb8161a2.dat".
           SELECT F-3 ASSIGN TO "pb8161a3.dat".
       I-O-CONTROL.
           SAME RECORD AREA FOR F-1 APPLY F-3.
       DATA DIVISION.
       FILE SECTION.
       FD  F-1.
       01  R-1 PIC X.
       FD  APPLY.
       01  R-2 PIC X.
       FD  F-3.
       01  R-3 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT APPLY
           WRITE R-2 FROM "Q"
           CLOSE APPLY
           OPEN INPUT APPLY
           READ APPLY
           DISPLAY R-2
           CLOSE APPLY
           STOP RUN.
