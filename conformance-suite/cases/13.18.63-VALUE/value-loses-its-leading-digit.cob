      *>--- conformance-case
      *> id: value-loses-its-leading-digit
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2,
      *>    2002-SR-13.16.61.2-2, 1985-SR-VI.5.15.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: value-loses-its-leading-digit-control
      *> source-format: fixed
      *>---
      *> §2014:13.18.63.2 SR2: "The values specified shall be
      *> representable exactly in the subject of the entry, without
      *> truncation of leading or trailing nonzero digits".
      *> §1985:VI.5.15.3 SR3: a numeric literal "must not have a value
      *> which would require truncation of nonzero digits". 123 loses
      *> its first digit in PICTURE 99, in the VALUE clause of a data
      *> item. Fails if only the digits after the decimal point are
      *> looked at, or only the literals of a condition-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VLEADD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W PIC 99 VALUE 123.
       01  E PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE W TO E.
           DISPLAY E.
           STOP RUN.
