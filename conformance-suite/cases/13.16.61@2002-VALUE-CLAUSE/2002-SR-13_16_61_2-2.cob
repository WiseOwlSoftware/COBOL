      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-2
      *> rules: [2002-SR-13.16.61.2-2, 2014-SR-13.18.63.2-2,
      *>    SR-13.18.63.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13n2-value-truncation-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR2 (§2014:13.18.63.2 SR2 likewise): the
      *> values "shall be representable exactly in the subject of the
      *> entry, without truncation of leading or trailing nonzero
      *> digits"; §2002:13.16.61.2 SR2: "this value shall not require
      *> truncation of non-zero digits". 123 would lose its leading digit in
      *> a picture of two digits. Fails if the program is accepted
      *> without a diagnostic at the marked entry, as by a compiler
      *> that cuts the literal as a MOVE statement does.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALRNG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 WS-NUM PIC 9(2) VALUE 123.
       PROCEDURE DIVISION.
           DISPLAY WS-NUM.
           STOP RUN.
