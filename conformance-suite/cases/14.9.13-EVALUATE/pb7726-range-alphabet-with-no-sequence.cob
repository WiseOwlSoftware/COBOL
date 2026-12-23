      *>--- conformance-case
      *> id: pb7726-range-alphabet-with-no-sequence
      *> rules: [SR-14.9.13.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> UTF-8 names a coded character set only (§2002:12.2.6.3 GR7,
      *> §2014:12.3.6.3 GR7, §2023:12.3.7.4 GR7), so it gives a range
      *> no collating sequence. (kb/Work PB7726)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET U FOR NATIONAL IS UTF-8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC N.
          88 C VALUE N"a" THRU N"z" IN U.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
