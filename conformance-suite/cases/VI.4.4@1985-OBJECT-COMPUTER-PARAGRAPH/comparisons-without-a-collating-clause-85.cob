      *>--- conformance-case
      *> id: comparisons-without-a-collating-clause-85
      *> rules: [1985-GR-VI.4.4.4-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.4.4 GR6: "If the PROGRAM COLLATING SEQUENCE clause
      *> is not specified, the program collating sequence is the
      *> native collating sequence." The OBJECT-COMPUTER paragraph has
      *> no such clause. The alphabet OTHER-ALPHA puts the letter A
      *> and the digit 0 in the other order than the native sequence.
      *> A SORT without the COLLATING SEQUENCE phrase and a relation
      *> condition put the same one first as a SORT with the alphabet
      *> NAT, which is NATIVE, and not the one that a SORT with
      *> OTHER-ALPHA puts first. Which one it is, is not shown. Fails
      *> if the default is a sequence that orders the two otherwise
      *> than the native one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X5COLL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       SPECIAL-NAMES.
           ALPHABET NAT IS NATIVE
           ALPHABET OTHER-ALPHA IS SUITE-CODE-NAME.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "X5COLLWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SR.
           05  SK PIC X.
       WORKING-STORAGE SECTION.
       01  K-LETTER PIC X VALUE "A".
       01  K-DIGIT  PIC X VALUE "0".
       01  N-SORTED PIC X VALUE SPACE.
       01  O-SORTED PIC X VALUE SPACE.
       01  D-SORTED PIC X VALUE SPACE.
       01  LOWER-ONE PIC X VALUE SPACE.
       01  GOT      PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           SORT SF ON ASCENDING KEY SK
               COLLATING SEQUENCE IS NAT
               INPUT PROCEDURE IS FEED OUTPUT PROCEDURE IS TAKE.
           MOVE GOT TO N-SORTED.
           SORT SF ON ASCENDING KEY SK
               COLLATING SEQUENCE IS OTHER-ALPHA
               INPUT PROCEDURE IS FEED OUTPUT PROCEDURE IS TAKE.
           MOVE GOT TO O-SORTED.
           SORT SF ON ASCENDING KEY SK
               INPUT PROCEDURE IS FEED OUTPUT PROCEDURE IS TAKE.
           MOVE GOT TO D-SORTED.
           IF K-LETTER < K-DIGIT
               MOVE K-LETTER TO LOWER-ONE
           ELSE
               MOVE K-DIGIT TO LOWER-ONE.
           IF D-SORTED = N-SORTED
               DISPLAY "SORT: AS NATIVE"
           ELSE
               DISPLAY "SORT: NOT AS NATIVE".
           IF D-SORTED = O-SORTED
               DISPLAY "SORT: AS THE OTHER"
           ELSE
               DISPLAY "SORT: NOT AS THE OTHER".
           IF LOWER-ONE = N-SORTED
               DISPLAY "RELATION: AS NATIVE"
           ELSE
               DISPLAY "RELATION: NOT AS NATIVE".
           STOP RUN.
       FEED SECTION.
       FEED-P.
           MOVE K-LETTER TO SK.
           RELEASE SR.
           MOVE K-DIGIT TO SK.
           RELEASE SR.
       TAKE SECTION.
       TAKE-P.
           RETURN SF AT END DISPLAY "NO RECORD".
           MOVE SK TO GOT.
           RETURN SF AT END DISPLAY "ONE RECORD".
