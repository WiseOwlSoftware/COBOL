      *>--- conformance-case
      *> id: pb550-value-in-redefining-entry
      *> rules: [SR-13.18.44.3-9, SR-13.18.63.3-12,
      *>    2014-SR-13.18.44.2-9, 2014-SR-13.18.63.2-11,
      *>    2002-SR-13.16.42.2-10, 2002-SR-13.16.61.2-10,
      *>    1985-GR-VI.5.15.6-2, 1985-SR-VI.5.10.3-9]
      *> flag: {kind: syntax, at: {from: 85}, why: "the VALUE clause and the REDEFINES clause are both written in the record"}
      *> control: pb550-value-in-redefining-entry-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR12: "The VALUE clause shall not be specified in
      *> a data description entry that contains a REDEFINES clause or in an
      *> entry that is subordinate to an entry containing a REDEFINES
      *> clause." (§2002:13.16.61.2 SR10 and §2014:13.18.63.2 SR11 say the
      *> same.)
      *> This leg: B has REDEFINES and VALUE in the same entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB550REDVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
           05 A PIC X(4) VALUE "AAAA".
<<         05 B REDEFINES A PIC X(4) VALUE "ZZZZ".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "[" A "|" B "]"
           STOP RUN.
