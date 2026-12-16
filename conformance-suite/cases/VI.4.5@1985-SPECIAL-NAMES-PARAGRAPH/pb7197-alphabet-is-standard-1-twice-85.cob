      *>--- conformance-case
      *> id: pb7197-alphabet-is-standard-1-twice-85
      *> rules: [1985-FMT-VI.4.5.2]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE. It writes SWITCH-1, an implementor-name
      *>   (§1985:C.2 item 12), and an external switch is "defined and
      *>   named by the implementor" (§1985:C.2 item 5).
      *> §1985:VI.4.5.2 (THE SPECIAL-NAMES PARAGRAPH): an implementor-name
      *> entry with ON alone and no STATUS, then two ALPHABET clauses
      *> that write IS before STANDARD-1. §1985:VI.4.5.4 GR4a:
      *> STANDARD-1 is the code of X3.4-1977, in which "A" precedes "B";
      *> AL2 is the program collating sequence.
      *> §1985:VI.4.5.4 GR2: the condition-name of the switch's on
      *> status "may be interrogated", and §1985:VI.6.3.1.4: its test is
      *> true or false whatever the switch's position.
      *> Expected: the two lines below.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHTWO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL2.
       SPECIAL-NAMES.
           SWITCH-1 ON S1-ON
           ALPHABET AL1 IS STANDARD-1
           ALPHABET AL2 IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LA PIC X VALUE "A".
       01 LB PIC X VALUE "B".
       PROCEDURE DIVISION.
       P1.
           IF S1-ON OR NOT S1-ON DISPLAY "SWITCH-1 TESTED".
           IF LA < LB DISPLAY "A BEFORE B".
           STOP RUN.
