      *>--- conformance-case
      *> id: if_directive_each_phrase_on_its_line
      *> rules: [SR-7.3.16.3-1, 2014-SR-7.3.14.2-1, SR-7.3.16.3-2,
      *>    2014-SR-7.3.14.2-2, SR-7.3.16.3-3, SR-7.3.16.3-4,
      *>    SR-7.3.3-3, SR-7.3.3-6, FMT-7.3.16.2, 2014-SR-7.3.2-4,
      *>    2014-SR-7.3.14.2-3, 2014-SR-7.3.14.2-4, SR-7.3.16.3-5,
      *>    2014-SR-7.3.14.2-5, SR-7.3.3-2, 2002-SR-7.2.13.2-1,
      *>    2002-SR-7.2.13.2-2, 2002-SR-7.2.13.2-3, 2002-SR-7.2.13.2-4,
      *>    2014-SR-7.3.2-3, 2002-SR-7.2.2-3, 2014-SR-7.3.2-6,
      *>    2002-SR-7.2.2-6, 2002-SR-7.2.13.2-5, 2014-SR-7.3.2-2,
      *>    2002-SR-7.2.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.16.3 SR1 to SR5 (§2014:7.3.14.2, §2002:7.2.13.2):
      *> each phrase of the IF directive, and each text, begins on a new
      *> line, and each phrase is specified entirely on its line.
      *> The control of 6 flagged tests.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFLINES.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 1
       >>IF V = 1
           DISPLAY "A"
       >>ELSE
           DISPLAY "B"
       >>END-IF
           STOP RUN.
