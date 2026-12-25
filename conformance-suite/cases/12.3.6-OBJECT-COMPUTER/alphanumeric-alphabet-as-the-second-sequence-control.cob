      *>--- conformance-case
      *> id: alphanumeric-alphabet-as-the-second-sequence-control
      *> rules: [SR-12.3.6.3-2, 2014-SR-12.3.5.2-2,
      *>    2002-SR-12.2.5.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of alphanumeric-alphabet-as-the-second-sequence: A-2
      *> defines a national collating sequence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PCSSECC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS A-1 A-2.
       SPECIAL-NAMES.
           ALPHABET A-1 IS "C" "B"
           ALPHABET A-2 FOR NATIONAL IS N"B" N"A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ACCEPTED"
           STOP RUN.
