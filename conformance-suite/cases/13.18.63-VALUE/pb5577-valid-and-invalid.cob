      *>--- conformance-case
      *> id: pb5577-valid-and-invalid
      *> rules: [SR-13.18.63.3-37, 2014-SR-13.18.63.2-30]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.63.3 SR37 (ISO/IEC 1989:2002 §13.16.61.2 SR27):
      *> "The VALID phrase and the INVALID phrase shall not both be
      *> specified for the same conditional variable." Two
      *> content-validation entries of one item, one VALID and one
      *> INVALID, are refused by name, COBOL9446 (kb/Work PB5577 stage S3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577VI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 QTY-REC.
          05 QTY      PIC 99.
             88 VALUES 1 THRU 50 VALID.
             88 VALUE 13 INVALID.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE"
           STOP RUN.
