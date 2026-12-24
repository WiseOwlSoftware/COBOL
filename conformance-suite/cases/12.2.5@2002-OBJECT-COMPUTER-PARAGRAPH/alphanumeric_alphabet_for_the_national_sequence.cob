      *>--- conformance-case
      *> id: alphanumeric_alphabet_for_the_national_sequence
      *> rules: [2002-SR-12.2.5.2-2]
      *> source-format: fixed
      *>---
      *> §2002:12.2.5.2 SR2: "Alphabet-name-2 shall reference an
      *> alphabet that defines a national collating sequence". AL
      *> defines an alphanumeric one, so the FOR NATIONAL phrase
      *> that names it is illegal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHCLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "B" "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ACCEPTED"
           STOP RUN.
