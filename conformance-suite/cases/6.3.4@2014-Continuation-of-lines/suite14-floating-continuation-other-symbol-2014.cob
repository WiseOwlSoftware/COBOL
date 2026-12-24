      *>--- conformance-case
      *> id: suite14-floating-continuation-other-symbol-2014
      *> rules: [2014-GR-6.3.4-p5, 2002-GR-6.2.4-p5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the rule is a general rule, and of a general rule
      *> that could have been a syntax rule the standard says "An
      *> implementation may, but is not required to, flag violations of
      *> such rules" (§2014:3.2.1, §2002:3.1.1).
      *> §2014:6.3.4 p5: "The first nonspace character in the
      *> program-text area of the continuation line shall be a quotation
      *> symbol matching the quotation symbol used in the opening
      *> delimiter."
      *> The literal is opened with a quotation mark and its
      *> continuation line begins with an apostrophe.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W9A2ZJZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(6) VALUE "ABC"-
           'DEF'.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY A
           STOP RUN.
