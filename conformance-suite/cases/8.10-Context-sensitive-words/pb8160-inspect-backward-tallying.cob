      *>--- conformance-case
      *> id: pb8160-inspect-backward-tallying
      *> rules: [SR-8.10-T1.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8160 - the INSPECT format of COBOL-2023 permits
      *> BACKWARD after INSPECT, so the word there is the keyword and
      *> the statement has no identifier-1.
      *> §2002:8.10, §2014:8.10, §2023:8.10: "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8160R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BACKWARD PIC X(4) VALUE "ABCA".
       01  N-1 PIC 9 VALUE 0.
       01  E-1 PIC 9/.
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT BACKWARD TALLYING N-1 FOR ALL "A"
           MOVE N-1 TO E-1
           DISPLAY E-1
           STOP RUN.
