      *>--- conformance-case
      *> id: sort-record-in-rewrite
      *> rules: [SR-13.4.6.3-4, 2014-SR-13.4.5.2-4,
      *>    2002-SR-13.3.5.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: sort-record-in-rewrite-control
      *> requires: [A.3-35]
      *> source-format: fixed
      *>---
      *> §2023:13.4.6.3 SR4 (§2014:13.4.5.2 SR4, §2002:13.3.5.2 SR4):
      *> "A record description entry associated with file-name-1 shall
      *> not be specified in an input-output statement other than
      *> following the word FROM or the word INTO." S-TWO, the second
      *> record of the sort file, is the record that the REWRITE
      *> statement names.
      *> Fails if only WRITE is looked at, or only the first record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420SRR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m420srrf.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT S ASSIGN TO "m420srrs.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(4).
       SD  S.
       01  S-ONE PIC X(4).
       01  S-TWO PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.
       NEVER-P.
<<         REWRITE S-TWO FROM F-REC.
