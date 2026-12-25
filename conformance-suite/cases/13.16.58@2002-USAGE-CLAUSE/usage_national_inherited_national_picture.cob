      *>--- conformance-case
      *> id: usage_national_inherited_national_picture
      *> rules: [SR-13.18.60.3-12, 2014-SR-13.18.60.2-12,
      *>    2002-SR-13.16.58.2-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR12: "An elementary data item with usage
      *> national shall be described with a picture character-string
      *> that describes a boolean, national, national-edited, numeric,
      *> or numeric-edited data item."
      *> The control of g2002-usage-national-inherited-pic-xbx: the
      *> same program with the violation removed (the member that
      *> inherits usage national has a national-edited picture).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C016.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WG USAGE NATIONAL.
           05 WN PIC N(2).
           05 WD PIC NBN.
       PROCEDURE DIVISION.
           STOP RUN.
