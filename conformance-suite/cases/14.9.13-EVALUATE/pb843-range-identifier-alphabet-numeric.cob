      *>--- conformance-case
      *> id: pb843-range-identifier-alphabet-numeric
      *> rules: [2002-SR-14.8.12.2-3, 2014-SR-14.9.12.2-3,
      *>    SR-14.9.13.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb843-range-identifier-alphabet-numeric-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 (§2014:14.9.12.2, §2002:14.8.12.2) SR3: an
      *> alphabet-name "may be specified only when" the operands of the
      *> THROUGH phrase are of class alphabetic, alphanumeric or
      *> national. These are numeric. The control makes them
      *> alphanumeric. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB843NEG2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N  PIC 9 VALUE 5.
       01 WS-LO PIC 9 VALUE 1.
       01 WS-HI PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
<<         EVALUATE WS-N WHEN WS-LO THRU WS-HI IN AL DISPLAY "IN"
               WHEN OTHER                  DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
