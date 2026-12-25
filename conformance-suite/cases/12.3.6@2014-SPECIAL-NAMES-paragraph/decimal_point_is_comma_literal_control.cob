      *>--- conformance-case
      *> id: decimal_point_is_comma_literal_control
      *> rules: [2014-GR-12.3.6.3-14, 2002-GR-12.2.6.3-14,
      *>    GR-12.3.7.4-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-GR-12_3_6_3-14-2: the comma is the decimal
      *> separator of the literal and of the picture character-string.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DPCLITC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(5)V99.
       01 E PIC Z(4)9,99.
       PROCEDURE DIVISION.
           MOVE 12,5 TO N
           MOVE N TO E
           DISPLAY E
           STOP RUN.
