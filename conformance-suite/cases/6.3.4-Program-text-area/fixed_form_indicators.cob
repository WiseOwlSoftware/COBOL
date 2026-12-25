      *>--- conformance-case
      *> id: fixed_form_indicators
      *> rules: [SR-6.2.2-p1, SR-6.3.1-p7, SR-6.3.4-2,
      *>    2014-SR-6.2.1-p1, 2014-SR-6.3-p7, 2002-SR-6.2-p7,
      *>    2014-SR-6.3.3-2, 2002-SR-6.1.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:6.2.2 (§2014:6.2.1): the fixed indicators are the
      *> asterisk, the slant, the hyphen and the space.
      *> The control of letter-in-the-indicator-area.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INDICS.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "ONE".
      *    DISPLAY "COMMENT".
           DISPLAY "TWO".
           STOP RUN.
