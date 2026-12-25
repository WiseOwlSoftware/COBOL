      *>--- conformance-case
      *> id: move_zero_length_literal_is_space
      *> rules: [GR-14.9.25.4-2, 2014-GR-14.9.24.3-2,
      *>    2014-GR-14.6.8.4-p1, GR-14.6.8.5-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.25.4 GR2 (§2014:14.9.24.3 GR2): "If literal-1 is
      *> an alphanumeric or national zero-length literal and the
      *> receiving operand is other than a dynamic-length elementary
      *> item, literal-1 is treated as if it were the figurative
      *> constant SPACE."
      *> The items hold question marks before. The edited item gets
      *> spaces around its inserted stroke.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVZLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X3 PIC X(3) VALUE "???".
       01 XE PIC XX/XX VALUE "?????".
       01 N3 PIC N(3) VALUE N"???".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "" TO X3 XE
           DISPLAY "[" X3 "] [" XE "]"
           MOVE N"" TO N3
           IF N3 = N"   "
               DISPLAY "NATIONAL SPACES"
           ELSE
               DISPLAY "NATIONAL IS WRONG"
           END-IF
           STOP RUN.
