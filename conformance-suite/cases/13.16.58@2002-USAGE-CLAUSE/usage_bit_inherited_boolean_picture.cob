      *>--- conformance-case
      *> id: usage_bit_inherited_boolean_picture
      *> rules: [SR-13.18.60.3-5, 2014-SR-13.18.60.2-5,
      *>    2002-SR-13.16.58.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR5: "An elementary data item with usage bit
      *> shall be specified only with a picture character-string that
      *> describes a boolean data item."
      *> The control of g2002-usage-bit-inherited-pic-x: the same
      *> program with the violation removed (the member that inherits
      *> usage bit has a boolean picture).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C007.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE BIT.
           05 BB PIC 1.
           05 BA PIC 1.
       PROCEDURE DIVISION.
           STOP RUN.
