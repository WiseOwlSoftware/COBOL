      *>--- conformance-case
      *> id: alphanumeric-alphabet-as-the-second-sequence
      *> rules: [SR-12.3.6.3-2, 2014-SR-12.3.5.2-2,
      *>    2002-SR-12.2.5.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: alphanumeric-alphabet-as-the-second-sequence-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.6.3 SR2 (§2014:12.3.5.2 SR2, §2002:12.2.5.2 SR2):
      *> "Alphabet-name-2 shall reference an alphabet that defines a
      *> national collating sequence". A-2, the second name of the form
      *> without FOR, defines an alphanumeric one. Fails if the class of
      *> alphabet-name-2 is checked only in the FOR NATIONAL phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PCSSEC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
<<         PROGRAM COLLATING SEQUENCE IS A-1 A-2.
       SPECIAL-NAMES.
           ALPHABET A-1 IS "C" "B"
           ALPHABET A-2 IS "B" "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ACCEPTED"
           STOP RUN.
