      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-15
      *> rules: [2002-GR-12.2.6.3-7]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.3 GR7 k) 2: "The order in which the literals
      *> appear in the ALPHABET clause specifies, in ascending
      *> sequence, the ordinal number of the character within the
      *> collating sequence being specified." So Z is before Y.
      *> k) 3: a character that no literal specifies has a position
      *> "greater than that of the highest character specified in this
      *> literal phrase". So Z is before A.
      *> Fails if the native sequence orders the characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS REV-ALPHA.
       SPECIAL-NAMES.
           ALPHABET REV-ALPHA IS "Z" "Y" "X".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X VALUE "A".
       01 WS-Y PIC X VALUE "Y".
       01 WS-Z PIC X VALUE "Z".
       PROCEDURE DIVISION.
           IF WS-Z < WS-A
               DISPLAY "Z BEFORE A"
           ELSE
               DISPLAY "A BEFORE Z"
           END-IF
           IF WS-Z < WS-Y
               DISPLAY "Z BEFORE Y"
           ELSE
               DISPLAY "Y BEFORE Z"
           END-IF
           STOP RUN.
