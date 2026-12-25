      *>--- conformance-case
      *> id: evaluate_directive_each_phrase_on_its_line
      *> rules: [SR-7.3.13.3-2, 2014-SR-7.3.10.2-2, SR-7.3.13.3-3,
      *>    SR-7.3.13.3-5, SR-7.3.13.3-6, SR-7.3.13.3-7, SR-7.3.3-3,
      *>    FMT-7.3.13.2, SR-7.3.13.3-11, SR-7.3.13.3-14,
      *>    2014-SR-7.3.10.2-14, 2002-SR-7.2.10.2-14,
      *>    2002-SR-7.2.10.2-2, 2014-SR-7.3.10.2-3, 2002-SR-7.2.10.2-3,
      *>    2014-SR-7.3.10.2-5, 2002-SR-7.2.10.2-5, 2014-SR-7.3.10.2-6,
      *>    2002-SR-7.2.10.2-6, 2014-SR-7.3.10.2-7, 2002-SR-7.2.10.2-7,
      *>    2014-SR-7.3.2-3, 2002-SR-7.2.2-3, 2014-SR-7.3.10.2-11,
      *>    2002-SR-7.2.10.2-11, 2002-SR-7.2.2-1, 2014-SR-7.3.2-1,
      *>    SR-7.3.3-1, 2014-GR-7.3.10.3-4, GR-7.3.13.4-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 (§2014:7.3.10.2, §2002:7.2.10.2): each phrase of
      *> the EVALUATE directive is specified entirely on one line (SR2
      *> to SR7), and the operands are numeric throughout (SR11, SR14).
      *> The control of 7 flagged tests.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVLINES.
       PROCEDURE DIVISION.
       MAIN-P.
       >>EVALUATE 1 + 1
       >>WHEN 3 THROUGH 4
           DISPLAY "MORE"
       >>WHEN 2
           DISPLAY "TWO"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
           STOP RUN.
