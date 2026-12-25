      *>--- conformance-case
      *> id: g2002-feature-mnemonic-in-set
      *> rules: [2002-SR-12.2.6.2-6, 2014-SR-12.3.6.2-6,
      *>    SR-12.3.7.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_feature_mnemonic_in_write
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR6: "Mnemonic-name-2 may be specified only in
      *> the WRITE statement." The same sentence stands in
      *> §2014:12.3.6.2 SR6; §2002:12.2.6.2 SR6 names "the SEND and
      *> WRITE statements".
      *> The mnemonic-name of a feature-name is written in SET, which
      *> takes the mnemonic-name of a switch. Fails if SET ... TO ON
      *> takes any mnemonic-name of the paragraph.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SPN12.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-FEATURE IS TOP-PAGE.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET TOP-PAGE TO ON.
           STOP RUN.
