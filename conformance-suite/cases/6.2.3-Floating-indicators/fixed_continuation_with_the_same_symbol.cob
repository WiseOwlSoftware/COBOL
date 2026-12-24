      *>--- conformance-case
      *> id: fixed_continuation_with_the_same_symbol
      *> rules: [SR-6.2.3.2-6, SR-6.3.5-p4, SR-6.3.5-2,
      *>    2014-SR-6.2.2.1-6, 2014-SR-6.4.1-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:6.2.3.2 SR6 and §2023:6.3.5: the continuation line of the
      *> literal begins with the quotation symbol of its opening
      *> delimiter.
      *> The control of fixed-continuation-without-a-quotation-symbol,
      *> fixed-continuation-with-the-other-quotation-symbol.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTSAME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(80) VALUE "ABC                                        
      -    "DEF".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
