      *>--- conformance-case
      *> id: inspect-format-3-second-pair-sizes
      *> rules: [SR-14.9.22.3-6, 2014-SR-14.9.21.2-6,
      *>    2002-SR-14.8.21.2-6, 1985-SR-VI.6.18.3-7]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: inspect-format-3-second-pair-sizes-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.22.3 SR6, under FORMATS 2 AND 3: "When both
      *> literal-1 and literal-3 are specified, they shall be the same
      *> size except when literal-3 is a figurative constant". The rule
      *> is SR6 of §2014:14.9.21.2 and §2002:14.8.21.2 too.
      *> §1985:VI.6.18.3 SR7, under the same heading: "The size of
      *> literal-3 or the data item referenced by identifier-5 must be
      *> equal to the size of literal-1 or the data item referenced by
      *> identifier-3." The statement has format 3, TALLYING and
      *> REPLACING. The first pair of the REPLACING phrase has equal
      *> sizes. In the second, "BB" has two characters and "D" one.
      *> Fails if only the first pair of a format 3 statement is
      *> checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSF3P2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC X(4) VALUE "ABBA".
       01  K PIC 9 VALUE 0.
       01  K-E PIC Z.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT V TALLYING K FOR ALL "A"
<<             REPLACING ALL "A" BY "C" ALL "BB" BY "D".
           MOVE K TO K-E.
           DISPLAY V " " K-E.
           STOP RUN.
