      *>--- conformance-case
      *> id: suite14_picture_floating_exponent_forms
      *> rules: [GR-13.18.40.4-13, 2014-GR-13.18.40.3-12,
      *>    2014-GR-13.18.40.3-13]
      *> accept: {from: 2014}
      *> requires: [A.3-1]
      *> source-format: fixed
      *>---
      *> §2014:13.18.40.3 GR12: "The exponent shall be '+9', '+99',
      *> '+999', '+9999', or '+9(n)' where n = 1, 2, 3, or 4."
      *> The exponent of a floating-point numeric-edited item is written
      *> as +9 with one to four symbols, or with the repetition form
      *> +9(n); each gives the number of exponent digits it names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1YFAMMB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC 9.99E+9999.
       01 E2 PIC 9.99E+9(2).
       01 E3 PIC 9.99E+9.
       01 E4 PIC -9.9E+9(3).
       01 E5 PIC 9.9E+99.
       01 E6 PIC 9.9E+999.
       01 E7 PIC 9.9E+9(1).
       01 E8 PIC 9.9E+9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1230 TO E1
           DISPLAY E1
           MOVE 0.0456 TO E2
           DISPLAY E2
           MOVE 789 TO E3
           DISPLAY E3
           MOVE -25 TO E4
           DISPLAY E4
           MOVE 120 TO E5 E6 E7 E8
           DISPLAY E5
           DISPLAY E6
           DISPLAY E7
           DISPLAY E8
           STOP RUN.
