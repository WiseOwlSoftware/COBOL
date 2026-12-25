      *>--- conformance-case
      *> id: c13d-occurs-depending-inside-range
      *> rules: [SR-13.18.38.3-20, 2014-SR-13.18.38.2-20,
      *>     2002-SR-13.16.36.2-18, 1985-SR-VI.5.8.3-7]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-occurs-depending-inside-range-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR20: data-name-1 shall not occupy a byte
      *> position between the first byte of the OCCURS entry and the
      *> last byte of its record. N, described in a second record of
      *> the same file, stands at byte 5, the first byte of T.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D417.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c13d417.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 A PIC X(4).
<<         05 T PIC X OCCURS 1 TO 3 DEPENDING ON N.
       01  R2.
           05 FILLER PIC X(4).
           05 N PIC 9.
       WORKING-STORAGE SECTION.
       01  M PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
