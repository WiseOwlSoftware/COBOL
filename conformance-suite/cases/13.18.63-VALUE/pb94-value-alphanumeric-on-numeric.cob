      *>--- conformance-case
      *> id: pb94-value-alphanumeric-on-numeric
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2,
      *>    2002-SR-13.16.61.2-2, 1985-GR-VI.5.15.4-1]
      *> flag: {kind: syntax, at: {from: 85}, why: "the literal and the PICTURE clause are both written in the entry"}
      *> control: pb94-value-alphanumeric-on-numeric-ok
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
      * This leg: the literal of a numeric item is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB94N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 W PIC 99 VALUE "7".
       PROCEDURE DIVISION.
       MAIN-P0.
           DISPLAY "DONE".
           STOP RUN.
