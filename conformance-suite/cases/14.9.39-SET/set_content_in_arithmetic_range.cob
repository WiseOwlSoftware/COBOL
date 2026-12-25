      *>--- conformance-case
      *> id: set_content_in_arithmetic_range
      *> rules: [GR-14.9.39.4-32, GR-14.9.39.4-36, 2014-GR-14.9.35.3-32,
      *>    2014-GR-14.9.35.3-36, FMT-14.9.39.2, 2014-FMT-14.9.35.1]
      *> accept: {from: 2014}
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> Fails if IN-ARITHMETIC-RANGE is refused, takes the limit of the
      *> arithmetic when that of the item is the closer one, or loses
      *> the sign.
      *> §2023:14.9.39.4 GR32 b) and GR36 b) (§2014:14.9.35.3 GR32 b)
      *> and GR36 b)): the content is the limit of the item or that of
      *> the arithmetic, "whichever is closer to zero" for
      *> FARTHEST-FROM-ZERO and "whichever is farther from zero" for
      *> NEAREST-TO-ZERO. Standard-decimal arithmetic holds every value
      *> of S and U (§2023:8.8.1.5), so the limits are those of the
      *> pictures.
      *> GR32 c) and GR36 c): the sign is that of the SIGN phrase,
      *> otherwise positive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETCARNG.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC S9(4)V99 VALUE -5.
       01 U PIC 9(3) VALUE 5.
       01 E PIC +9(4).99.
       PROCEDURE DIVISION.
       M-P.
           SET CONTENT OF S U TO FARTHEST-FROM-ZERO
               IN-ARITHMETIC-RANGE
           PERFORM SHOW
           MOVE U TO E
           DISPLAY "U " E
           SET CONTENT OF S TO FARTHEST-FROM-ZERO
               IN-ARITHMETIC-RANGE SIGN NEGATIVE
           PERFORM SHOW
           SET CONTENT OF S TO FARTHEST-FROM-ZERO
               IN-ARITHMETIC-RANGE SIGN POSITIVE
           PERFORM SHOW
           SET CONTENT OF S TO FARTHEST-FROM-ZERO SIGN NEGATIVE
           PERFORM SHOW
           SET CONTENT OF S U TO NEAREST-TO-ZERO
               IN-ARITHMETIC-RANGE
           PERFORM SHOW
           MOVE U TO E
           DISPLAY "U " E
           SET CONTENT OF S TO NEAREST-TO-ZERO
               IN-ARITHMETIC-RANGE SIGN NEGATIVE
           PERFORM SHOW
           STOP RUN.
       SHOW.
           MOVE S TO E
           DISPLAY "S " E.
