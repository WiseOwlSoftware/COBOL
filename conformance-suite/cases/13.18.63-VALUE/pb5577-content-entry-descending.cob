      *>--- conformance-case
      *> id: pb5577-content-entry-descending
      *> rules: [SR-13.18.63.3-38, SR-13.18.63.3-36,
      *>    2014-SR-13.18.63.2-31]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.63.3 SR38a: "when literal-6 is of a class other
      *> than alphanumeric or national, the value of literal-5 shall be
      *> less than the value of literal-6." A content-validation entry
      *> written VALUES 50 THRU 1 VALID is refused, as the same range of
      *> a condition-name entry is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577CD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 QTY-REC.
          05 QTY      PIC 99.
             88 VALUES 50 THRU 1 VALID.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE"
           STOP RUN.
