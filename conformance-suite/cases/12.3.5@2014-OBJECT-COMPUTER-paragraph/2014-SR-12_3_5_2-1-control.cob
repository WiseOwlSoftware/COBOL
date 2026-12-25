      *>--- conformance-case
      *> id: 2014-SR-12_3_5_2-1-control
      *> rules: [2014-SR-12.3.5.2-1, 2002-SR-12.2.5.2-1, SR-12.3.6.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-12_3_5_2-1:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19PCSK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS NAT-A.
       SPECIAL-NAMES.
           ALPHABET NAT-A IS "B" "A".
       PROCEDURE DIVISION.
           DISPLAY "RUN"
           STOP RUN.
