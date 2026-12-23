      *>--- conformance-case
      *> id: pb8238-replace-zero-length-literal
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1 (§2014:7.2; §2023:7.2.1): "The following
      *> elements and the separators required to distinguish
      *> them shall be syntactically correct in the initial
      *> source text and library text", alphanumeric, boolean,
      *> and national literals among them. It is pseudo-text-1
      *> of a REPLACE statement, and no text-word of the source
      *> text matches it. The source holds a zero-length
      *> alphanumeric literal, which the standard has from 2014
      *> (§2014:8.3.1.2); one of 2002 has at least one
      *> character between its delimiters (§2002:8.3.1.2.1.2
      *> SR1). It is the one violation; the control is
      *> pb8238_unselected_literals_from_2014.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8238F.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           REPLACE ==""== BY =="A"==.
           DISPLAY "B".
           REPLACE OFF.
           DISPLAY "OK".
           STOP RUN.
