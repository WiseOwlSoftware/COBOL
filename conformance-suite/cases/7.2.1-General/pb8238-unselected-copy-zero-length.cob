      *>--- conformance-case
      *> id: pb8238-unselected-copy-zero-length
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> source-format: fixed
      *> files: [PB8238N.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1 (§2014:7.2; §2023:7.2.1): "The following
      *> elements and the separators required to distinguish
      *> them shall be syntactically correct in the initial
      *> source text and library text", alphanumeric, boolean,
      *> and national literals among them. The REPLACING phrase
      *> of a COPY statement in the false path of an IF
      *> directive writes it. The source holds a zero-length
      *> alphanumeric literal, which the standard has from 2014
      *> (§2014:8.3.1.2); one of 2002 has at least one
      *> character between its delimiters (§2002:8.3.1.2.1.2
      *> SR1). It is the one violation; the control is
      *> pb8238_unselected_literals_from_2014.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8238K.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
           COPY PB8238N REPLACING =="Z"== BY ==""==.
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
