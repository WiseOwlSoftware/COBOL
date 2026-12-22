      *>--- conformance-case
      *> id: pb7891-condition-of-a-type-in-constant-record
      *> rules: [SR-13.18.63.3-25, 2014-SR-13.18.63.2-9,
      *>    GR-13.18.57.4-1, 2014-GR-13.18.57.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7891.
      *> §2023:13.18.63.3 SR25: a format 3 VALUE clause shall not be
      *> specified "in any data description entry subordinate to a data
      *> description entry that contains the CONSTANT RECORD clause".
      *> The type brings Y-A into R (§2023:13.18.57.4 GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7891N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 Y PIC X VALUE "A".
             88 Y-A VALUE "A".
       01 R CONSTANT RECORD.
          05 C TYPE T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY Y
           STOP RUN.
