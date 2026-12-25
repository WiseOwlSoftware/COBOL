      *>--- conformance-case
      *> id: second-continuation-line-without-quotation-symbol
      *> rules: [SR-6.2.3.2-6, 2014-SR-6.2.2.1-6, 2002-SR-6.1.2.1-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: floating_continuation_in_fixed_form
      *> source-format: fixed
      *>---
      *> §2023:6.2.3.2 SR6 (§2014:6.2.2.1, §2002:6.1.2.1): "For a
      *> continued alphanumeric, boolean, or national literal, the first
      *> nonblank character of each continuation line shall be the
      *> quotation symbol used in the opening delimiter of the literal."
      *> The first continuation line of X complies; the second, which is
      *> marked, begins with the letter E.
      *> Fails if only the first continuation line is looked at and the
      *> marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTSEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "AB"-
           "CD"-
<<         EF".
       01 N PIC N(4) VALUE N"AB"-
           "CD".
       01 Q PIC X(5) VALUE "CLOSE".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X
           DISPLAY Q
           IF N = N"ABCD"
               DISPLAY "NATIONAL"
           END-IF
           STOP RUN.
