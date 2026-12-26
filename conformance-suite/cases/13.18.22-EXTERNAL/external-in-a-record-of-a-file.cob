      *>--- conformance-case
      *> id: external-in-a-record-of-a-file
      *> rules: [SR-13.18.22.3-1, 2014-SR-13.18.22.2-1,
      *>    2002-SR-13.16.20.2-1, 1985-SR-X.4.5.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: external-in-a-record-of-a-file-control
      *> source-format: fixed
      *>---
      *> §2002:13.16.20.2 SR1: "The EXTERNAL clause may be specified
      *> only in file description entries or in record description
      *> entries in the working-storage section." §1985:X.4.5.3 SR1
      *> says the same; §2014:13.18.22.2 SR1 and §2023:13.18.22.3 SR1
      *> name the entries of level 1 in the working-storage section.
      *> The marked entry is a record description entry of the file
      *> section, and its file description entry has no EXTERNAL
      *> clause. Fails if the clause on the record is taken for one on
      *> the file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28XF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m28xf.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
<<     01  F-REC PIC X(3) EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN".
           STOP RUN.
