      *>--- conformance-case
      *> id: pb7891-condition-of-same-as-in-constant-record
      *> rules: [SR-13.18.63.3-25, 2014-SR-13.18.63.2-9,
      *>    GR-13.18.49.4-1, 2014-GR-13.18.49.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7891.
      *> §2023:13.18.63.3 SR25: a format 3 VALUE clause shall not be
      *> specified "in any data description entry subordinate to a data
      *> description entry that contains the CONSTANT RECORD clause". C
      *> has the condition-name of S (§2023:13.18.49.4 GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7891O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X VALUE "A".
          88 S-A VALUE "A".
       01 R CONSTANT RECORD.
          05 C SAME AS S.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY C
           STOP RUN.
