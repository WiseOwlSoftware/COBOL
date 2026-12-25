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
      *> k) 1b: the characters of the literal YXW have "successive
      *> ascending positions": X is before W.
      *> k) 5: "5" THRU "7" takes the characters from 5 up to 7, in
      *> that order, before the unspecified 1.
      *> Fails if the native sequence orders the characters, if only the
      *> first character of a literal is specified, or if the
      *> range is taken from 7 down to 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS REV-ALPHA.
       SPECIAL-NAMES.
           ALPHABET REV-ALPHA IS "Z" "YXW" "5" THRU "7".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X VALUE "A".
       01 WS-Y PIC X VALUE "Y".
       01 WS-Z PIC X VALUE "Z".
       01 WS-X PIC X VALUE "X".
       01 WS-W PIC X VALUE "W".
       01 WS-1 PIC X VALUE "1".
       01 WS-5 PIC X VALUE "5".
       01 WS-7 PIC X VALUE "7".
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
           IF WS-X < WS-W
               DISPLAY "X BEFORE W"
           ELSE
               DISPLAY "W BEFORE X"
           END-IF
           IF WS-5 < WS-7 AND WS-5 < WS-1
               DISPLAY "5 BEFORE 7 AND 1"
           ELSE
               DISPLAY "5 7 1 IN ANOTHER ORDER"
           END-IF
           STOP RUN.
