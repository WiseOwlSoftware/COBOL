      *>--- conformance-case
      *> id: read-into-own-record-area
      *> rules: [2002-SR-14.8.29.2-2, 1985-SR-VII.4.4.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: read-into-own-record-area-control
      *>---
      *> §1985:VII.4.4.3 SR1, §2002:14.8.29.2 SR2: not the same storage area.
      *> R2 is the second record description entry of the file, so it
      *> has the storage area of the first under another name. A
      *> compiler that compares the names alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDSAME.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdsame.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
<<         READ F INTO R2 AT END CONTINUE END-READ.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
