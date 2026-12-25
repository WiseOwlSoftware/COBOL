      *>--- conformance-case
      *> id: national-continuation-with-the-other-symbol
      *> rules: [SR-6.2.3.2-6, 2014-SR-6.2.2.1-6, 2002-SR-6.1.2.1-6,
      *>    2014-GR-6.3.4-p5, 2002-GR-6.2.4-p5]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the general
      *>    rules of continuation ask for the symbol in the source text,
      *>    where the line has another one"}
      *> control: floating_continuation_in_fixed_form
      *> source-format: fixed
      *>---
      *> §2023:6.2.3.2 SR6 (§2014:6.2.2.1, §2002:6.1.2.1): "For a
      *> continued alphanumeric, boolean, or national literal, the first
      *> nonblank character of each continuation line shall be the
      *> quotation symbol used in the opening delimiter of the literal."
      *> The marked continuation line of a national literal begins with
      *> the apostrophe, its opening delimiter has the quotation mark.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATFLTN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "AB"-
           "CD"-
           "EF".
       01 N PIC N(4) VALUE N"AB"-
<<         'CD'.
       01 Q PIC X(5) VALUE "CLOSE".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X
           DISPLAY Q
           IF N = N"ABCD"
               DISPLAY "NATIONAL"
           END-IF
           STOP RUN.
