      *>--- conformance-case
      *> id: letter-in-the-indicator-area
      *> rules: [SR-6.2.2-p1, SR-6.3.1-p7, SR-6.3.4-2,
      *>    2014-SR-6.2.1-p1, 2014-SR-6.3-p7, 2002-SR-6.2-p7,
      *>    2014-SR-6.3.3-2, 2002-SR-6.1.1-p1, GR-6.3.3-p1,
      *>    2014-GR-6.3.2-p1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the character
      *>    stands in the indicator area of a line of the source text"}
      *> control: fixed_form_indicators
      *> source-format: fixed
      *>---
      *> §2023:6.2.2 lists the fixed indicators: the asterisk and the
      *> slant for a comment line, the hyphen for a continuation line
      *> and the space for any other. The indicator area is the 7th
      *> character position (§2023:6.3.1). The marked line has the
      *> letter X there.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INDICS.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "ONE".
<<    X    DISPLAY "COMMENT".
           DISPLAY "TWO".
           STOP RUN.
