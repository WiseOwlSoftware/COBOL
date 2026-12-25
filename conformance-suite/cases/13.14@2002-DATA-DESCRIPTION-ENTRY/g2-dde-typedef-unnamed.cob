      *>--- conformance-case
      *> id: g2-dde-typedef-unnamed
      *> rules: [2002-SR-13.14.2-4, 2014-SR-13.16.2-4,
      *>    SR-13.16.3-4, 2002-SR-13.14.2-14, 2014-SR-13.16.2-15,
      *>    SR-13.16.3-15]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb488-typedef-filler-ok
      *> source-format: fixed
      *>---
      *> §2002:13.14.2 SR4 (§2014:13.16.2 SR4, §2023:13.16.3 SR4): "If
      *> the TYPEDEF clause is specified, the data-name format of the
      *> entry-name clause shall also be specified". §2002:13.14.2 SR14
      *> (§2014:13.16.2 SR15, §2023:13.16.3 SR15) lets the clause stand
      *> only in an entry "for which the data-name format of the
      *> entry-name clause is specified": one fault, stated twice.
      *> The marked entry has a TYPEDEF clause and no entry-name clause.
      *> A compiler that refuses the written word FILLER only
      *> (pb488-typedef-filler) accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE18.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  IS TYPEDEF PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X"
           STOP RUN.
