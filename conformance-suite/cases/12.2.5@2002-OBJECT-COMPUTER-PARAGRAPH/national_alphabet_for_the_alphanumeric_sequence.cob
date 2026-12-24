      *>--- conformance-case
      *> id: national_alphabet_for_the_alphanumeric_sequence
      *> rules: [2002-SR-12.2.5.2-1]
      *> source-format: fixed
      *>---
      *> §2002:12.2.5.2 SR1: "Alphabet-name-1 shall reference an
      *> alphabet that defines an alphanumeric collating sequence".
      *> AL defines a national one, so the FOR ALPHANUMERIC phrase
      *> that names it is illegal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHCLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS AL.
       SPECIAL-NAMES.
           ALPHABET AL FOR NATIONAL IS N"B" N"A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ACCEPTED"
           STOP RUN.
