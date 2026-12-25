      *>--- conformance-case
      *> id: redefines-larger-than-synchronized-item
      *> rules: [2002-GR-13.16.53.3-1, 2014-GR-13.18.55.3-1,
      *>    GR-13.18.55.4-2]
      *> flag: {kind: syntax, at: {from: 2002}, why:
      *>    "§2023:13.18.44.3 SR8: the subject shall not be larger
      *>    than data-name-2, whose unused bytes do not count"}
      *> control: synchronized_bit_items_have_bytes_of_their_own
      *> source-format: fixed
      *>---
      *> §2023:13.18.55.4 GR2: "The unused bytes are not included
      *> in the bytes redefined when the elementary item is the
      *> object of a REDEFINES clause." The rule is GR1 of
      *> §2014:13.18.55.3 and §2002:13.16.53.3.
      *> B has one boolean position, and the positions that the
      *> SYNCHRONIZED clause leaves unused beside it are no part of
      *> B. C has eight, so it is larger than the item it redefines
      *> (§2023:13.18.44.3 SR8), which has not the level number 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYNCREDF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  B PIC 1 USAGE BIT SYNCHRONIZED.
<<       05  C REDEFINES B PIC 1(8) USAGE BIT.
           05  X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE B"1" TO B.
           DISPLAY "TRANSLATED".
           STOP RUN.
