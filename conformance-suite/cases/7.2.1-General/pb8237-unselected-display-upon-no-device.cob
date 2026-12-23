      *>--- conformance-case
      *> id: pb8237-unselected-display-upon-no-device
      *> rules: [SR-7.2.1-p2, 2014-SR-7.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", compiler directives among them. The UPON phrase of a
      *> DISPLAY directive names LISTING or "the device defined by
      *> the implementor" (§2023:7.3.12.4 GR5b), and WIBBLE is
      *> neither. The directive stands in the false path of an IF
      *> directive. It is the one violation; the control is
      *> pb8237_unselected_directives_of_2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8237O.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
       >>DISPLAY "A" UPON WIBBLE
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
