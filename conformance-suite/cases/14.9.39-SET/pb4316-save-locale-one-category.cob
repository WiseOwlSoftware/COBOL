      *>--- conformance-case
      *> id: pb4316-save-locale-one-category
      *> rules: [2002-FMT-14.8.35.1, 2014-FMT-14.9.35.1, FMT-14.9.39.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB4316 - the save-locale format of SET is SET identifier TO LOCALE followed by LC_ALL or USER-DEFAULT
      *>   (§2002:14.8.35.1 Format 11, §2014:14.9.35.1 Format 12, §2023:14.9.39.2 Format 12).
      *>   LC_TIME is a category of SET LOCALE's own format and no operand of this one: a whole locale is saved.
      *>   The refusal names the format and the word: COBOL1666.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4316A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LP USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET LP TO LOCALE LC_TIME.
           STOP RUN.
