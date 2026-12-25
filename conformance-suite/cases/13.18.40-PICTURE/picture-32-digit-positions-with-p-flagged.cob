      *>--- conformance-case
      *> id: picture-32-digit-positions-with-p-flagged
      *> rules: [GR-13.18.40.4-14, 2014-GR-13.18.40.3-13,
      *>    2002-GR-13.16.38.3-13]
      *> flag: {kind: syntax, at: {from: 2002}, why: "§2023:13.18.40.3
      *>    SR14: 1 through 31 digit positions; each P is counted"}
      *> control: picture_31_digit_positions_with_p
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.4 GR14, P: "each symbol 'P' is counted in the
      *> maximum number of digit positions". 30 symbols 9 and 2 symbols P
      *> are 32 digit positions; at most 31 are permitted
      *> (§2023:13.18.40.3 SR14). Fails if the symbols P are not counted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICP32D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC 9(30)PP.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
