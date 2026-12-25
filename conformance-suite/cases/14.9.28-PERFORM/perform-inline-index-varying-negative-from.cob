      *>--- conformance-case
      *> id: perform-inline-index-varying-negative-from
      *> rules: [1985-SR-VI.6.21.3-7, 2002-SR-14.8.27.2-5, 2014-SR-14.9.27.2-5,
      *>    SR-14.9.28.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: perform-inline-index-varying-negative-from-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.3 SR4b, where an index-name is specified in the
      *> VARYING phrase: "The literal in the associated FROM phrase
      *> shall be a positive integer." -1 is an integer and not zero.
      *> Fails if only zero is refused.
      *> §1985:VI.6.21.3 SR7b says the same of the index-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFINF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 5 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         PERFORM VARYING IX FROM -1 BY 1 UNTIL IX > 2
               DISPLAY "P"
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
