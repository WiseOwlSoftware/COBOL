      *>--- conformance-case
      *> id: occurs-depending-counter-in-the-last-byte
      *> rules: [2002-SR-13.16.36.2-18, 2014-SR-13.18.38.2-20,
      *>    SR-13.18.38.3-20]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: occurs-depending-counter-in-the-last-byte-control
      *> source-format: fixed
      *>---
      *> §2014:13.18.38.2 SR20 (§2002:13.16.36.2 SR18, §2023:13.18.38.3
      *> SR20): "The data item defined by data-name-1 shall not occupy a
      *> byte position within the range of the first byte position
      *> defined by the data description entry containing the OCCURS
      *> clause and the last byte position defined by the record
      *> description entry containing that OCCURS clause."
      *> T stands at the bytes 5 to 7 of R, and R2 describes the same
      *> record area. N7 is byte 7, the last one of R; N4, the counter
      *> of the control, is byte 4, the last one before the range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCDLST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "ocdlst.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 A PIC X(4).
<<         05 T PIC X OCCURS 1 TO 3 DEPENDING ON N7.
       01  R2.
           05 FILLER PIC X(3).
           05 N4 PIC 9.
           05 FILLER PIC X(2).
           05 N7 PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
