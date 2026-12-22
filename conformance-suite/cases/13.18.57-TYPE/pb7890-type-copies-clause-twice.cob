      *>--- conformance-case
      *> id: pb7890-type-copies-clause-twice
      *> rules: [GR-13.18.57.4-1, 2002-GR-13.16.55.3-1,
      *>    2014-GR-13.18.57.3-1, FMT-13.16.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7890.
      *> The type's CLASS clause is "coded in place of the TYPE clause"
      *> (§2023:13.18.57.4 GR1) of an entry that writes its own, and
      *> the general format of a data description entry has the clause
      *> once (§2023:13.16.2). The rules that give the subject's own
      *> clause precedence are about VALUE and BASED alone
      *> (§2023:13.18.57.4 GR3 and GR4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7890H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF PIC X(4) CLASS NUMERIC.
       01 A CLASS ALPHABETIC TYPE T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
