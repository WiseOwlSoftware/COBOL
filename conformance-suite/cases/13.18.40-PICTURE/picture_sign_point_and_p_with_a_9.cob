      *>--- conformance-case
      *> id: picture_sign_point_and_p_with_a_9
      *> rules: [GR-13.18.40.4-11, 2014-GR-13.18.40.3-11,
      *>    2002-GR-13.16.38.3-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.4 GR11, §2014:13.18.40.3 GR11,
      *> §2002:13.16.38.3 GR11: the character-string of a fixed-point
      *> numeric item has at least one 9 and "may contain a
      *> combination of symbols from the set 'P', 'S', and 'V'".
      *> The control of picture-sign-point-and-p-without-a-9: SVPPP9
      *> is one digit, three positions right of the assumed point, so
      *> N holds 0.0005 and ED shows it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICSVPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC SVPPP9.
       01  ED PIC 9.9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 0.0005 TO N
           MOVE N TO ED
           DISPLAY ED
           STOP RUN.
