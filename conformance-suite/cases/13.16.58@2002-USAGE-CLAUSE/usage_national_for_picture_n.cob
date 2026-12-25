      *>--- conformance-case
      *> id: usage_national_for_picture_n
      *> rules: [SR-13.18.60.3-20, 2014-SR-13.18.60.2-20,
      *>    2002-SR-13.16.58.2-19]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR20: "Only the NATIONAL phrase may be
      *> specified in a USAGE clause associated with an elementary data
      *> item whose explicit or implicit picture character-string
      *> contains the symbol 'N'."
      *> The control of 2002-SR-13_16_58_2-19: the same program with
      *> the violation removed (the USAGE clause specifies NATIONAL).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C026.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC N(3) USAGE NATIONAL.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
