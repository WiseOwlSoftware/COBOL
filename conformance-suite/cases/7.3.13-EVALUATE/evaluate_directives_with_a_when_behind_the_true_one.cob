      *>--- conformance-case
      *> id: evaluate_directives_with_a_when_behind_the_true_one
      *> rules: [SR-7.3.13.3-11, 2014-SR-7.3.10.2-11,
      *>    2002-SR-7.2.10.2-11, SR-7.3.13.3-14, 2014-SR-7.3.10.2-14,
      *>    2002-SR-7.2.10.2-14, SR-7.3.13.3-15, 2014-SR-7.3.10.2-15,
      *>    2002-SR-7.2.10.2-15, SR-7.3.13.3-16, 2014-SR-7.3.10.2-16,
      *>    2002-SR-7.2.10.2-16]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR11, SR14, SR15 and SR16 (§2014:7.3.10.2,
      *> §2002:7.2.10.2) hold for the operand of each WHEN phrase. In
      *> each of the three directives the first WHEN phrase is true,
      *> and the operand of the second is of the category of the
      *> subject and well formed.
      *> The control of 4 flagged tests, each with one fault in a
      *> second WHEN phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVBEHIND.
       PROCEDURE DIVISION.
       >>DEFINE V AS 1
       MAIN-P.
       >>EVALUATE 1
       >>WHEN 1
           DISPLAY "NUMERIC ONE"
       >>WHEN 2
           DISPLAY "NUMERIC TWO"
       >>END-EVALUATE
       >>EVALUATE B"1"
       >>WHEN B"1"
           DISPLAY "BOOLEAN ONE"
       >>WHEN B"1" B-AND B"0"
           DISPLAY "BOOLEAN ZERO"
       >>END-EVALUATE
       >>EVALUATE TRUE
       >>WHEN V = 1
           DISPLAY "V ONE"
       >>WHEN V = 2
           DISPLAY "V TWO"
       >>END-EVALUATE
           STOP RUN.
