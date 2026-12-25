      *>--- conformance-case
      *> id: c13n2-value-numeric-on-alphanumeric
      *> rules: [1985-GR-VI.5.15.4-1]
      *> flag: {kind: syntax, at: [85], why: "the literal and the PICTURE
      *>    clause are both written in the entry"}
      *> control: c13n2-value-numeric-on-alphanumeric-ok
      *> source-format: fixed
      *>---
      * §1985:VI.5.15.4 GR1b: the VALUE clause of an alphanumeric item
      * holds nonnumeric literals only. The literal here is numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2VNA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 W PIC X(3) VALUE 123.
       PROCEDURE DIVISION.
       MAIN-P0.
           DISPLAY "DONE".
           STOP RUN.
