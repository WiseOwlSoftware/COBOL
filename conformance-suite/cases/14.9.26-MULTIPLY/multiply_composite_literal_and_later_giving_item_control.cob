      *>--- conformance-case
      *> id: multiply_composite_literal_and_later_giving_item_control
      *> rules: [SR-14.9.26.3-4, 2014-SR-14.9.25.2-4,
      *>    2002-SR-14.8.25.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of multiply-composite-literal-and-later-giving-item:
      *> R2 has 19 integer places, so the composite has the 31 digits
      *> that §2023:14.7.7 2) a) permits. The product is 2 times ten to
      *> the power -12, which is truncated to 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MULCMPLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 9(10) VALUE 2.
       01 R1 PIC 9(19) VALUE 7.
       01 R2 PIC 9(19) VALUE 7.
       01 E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MULTIPLY 0.000000000001 BY B GIVING R1 R2
           MOVE R2 TO E
           DISPLAY E
           STOP RUN.
