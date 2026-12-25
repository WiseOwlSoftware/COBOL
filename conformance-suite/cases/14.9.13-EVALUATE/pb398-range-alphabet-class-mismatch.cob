      *>--- conformance-case
      *> id: pb398-range-alphabet-class-mismatch
      *> rules: [2002-SR-14.8.12.2-3, 2014-SR-14.9.12.2-3,
      *>    SR-14.9.13.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb398-range-alphabet-class-mismatch-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 (§2014:14.9.12.2, §2002:14.8.12.2) SR3: for
      *> national operands the alphabet-name shall name an alphabet of a
      *> national collating sequence. AL is an alphanumeric one. The
      *> control makes the operands alphanumeric. Fails if the marked
      *> line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB398NEG5.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NB PIC N VALUE N"B".
       PROCEDURE DIVISION.
       MAIN-P.
<<         EVALUATE WS-NB WHEN N"A" THRU N"C" IN AL DISPLAY "IN"
               WHEN OTHER                DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
