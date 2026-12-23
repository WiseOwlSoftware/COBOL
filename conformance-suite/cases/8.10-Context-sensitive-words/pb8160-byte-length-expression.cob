      *>--- conformance-case
      *> id: pb8160-byte-length-expression
      *> rules: [SR-8.10-T1.16, 2002-SR-8.10-T1.8, 2014-SR-8.10-T1.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8160 - the constant entry permits BYTE-LENGTH
      *> directly after AS, so BYTE-LENGTH + 1 is no expression over
      *> the constant of that name.
      *> §2002:8.10, §2014:8.10, §2023:8.10: "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8160D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BYTE-LENGTH CONSTANT AS 4.
       01  W-X PIC X(3).
       01  C-1 CONSTANT AS BYTE-LENGTH + 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY C-1
           STOP RUN.
