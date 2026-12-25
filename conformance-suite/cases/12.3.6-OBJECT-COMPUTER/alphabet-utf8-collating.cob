      *>--- conformance-case
      *> id: alphabet-utf8-collating
      *> rules: [SR-12.3.6.3-2, 2014-SR-12.3.5.2-2,
      *>    2002-SR-12.2.5.2-2, GR-12.3.7.4-7, 2014-GR-12.3.6.3-7,
      *>    2002-GR-12.2.6.3-7]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the alphabet and its use stand in the source text"}
      *> control: 2002-SR-12_2_5_2-2
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.4 GR7 Table 6 (§2014:12.3.6.3 GR7, §2002:12.2.6.3
      *> GR7): the row UTF-8 has a Y for the coded character set and a
      *> space for the collating sequence, and "a space means it does
      *> not" reference one. So U8 is no alphabet for the PROGRAM
      *> COLLATING SEQUENCE clause: "Alphabet-name-2 shall reference an
      *> alphabet that defines a national collating sequence"
      *> (§2023:12.3.6.3 SR2, §2014:12.3.5.2 SR2, §2002:12.2.5.2 SR2).
      *> A compiler that takes the order of the UTF-8 codes for a
      *> collating sequence accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPU8P10AN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
<<         PROGRAM COLLATING SEQUENCE FOR NATIONAL IS U8.
       SPECIAL-NAMES.
           ALPHABET U8 FOR NATIONAL IS UTF-8.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
