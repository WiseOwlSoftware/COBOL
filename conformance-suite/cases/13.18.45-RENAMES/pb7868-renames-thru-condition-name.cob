      *>--- conformance-case
      *> id: pb7868-renames-thru-condition-name
      *> rules: [SR-13.18.45.3-5, 2014-SR-13.18.45.2-5,
      *>     2002-SR-13.16.43.2-5, 1985-SR-VI.5.11.3-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7868. "Neither data-name-2 nor data-name-3 shall
      *> refer to an entry that is described with level-number 1, 66,
      *> 77, or 88" (2002 13.16.43.2 SR5, 2014 13.18.45.2 SR5, 2023
      *> 13.18.45.3 SR5). 1985 VI.5.11.3 SR4: "A 66 level entry cannot
      *> rename another 66 level entry nor can it rename a 77, 88, or
      *> 01 level entry." AON is a condition-name of the record. The
      *> control is pb1283_renames_legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7868B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC X(2) VALUE "ab".
             88 AON VALUE "ON".
          05 B PIC X(2) VALUE "cd".
       66 R1 RENAMES B.
       66 R2 RENAMES A THRU AON OF R.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY R1.
           STOP RUN.
