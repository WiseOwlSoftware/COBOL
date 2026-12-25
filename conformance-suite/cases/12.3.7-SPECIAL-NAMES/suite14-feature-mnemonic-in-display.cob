      *>--- conformance-case
      *> id: suite14-feature-mnemonic-in-display
      *> rules: [SR-12.3.7.3-6, 2014-SR-12.3.6.2-6,
      *>    2002-SR-12.2.6.2-6, SR-14.9.11.3-2, 2014-SR-14.9.10.2-2,
      *>    2002-SR-14.8.10.2-2, GR-8.3.2.3.1-p3, 2014-GR-8.3.1.1.2-p3,
      *>    2002-GR-8.3.1.1.2-p3]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the entry
      *>     names a feature, and the statement asks for a device"}
      *> control: suite14_feature_mnemonic_in_write
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR6: "Mnemonic-name-2 may be specified only in
      *> the WRITE statement." The mnemonic-name of a feature-name is
      *> written in DISPLAY UPON.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLFEADI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-FEATURE IS TOP-LINE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "NONE".
       PROCEDURE DIVISION.
       MAIN-P.
<<         DISPLAY X UPON TOP-LINE
           STOP RUN.
