      *>--- conformance-case
      *> id: pb8160-default-none-qualified
      *> rules: [SR-8.10-T2.29, 2002-SR-8.10-T1.35,
      *>     2014-SR-8.10-T1.47]
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8160 - the DEFAULT clause permits NONE after
      *> DEFAULT, so NONE OF G-1 is no reference to the item NONE of
      *> G-1.
      *> §2002:8.10, §2014:8.10, §2023:8.10: "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8160M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G-1.
           05  NONE PIC 99 VALUE 9.
       01  REC-1.
           05  B-1 PIC 99 VALUE 7 DEFAULT NONE OF G-1.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "XY" TO REC-1
           VALIDATE REC-1
           DISPLAY REC-1
           STOP RUN.
