      *>--- conformance-case
      *> id: hexadecimal-national-literal-one-digit-too-long
      *> rules: [2002-SR-8.3.1.2.4.2-5, 2014-SR-8.3.1.2.4.2-5,
      *>    SR-8.3.3.5.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-hex-national-literal-misgrouped-control
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.2.4.2 SR5: "Each hex-character-sequence-1 shall
      *> consist of the number of hexadecimal digits that the
      *> implementor has specified as the number of hexadecimal digits
      *> that map to a national character." That number is even where
      *> two digits map to a byte, so the five digits of NX"00410" are
      *> no whole number of characters. Fails if the marked line is
      *> accepted in silence: a compiler that converts the digits by
      *> pairs and drops the last one is left with the character 0041.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M30HNL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           01 N1 PIC N(2).
       PROCEDURE DIVISION.
<<         MOVE NX"00410" TO N1
           DISPLAY "OK"
           STOP RUN.
