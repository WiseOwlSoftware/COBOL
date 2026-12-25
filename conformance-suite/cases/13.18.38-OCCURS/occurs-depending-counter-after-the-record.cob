      *>--- conformance-case
      *> id: occurs-depending-counter-after-the-record
      *> rules: [SR-13.18.38.3-20, 2014-SR-13.18.38.2-20,
      *>    2002-SR-13.16.36.2-18, 1985-SR-VI.5.8.3-7]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR20 keeps the counter out of "the range of
      *> the first byte position defined by the data description
      *> entry containing the OCCURS clause and the last byte
      *> position defined by the record description entry containing
      *> that OCCURS clause". That range is the bytes 5 to 7 of the
      *> record area. N8 is byte 8, the first one after it, in the
      *> longer record R2, so the entry is legal.
      *> Fails if the compiler refuses every counter that stands
      *> behind the first byte of the table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCDAFT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "ocdaft.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05  A PIC X(4).
           05  T PIC X OCCURS 1 TO 3 DEPENDING ON N8.
       01  R2.
           05  FILLER PIC X(7).
           05  N8 PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
