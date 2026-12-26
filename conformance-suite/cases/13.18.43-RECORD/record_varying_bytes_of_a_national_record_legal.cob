      *>--- conformance-case
      *> id: record_varying_bytes_of_a_national_record_legal
      *> rules: [2002-SR-13.16.41.2-3, 2014-SR-13.18.43.2-3,
      *>    SR-13.18.43.3-4, 2002-GR-13.16.41.3-1,
      *>    2014-GR-13.18.43.3-1, GR-13.18.43.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of record-varying-bytes-of-a-national-record: two
      *> national characters of two to four bytes each take from 4 to 8
      *> bytes, which integer-2 and integer-3 permit. Fails if the two
      *> characters are compared with integer-2, which is 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECNATC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "recnatc.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD VARYING FROM 4 TO 8.
       01  R PIC N(2) USAGE NATIONAL.
       PROCEDURE DIVISION.
       M-P.
           DISPLAY "OK"
           STOP RUN.
