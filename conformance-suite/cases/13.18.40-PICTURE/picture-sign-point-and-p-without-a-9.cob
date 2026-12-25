      *>--- conformance-case
      *> id: picture-sign-point-and-p-without-a-9
      *> rules: [GR-13.18.40.4-11, 2014-GR-13.18.40.3-11,
      *>    2002-GR-13.16.38.3-11]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the string
      *>    of the PICTURE clause has no symbol 9, which the source
      *>    text shows"}
      *> control: picture_sign_point_and_p_with_a_9
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.4 GR11, §2014:13.18.40.3 GR11,
      *> §2002:13.16.38.3 GR11: to define an item as fixed-point
      *> numeric, the character-string "shall include at least one
      *> symbol '9'", and only besides it may have P, S and V. SVPPP
      *> has the three symbols in their order and no 9.
      *> Fails if the scaling positions P count as the digit positions
      *> that make a string numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICSVPN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  N PIC SVPPP.
       01  ED PIC 9.9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 0.0005 TO N
           MOVE N TO ED
           DISPLAY ED
           STOP RUN.
