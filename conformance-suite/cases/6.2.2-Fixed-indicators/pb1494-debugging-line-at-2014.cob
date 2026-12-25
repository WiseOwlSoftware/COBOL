      *>--- conformance-case
      *> id: pb1494-debugging-line-at-2014
      *> rules: [SR-6.2.2-p1, 2014-SR-6.2.1-p1, GR-6.3.3-p1,
      *>    2014-GR-6.3.2-p1]
      *> flag: {kind: syntax, at: {from: 2014}, why: "the character
      *>    stands in the indicator area of a line of the source text"}
      *> control: fixed_form_indicators
      *> source-format: fixed
      *>---
      *> §2014:6.2.1 (§2023:6.2.2) lists the fixed indicators: the
      *> asterisk and the slant for a comment line, the hyphen for a
      *> continuation line and the space for any other. The letter D of
      *> the marked line indicated a debugging line at 1985 and 2002
      *> (§2002:6.1.1) and is not in the list since 2014. The indicator
      *> area "identifies the type of a source line in accordance with
      *> the indicators specified in 6.2.1, Fixed indicators"
      *> (§2014:6.3.2; §2023:6.3.3).
      *> Fails if the line is still taken in silence as a debugging
      *> line, a comment or a line of source.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1494D14.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "ONE".
<<    D    DISPLAY "DEBUG".
           DISPLAY "TWO".
           STOP RUN.
