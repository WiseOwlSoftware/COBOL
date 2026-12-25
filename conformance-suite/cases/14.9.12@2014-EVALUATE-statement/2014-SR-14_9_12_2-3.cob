      *>--- conformance-case
      *> id: 2014-SR-14_9_12_2-3
      *> rules: [2002-SR-14.8.12.2-3, 2014-SR-14.9.12.2-3,
      *>    SR-14.9.13.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-14_9_12_2-3-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 (§2014:14.9.12.2, §2002:14.8.12.2) SR3: for
      *> operands that are not national the alphabet-name shall name an
      *> alphabet of an alphanumeric collating sequence. NREV is a
      *> national one. The control names AL. Fails if the marked line is
      *> accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S51F1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NREV FOR NATIONAL IS N"CBA"
           ALPHABET AL IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN.
<<         EVALUATE X WHEN "A" THRU "C" IN NREV DISPLAY "IN"
             WHEN OTHER DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
