      *>--- conformance-case
      *> id: inspect-replacing-second-pair-sizes
      *> rules: [SR-14.9.22.3-6, 2014-SR-14.9.21.2-6,
      *>    2002-SR-14.8.21.2-6, 1985-SR-VI.6.18.3-7]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: inspect-replacing-second-pair-sizes-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.22.3 SR6: "When both literal-1 and literal-3 are
      *> specified, they shall be the same size except when literal-3 is
      *> a figurative constant". The rule is SR6 of §2014:14.9.21.2 and
      *> §2002:14.8.21.2 too; §1985:VI.6.18.3 SR7: "The size of
      *> literal-3 or the data item referenced by identifier-5 must be
      *> equal to the size of literal-1 or the data item referenced by
      *> identifier-3." The first pair has equal sizes. In the
      *> second, "BB" has two characters and "D" one.
      *> Fails if only the first pair of the REPLACING phrase is
      *> checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPAI2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X(4) VALUE "ABBA".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INSPECT V REPLACING ALL "A" BY "C" ALL "BB" BY "D".
           DISPLAY V.
           STOP RUN.
