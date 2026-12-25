      *>--- conformance-case
      *> id: evaluate-range-of-two-classes
      *> rules: [1985-SR-VI.6.13.3-4, 2002-SR-14.8.12.2-4,
      *>    2014-SR-14.9.12.2-4, SR-14.9.13.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: evaluate-range-of-two-classes-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 (§2014:14.9.12.2, §2002:14.8.12.2) SR4: the two
      *> operands of a range-expression shall be of the same class and
      *> shall not be of class boolean, object or pointer (nor
      *> message-tag, §2023). (§1985:VI.6.13.3 SR4: of the same class.)
      *> LO is alphanumeric and HI numeric. The control makes both
      *> alphanumeric. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVRG2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X VALUE "B".
       01 LO PIC X VALUE "A".
       01 HI PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
<<         EVALUATE S WHEN LO THRU HI
                   DISPLAY "IN"
               WHEN OTHER
                   DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
