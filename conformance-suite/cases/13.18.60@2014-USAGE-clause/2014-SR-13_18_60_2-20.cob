      *>--- conformance-case
      *> id: 2014-SR-13_18_60_2-20
      *> rules: [SR-13.18.60.3-20, 2014-SR-13.18.60.2-20,
      *>    2002-SR-13.16.58.2-19]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_60_2-20-control
      *> source-format: fixed
      *>---
      *> §2014:13.18.60.2 SR20 (§2002:13.16.58.2 SR19 and
      *> §2023:13.18.60.3 SR20 say the same): "Only the NATIONAL phrase
      *> may be specified in a USAGE clause associated with an
      *> elementary data item whose explicit or implicit picture
      *> character-string contains the symbol 'N'."
      *> The USAGE clause of the group G applies to A, whose picture is
      *> N(2). Fails if only a USAGE clause in the entry of the
      *> elementary item is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DUSR20.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE DISPLAY.
<<         05  A PIC N(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
