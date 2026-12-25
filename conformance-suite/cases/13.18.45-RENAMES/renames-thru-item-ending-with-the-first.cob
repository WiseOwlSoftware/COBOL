      *>--- conformance-case
      *> id: renames-thru-item-ending-with-the-first
      *> rules: [SR-13.18.45.3-11, 2014-SR-13.18.45.2-11,
      *>    2002-SR-13.16.43.2-10, 1985-SR-VI.5.11.3-8]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: renames-thru-item-ending-with-the-first-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.11.3 SR8: "The end of the area described by
      *> data-name-3 must be to the right of the end of the area
      *> described by data-name-2." (§2023:13.18.45.3 SR11, "shall
      *> follow the end", §2014:13.18.45.2 SR11 and §2002:13.16.43.2
      *> SR10 the same.) Data-name-3 B is the last item of data-name-2
      *> G: both areas end with the same character.
      *> Fails if an end that is the same is taken for one to the right.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENSAME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 G.
             10 A PIC X(2) VALUE "AB".
             10 B PIC X(2) VALUE "CD".
          05 C PIC X(2) VALUE "EF".
<<     66 X1 RENAMES G THRU B.
       PROCEDURE DIVISION.
       MAIN-P0.
           DISPLAY G.
           STOP RUN.
