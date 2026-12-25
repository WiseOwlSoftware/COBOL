      *>--- conformance-case
      *> id: r85-accept-from-mnemonic-name
      *> rules: [1985-FMT-VI.6.5.2, 1985-SR-VI.6.5.3-1]
      *> accept: [85]
      *> stdin: r85-accept-from-mnemonic-name.in
      *> source-format: fixed
      *>---
      *> §1985:VI.6.5.2, format 1: ACCEPT identifier-1 [ FROM
      *> mnemonic-name-1 ]. §1985:VI.6.5.3 SR1: "Mnemonic-name-1 in
      *> format 1 must also be specified in the SPECIAL-NAMES paragraph
      *> of the Environment Division and must be associated with a
      *> hardware device."
      *> DEV is the device the standard input is read from: the two
      *> statements take the two lines ONE and TWO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85ACMN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-ACCEPT-DEVICE IS DEV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(5) VALUE "XXXXX".
       01  Y PIC X(5) VALUE "YYYYY".
       PROCEDURE DIVISION.
       P1.
           ACCEPT X FROM DEV.
           ACCEPT Y FROM DEV.
           DISPLAY "[" X "][" Y "]".
           STOP RUN.
