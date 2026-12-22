      *>--- conformance-case
      *> id: pb7683-debugging-line-no-quotation-symbol
      *> rules: [2002-SR-6.1.2.1-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7683 - the debugging line after a line that ends in
      *> the floating literal continuation indicator is "the next line
      *> that is not a comment line or a blank line" (§2002:6.2.4 p5),
      *> and §2002:6.1.2.1 SR6 asks it for the quotation symbol: "the
      *> first non-blank character of each continuation line shall be
      *> the quotation symbol used in the opening delimiter of the
      *> literal". The error is at the debugging line, not at STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7683C.
       PROCEDURE DIVISION.
           DISPLAY "ABC"-
      D    DISPLAY "X"
           STOP RUN.
