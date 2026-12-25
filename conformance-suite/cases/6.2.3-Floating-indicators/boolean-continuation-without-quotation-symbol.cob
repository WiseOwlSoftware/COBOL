      *>--- conformance-case
      *> id: boolean-continuation-without-quotation-symbol
      *> rules: [SR-6.2.3.2-6, 2014-SR-6.2.2.1-6, 2002-SR-6.1.2.1-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: boolean_literal_with_floating_continuation
      *> source-format: fixed
      *>---
      *> §2023:6.2.3.2 SR6 (§2014:6.2.2.1, §2002:6.1.2.1): "For a
      *> continued alphanumeric, boolean, or national literal, the first
      *> nonblank character of each continuation line shall be the
      *> quotation symbol used in the opening delimiter of the literal."
      *> The marked continuation line of a boolean literal begins with
      *> a digit.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLFLTN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(8) VALUE B"1010"-
<<         0101".
       PROCEDURE DIVISION.
       MAIN-P.
           IF B = B"10100101" DISPLAY "JOINED".
           IF B = B"10100000" DISPLAY "FIRST PART ALONE".
           STOP RUN.
