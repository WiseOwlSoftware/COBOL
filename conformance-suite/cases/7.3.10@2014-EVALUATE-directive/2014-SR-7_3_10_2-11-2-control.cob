      *>--- conformance-case
      *> id: 2014-SR-7_3_10_2-11-2-control
      *> rules: [2014-SR-7.3.10.2-11, 2002-SR-7.2.10.2-11,
      *>    SR-7.3.13.3-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-7_3_10_2-11-2: the object is boolean,
      *> as the subject is, and equal to it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G7EVBN-C.
       PROCEDURE DIVISION.
       MAIN-P.
       >>EVALUATE B"1"
       >>WHEN B"1"
           DISPLAY "ONE"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
           STOP RUN.
