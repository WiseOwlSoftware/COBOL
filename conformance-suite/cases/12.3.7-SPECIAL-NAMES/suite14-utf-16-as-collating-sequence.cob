      *>--- conformance-case
      *> id: suite14-utf-16-as-collating-sequence
      *> rules: [GR-12.3.7.4-7, 2014-GR-12.3.6.3-7, 2002-GR-12.2.6.3-7]
      *> flag: {kind: syntax, at: {from: 2002}, why: "Table 7 says which
      *>    alphabets define a collating sequence, and a syntax rule of
      *>    the OBJECT-COMPUTER paragraph requires one"}
      *> control: suite14_alphabet_national_literal_phrases
      *> source-format: fixed
      *>---
      *> §2014:12.3.5.2 SR2: "Alphabet-name-2 shall reference an
      *> alphabet that defines a national collating sequence."
      *> Table 7 gives UTF-16 a coded character set and no collating
      *> sequence, and alphabet-name-2 of the OBJECT-COMPUTER paragraph
      *> shall define one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WL4BYKQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
<<         PROGRAM COLLATING SEQUENCE FOR NATIONAL IS U16.
       SPECIAL-NAMES.
           ALPHABET U16 FOR NATIONAL IS UTF-16.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
