      *>--- conformance-case
      *> id: usage_national_national_picture
      *> rules: [SR-13.18.60.3-12, 2014-SR-13.18.60.2-12,
      *>    2002-SR-13.16.58.2-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR12: "An elementary data item with usage
      *> national shall be described with a picture character-string
      *> that describes a boolean, national, national-edited, numeric,
      *> or numeric-edited data item."
      *> The control of 2002-SR-13_16_58_2-11: the same program with
      *> the violation removed (the picture of the national item
      *> describes a national item).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C015.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 W-ITEM PIC N(3) USAGE NATIONAL.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
