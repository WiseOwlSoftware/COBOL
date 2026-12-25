      *>--- conformance-case
      *> id: national_alphabet_for_the_alphanumeric_control
      *> rules: [2002-SR-12.2.5.2-1, 2014-SR-12.3.5.2-1,
      *>    SR-12.3.6.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of national_alphabet_for_the_alphanumeric_sequence: AL
      *> defines an alphanumeric collating sequence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHCLSC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "B" "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ACCEPTED"
           STOP RUN.
