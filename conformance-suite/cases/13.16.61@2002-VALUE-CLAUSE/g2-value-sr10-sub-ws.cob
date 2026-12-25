      *>--- conformance-case
      *> id: g2-value-sr10-sub-ws
      *> rules: [2002-SR-13.16.61.2-10, 2014-SR-13.18.44.2-9,
      *>    2014-SR-13.18.63.2-11, SR-13.18.63.3-12,
      *>    1985-GR-VI.5.15.6-2, 2002-SR-13.16.42.2-10,
      *>    SR-13.18.44.3-9]
      *> flag: {kind: syntax, at: {from: 85}, why: "the VALUE clause and the REDEFINES clause are both written in the record"}
      *> control: g2-value-sr10-sub-ws-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR12: "The VALUE clause shall not be specified in
      *> a data description entry that contains a REDEFINES clause or in an
      *> entry that is subordinate to an entry containing a REDEFINES
      *> clause." (§2002:13.16.61.2 SR10 and §2014:13.18.63.2 SR11 say the
      *> same.)
      *> This leg: A3 is subordinate to A2, an entry that contains
      *> REDEFINES.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V10E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
           05 A1 PIC X(2).
           05 A2 REDEFINES A1.
<<            10 A3 PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
