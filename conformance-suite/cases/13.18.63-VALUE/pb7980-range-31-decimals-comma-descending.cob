      *>--- conformance-case
      *> id: pb7980-range-31-decimals-comma-descending
      *> rules: [SR-13.18.63.3-26, 2014-SR-13.18.63.2-21,
      *>     2002-SR-13.16.61.2-18]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7980. A descending 31-decimal range where the
      *> decimal separator is the comma. "when literal-2 is of a class
      *> other than alphanumeric or national, the value of literal-2
      *> shall be less than the value of literal-3" (§2002:13.16.61.2
      *> SR18 a), §2014:13.18.63.2 SR21 a), §2023:13.18.63.3 SR26 a)).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7980RC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC V9(31) VALUE ,5.
          88 C VALUE
             ,1234567890123456789012345678903
             THRU ,1234567890123456789012345678901.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED"
           STOP RUN.
