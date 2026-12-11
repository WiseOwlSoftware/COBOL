      *>--- conformance-case
      *> id: pb5577-content-entry-false
      *> rules: [FMT-13.18.63.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.63.2 format 5, the content-validation entry:
      *> "{ VALUE | VALUES } { literal-5 [ THROUGH literal-6 ] } ...
      *> [ IN alphabet-name-1 ] [ IS | ARE ] { INVALID | VALID }
      *> [ WHEN condition-1 ]" has no WHEN SET TO FALSE phrase, which is
      *> format 3's alone. An entry that writes both is refused by name,
      *> COBOL9446 (kb/Work PB5577 stage S3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577CF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 QTY-REC.
          05 QTY      PIC 99.
             88 QTY-OK VALUES 1 THRU 50 FALSE 0 VALID.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE"
           STOP RUN.
