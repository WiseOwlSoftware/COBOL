      *>--- conformance-case
      *> id: pb8145-national-delimiter-split
      *> rules: [SR-6.3.5-2,
      *>     2002-SR-6.2.4-p7,
      *>     SR-8.3.5-5,
      *>     2002-SR-8.3.2-5,
      *>     2014-SR-8.3.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:6.3.5 SR2 (§2002:6.2.4; §2014:6.3.4): "All characters
      *> composing any multiple-character separator or
      *> multiple-character indicator shall be specified on the same
      *> line." §2023:8.3.5 SR5 makes the two contiguous characters N"
      *> one opening delimiter, a separator. The N in column 72 and the
      *> quotation mark on the continuation line are one delimiter on
      *> two lines. Its control is pb8145_delimiter_on_one_line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8145N.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY                                                     N
      -    "AB".
           STOP RUN.
