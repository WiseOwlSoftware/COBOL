      *>--- conformance-case
      *> id: 2002-RV-15_14_3-1
      *> rules: [2002-FMT-15.14.1, 2002-RV-15.14.3-1,
      *>    2002-RV-15.14.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.14.1: FUNCTION CHAR-NATIONAL ( argument-1 ).
      *> §2002:15.14.3 RV1: "The returned value is the character in
      *> the national program collating sequence having the ordinal
      *> position specified by argument-1." The alphabet of literals
      *> fixes the positions: C is 1, B and A are both 2, D is 3.
      *> RV2: "If more than one character has the same position in
      *> the national program collating sequence, the character
      *> returned is the first character defined for that character
      *> position": B, which the ALPHABET clause gives before A. In
      *> the program that has this sequence A equals B, so another
      *> program, whose sequence gives each letter its own position,
      *> looks at the characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHNATPOS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ NAT-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET NAT-SEQ FOR NATIONAL IS N"C" N"B" ALSO N"A" N"D".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 3.
       01 N1 PIC N(1).
       01 N2 PIC N(1).
       01 N3 PIC N(1).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION CHAR-NATIONAL (1) TO N1
           MOVE FUNCTION CHAR-NATIONAL (2) TO N2
           MOVE FUNCTION CHAR-NATIONAL (K) TO N3
           CALL "CHNATLOOK" USING N1 N2 N3
           IF FUNCTION LENGTH (FUNCTION CHAR-NATIONAL (K)) = 1
               DISPLAY "LENGTH OK"
           ELSE
               DISPLAY "LENGTH WRONG"
           END-IF
           STOP RUN.
       END PROGRAM CHNATPOS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHNATLOOK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ PLAIN-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET PLAIN-SEQ FOR NATIONAL IS N"A" N"B" N"C" N"D".
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 PIC N(1).
       01 L2 PIC N(1).
       01 L3 PIC N(1).
       PROCEDURE DIVISION USING L1 L2 L3.
       MAIN-P.
           IF L1 = N"C"
               DISPLAY "FIRST OK"
           ELSE
               DISPLAY "FIRST WRONG"
           END-IF
           IF L2 = N"B"
               DISPLAY "SHARED OK"
           ELSE
               DISPLAY "SHARED WRONG"
           END-IF
           IF L3 = N"D"
               DISPLAY "THIRD OK"
           ELSE
               DISPLAY "THIRD WRONG"
           END-IF
           EXIT PROGRAM.
       END PROGRAM CHNATLOOK.
