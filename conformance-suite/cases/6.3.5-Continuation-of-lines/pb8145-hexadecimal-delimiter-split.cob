      *>--- conformance-case
      *> id: pb8145-hexadecimal-delimiter-split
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
      *> line." The three contiguous characters BX" are one opening
      *> delimiter (§2023:8.3.5 SR5); here the split falls inside its
      *> prefix, B on one line and X" on the next. Its control is
      *> pb8145_delimiter_on_one_line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8145X.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY                                                     B
      -    X"A".
           STOP RUN.
