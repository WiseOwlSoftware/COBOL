      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_2_2-p1
      *> rules: [2002-GR-12.2.5.3-9]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:12.2.5.3 GR9: "When the PROGRAM COLLATING SEQUENCE
      *> clause is specified, the initial alphanumeric program
      *> collating sequence is the collating sequence associated with
      *> alphabet-name-1".
      *> STANDARD-1 is the order of ISO/IEC 646 (§2002:12.2.6.3 GR7 c):
      *> the digits, the capitals, the small letters.
      *> Fails if the relations are made in a sequence that has
      *> another order, such as EBCDIC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODENAME.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ASC.
       SPECIAL-NAMES.
           ALPHABET ASC IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-LOW   PIC X VALUE "a".
       01 W-UP    PIC X VALUE "B".
       01 W-DIG   PIC X VALUE "1".
       PROCEDURE DIVISION.
           IF W-LOW > W-UP
               DISPLAY "LOWER-A AFTER UPPER-B"
           ELSE
               DISPLAY "LOWER-A NOT AFTER UPPER-B"
           END-IF
           IF W-DIG < W-UP
               DISPLAY "DIGIT BEFORE LETTER"
           ELSE
               DISPLAY "DIGIT NOT BEFORE LETTER"
           END-IF
           STOP RUN.
