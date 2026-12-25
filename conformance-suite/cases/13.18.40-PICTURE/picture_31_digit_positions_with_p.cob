      *>--- conformance-case
      *> id: picture_31_digit_positions_with_p
      *> rules: [GR-13.18.40.4-14, 2014-GR-13.18.40.3-13,
      *>    2002-GR-13.16.38.3-13]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of picture-32-digit-positions-with-p-flagged: 30 symbols
      *> 9 and one symbol P are 31 digit positions, the maximum of
      *> §2023:13.18.40.3 SR14.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICP31D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(30)P.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
