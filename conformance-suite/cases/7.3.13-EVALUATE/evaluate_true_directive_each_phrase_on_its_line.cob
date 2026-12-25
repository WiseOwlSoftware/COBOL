      *>--- conformance-case
      *> id: evaluate_true_directive_each_phrase_on_its_line
      *> rules: [SR-7.3.13.3-2, 2014-SR-7.3.10.2-2,
      *>    2002-SR-7.2.10.2-2, SR-7.3.13.3-3, 2014-SR-7.3.10.2-3,
      *>    2002-SR-7.2.10.2-3, SR-7.3.13.3-5, 2014-SR-7.3.10.2-5,
      *>    2002-SR-7.2.10.2-5, SR-7.3.13.3-6, 2014-SR-7.3.10.2-6,
      *>    2002-SR-7.2.10.2-6, SR-7.3.13.3-7, 2014-SR-7.3.10.2-7,
      *>    2002-SR-7.2.10.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR2, SR3, SR5, SR6 and SR7 (§2014:7.3.10.2,
      *> §2002:7.2.10.2) hold for all formats: in format 2 too, each
      *> phrase of the EVALUATE directive begins on a new line and is
      *> specified entirely on that line, and text-2 begins on a new
      *> line. The control of 9 flagged tests.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVTLINES.
       PROCEDURE DIVISION.
       >>DEFINE V AS 2
       MAIN-P.
       >>EVALUATE TRUE
       >>WHEN V = 3
           DISPLAY "THREE"
       >>WHEN V = 1
           DISPLAY "ONE"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
           STOP RUN.
