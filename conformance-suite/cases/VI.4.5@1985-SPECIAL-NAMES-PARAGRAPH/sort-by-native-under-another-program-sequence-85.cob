      *>--- conformance-case
      *> id: sort-by-native-under-another-program-sequence-85
      *> rules: [1985-GR-VI.4.5.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.4 GR4b: "If the NATIVE phrase is specified, the
      *> native character code set or native collating sequence is
      *> used." The program collating sequence is OTHER-ALPHA, which
      *> puts the letter A and the digit 0 in the other order than the
      *> native sequence. A SORT without the COLLATING SEQUENCE phrase
      *> goes by the program collating sequence (§1985:VI.4.4.4 GR8), a
      *> SORT with the alphabet NAT, which is NATIVE, by the native one:
      *> the two put different records first. Which one is first is not
      *> shown.
      *> Fails if the compiler takes an alphabet that is NATIVE for no
      *> sequence at all, for the phrase then has no effect.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1006NS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS OTHER-ALPHA.
       SPECIAL-NAMES.
           ALPHABET NAT IS NATIVE
           ALPHABET OTHER-ALPHA IS SUITE-CODE-NAME.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "M1006NSW".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SR.
           05  SK PIC X.
       WORKING-STORAGE SECTION.
       01  FIRST-KEY PIC X VALUE SPACE.
       01  P-SORTED PIC X VALUE SPACE.
       01  N-SORTED PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           SORT SF ON ASCENDING KEY SK
               INPUT PROCEDURE IS FEED OUTPUT PROCEDURE IS TAKE.
           MOVE FIRST-KEY TO P-SORTED.
           SORT SF ON ASCENDING KEY SK
               COLLATING SEQUENCE IS NAT
               INPUT PROCEDURE IS FEED OUTPUT PROCEDURE IS TAKE.
           MOVE FIRST-KEY TO N-SORTED.
           IF N-SORTED = P-SORTED
               DISPLAY "NATIVE: AS THE PROGRAM SEQUENCE"
           ELSE
               DISPLAY "NATIVE: NOT AS THE PROGRAM SEQUENCE".
           STOP RUN.
       FEED SECTION.
       FEED-P.
           MOVE "A" TO SK.
           RELEASE SR.
           MOVE "0" TO SK.
           RELEASE SR.
       TAKE SECTION.
       TAKE-P.
           RETURN SF AT END DISPLAY "NO RECORD".
           MOVE SK TO FIRST-KEY.
           RETURN SF AT END DISPLAY "ONE RECORD".
