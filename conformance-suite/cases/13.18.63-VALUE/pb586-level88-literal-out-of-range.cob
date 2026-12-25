      *>--- conformance-case
      *> id: pb586-level88-literal-out-of-range
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2,
      *>    2002-SR-13.16.61.2-2, 1985-SR-VI.5.15.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb586-level88-literal-out-of-range-ok
      *> source-format: fixed
      *>---
      * §2023:13.18.63.3 SR2: "If the category of the subject of the entry
      * is numeric, all literals in the VALUE clause shall be numeric and
      * shall be permissible values within the range indicated by the
      * PICTURE clause or the USAGE clause. The values specified shall be
      * representable exactly in the subject of the entry, without
      * truncation of leading or trailing nonzero digits, except under the
      * following circumstances" (§2002:13.16.61.2 SR2 states the same and
      * adds that a position of the symbol P holds zero).
      * This leg: a condition-name value outside the range of PICTURE
      * 9(2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB586L88RNG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(2).
<<     88 C-BIG VALUE 12345.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DONE"
           STOP RUN.
