      *>--- conformance-case
      *> id: suite02_picture_floating_forms
      *> rules: [2002-GR-13.16.38.3-12]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.3 GR12 b): the significand of a
      *> floating-point edited item is a valid character-string of
      *> a numeric item or of a fixed-point numeric-edited item
      *> without floating insertion and zero suppression, and the
      *> exponent is +9, +99, +999 or +9(n). The value 12.5 is 1.25
      *> times ten. The control of
      *> g2002-pic-float-edited-exponent-4-refused and
      *> suite02-floating-significand. A compiler that takes E as
      *> text prints other characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02PFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC +9.99E+9.
       01  E2 PIC 9.99E+99.
       01  E3 PIC +9.99E+999.
       01  E4 PIC +9.99E+9(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 12.5 TO E1 E2 E3 E4
           DISPLAY "[" E1 "][" E2 "][" E3 "][" E4 "]"
           STOP RUN.
