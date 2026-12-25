      *>--- conformance-case
      *> id: constant-byte-length-data-name-subscript
      *> rules: [2014-SR-13.10.2-3, SR-13.10.3-3]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: constant-byte-length-data-name-subscript-ok
      *> source-format: fixed
      *>---
      *> §2023:13.10.3 SR3: all subscripts of data-name-1 (BYTE-LENGTH OF) shall
      *> be literals.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONBLSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  I PIC 9 VALUE 2.
       01  T.
           05  E PIC X(3) OCCURS 4.
<<     01  K CONSTANT AS BYTE-LENGTH OF E (I).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
