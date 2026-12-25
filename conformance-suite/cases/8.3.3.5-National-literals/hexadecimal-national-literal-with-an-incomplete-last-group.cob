      *>--- conformance-case
      *> id: hexadecimal-national-literal-with-an-incomplete-last-group
      *> rules: [SR-8.3.3.5.3-5, 2014-SR-8.3.1.2.4.2-5,
      *>    2002-SR-8.3.1.2.4.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-hex-national-literal-misgrouped-control
      *> source-format: fixed
      *>---
      *> §2023:8.3.3.5.3 SR5 (§2014:8.3.1.2.4.2 SR5, §2002:8.3.1.2.4.2
      *> SR5): "Each hex-character-sequence-1 shall consist of the
      *> number of hexadecimal digits that the implementor has
      *> specified as the number of hexadecimal digits that map to a
      *> national character". The program takes four, the digits of a
      *> UTF-16 code unit; the seven digits of the marked literal are
      *> whole groups of no number but one and seven.
      *> Fails if only the first group is measured, or if the last one
      *> is filled up or dropped.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NXLASTG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           01 N1 PIC N(2).
       PROCEDURE DIVISION.
<<         MOVE NX"0041004" TO N1
           DISPLAY "OK"
           STOP RUN.
