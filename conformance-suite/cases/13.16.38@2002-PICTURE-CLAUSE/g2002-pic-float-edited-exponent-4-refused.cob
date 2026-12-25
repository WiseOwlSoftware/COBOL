      *>--- conformance-case
      *> id: g2002-pic-float-edited-exponent-4-refused
      *> rules: [2002-GR-13.16.38.3-12]
      *> flag: {kind: syntax, at: [2002], why: "the general rule
      *>    states which character-strings are valid"}
      *> control: suite02_picture_floating_forms
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the rule is a general rule, and of a general rule
      *> that could have been a syntax rule the standard says "An
      *> implementation may, but is not required to, flag violations of
      *> such rules" (§2002:3.1.1). The precedence table allows a '9'
      *> after a '9' of the exponent, and the digit positions are 6 of
      *> the 31 that §2002:13.16.38.2 SR6 allows.
      *> §2002:13.16.38.3 GR12 - "The exponent shall be '+9', '+99',
      *>   '+999', or '+9(n)' where n = 1, 2, or 3."  +9999 is four
      *>   digits (COBOL-2014 admits it, §2014:13.18.40.3 GR12), so the
      *>   character-string is not valid at 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PFB2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC +9.9E+9999.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED"
           STOP RUN.
