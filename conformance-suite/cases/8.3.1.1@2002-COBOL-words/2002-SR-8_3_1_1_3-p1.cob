      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_3-p1
      *> rules: [2002-SR-8.3.1.1.3-p1, 2014-SR-8.3.1.1.3-p1,
      *>    SR-8.3.2.4.1-p1, SR-8.3.2.1-1, 2014-SR-8.3.1.1-1,
      *>    2002-SR-8.3.1.1-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-8_3_1_1_3-p1-control
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.3 p1, §2014:8.3.1.1.3 p1, §2023:8.3.2.4.1 p1:
      *> "Reserved words shall not be used as system-names or
      *> user-defined words."
      *> ADD is reserved at every edition (§2002:8.9, §2014:8.9,
      *> §2023:8.9), and the marked entry gives an item that name.
      *> Fails if a reserved word is taken as a data-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSVTSTF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 ADD PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
