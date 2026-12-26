      *>--- conformance-case
      *> id: record-varying-bytes-of-a-national-record
      *> rules: [2002-SR-13.16.41.2-3, 2014-SR-13.18.43.2-3,
      *>    SR-13.18.43.3-4, 2002-GR-13.16.41.3-1,
      *>    2014-GR-13.18.43.3-1, GR-13.18.43.4-1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "both sizes
      *>    follow from the source text", conflict: "the RECORD
      *>    clause of the file description entry F, whose integer-3
      *>    is 8, and the record description entry R, which has
      *>    10 bytes or more"}
      *> control: record_varying_bytes_of_a_national_record_legal
      *> source-format: fixed
      *>---
      *> §2023:13.18.43.3 SR4 (§2014:13.18.43.2 SR3, §2002:13.16.41.2
      *> SR3): record descriptions shall not describe "records that
      *> contain a greater number of bytes than that specified by
      *> integer-3". R has five national characters, and a national
      *> character takes two bytes or more, so R has at least 10 bytes;
      *> integer-3 is 8. Fails if the characters are counted, of which
      *> there are five.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECNATB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "recnatb.dat".
       DATA DIVISION.
       FILE SECTION.
<<     FD  F RECORD VARYING FROM 4 TO 8.
<<     01  R PIC N(5) USAGE NATIONAL.
       PROCEDURE DIVISION.
       M-P.
           DISPLAY "OK"
           STOP RUN.
