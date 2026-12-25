      *>--- conformance-case
      *> id: fixed-continuation-without-a-quotation-symbol
      *> rules: [SR-6.2.3.2-6, SR-6.3.5-p4, 2014-SR-6.2.2.1-6,
      *>    2014-GR-6.3.4-p5]
      *> flag: {kind: syntax, at: {from: 2002}, why: "SR6 of the fixed
      *>     indicators states the same requirement as a syntax rule"}
      *> control: fixed_continuation_with_the_same_symbol
      *> source-format: fixed
      *>---
      *> §2023:6.2.3.2 SR6: "For a continued alphanumeric, boolean, or
      *> national literal, the first nonblank character of each
      *> continuation line shall be the quotation symbol used in the
      *> opening delimiter of the literal." The marked line begins with
      *> a letter.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTSAME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(80) VALUE "ABC                                        
<<    -    DEF".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
