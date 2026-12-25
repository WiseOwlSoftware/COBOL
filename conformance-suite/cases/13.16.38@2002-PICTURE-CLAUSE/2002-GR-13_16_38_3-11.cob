      *>--- conformance-case
      *> id: 2002-GR-13_16_38_3-11
      *> rules: [2002-GR-13.16.38.3-11, 2002-SR-13.16.38.2-9,
      *>    2002-SR-13.16.38.2-6, 2014-GR-13.18.40.3-11,
      *>    2014-SR-13.18.40.2-11, SR-13.18.40.3-14,
      *>    GR-13.18.40.4-11]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the
      *>    character-string of the PICTURE clause has no symbol 9,
      *>    which the source text shows"}
      *> control: c13r-picture-strings-2002-legal
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.3 GR11 (PICTURE clause). "To define an
      *> item as numeric, character-string-1" "shall include at least
      *> one symbol '9'" (§2014:13.18.40.3 GR11 likewise). SV has none,
      *> so it describes no digit position, and a numeric item has 1
      *> through 31 of them (§2023:13.18.40.3 SR14). Fails if the lower
      *> limit is checked for a numeric-edited item alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  WS-NUM PIC SV.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
