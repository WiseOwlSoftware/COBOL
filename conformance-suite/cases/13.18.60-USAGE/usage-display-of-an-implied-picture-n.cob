      *>--- conformance-case
      *> id: usage-display-of-an-implied-picture-n
      *> rules: [SR-13.18.60.3-20, 2014-SR-13.18.60.2-20,
      *>    2002-SR-13.16.58.2-19]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: usage-display-of-an-implied-picture-n-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR20: "Only the NATIONAL phrase may be
      *> specified in a USAGE clause associated with an elementary data
      *> item whose explicit or implicit picture character-string
      *> contains the symbol 'N'" (§2014:13.18.60.2 SR20 and
      *> §2002:13.16.58.2 SR19 likewise). The entry has no PICTURE
      *> clause and a national literal of 3 characters, so PICTURE N(3)
      *> is implied, and the usage is DISPLAY. Fails if the program is
      *> accepted with no diagnostic at the marked entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IMPNDSP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 X USAGE DISPLAY VALUE N"ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
