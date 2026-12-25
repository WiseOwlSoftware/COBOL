      *>--- conformance-case
      *> id: 1985-GR-VI_4_5_4-4-through-ascending-85
      *> rules: [1985-GR-VI.4.5.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.4 GR4d5: "the contiguous characters in the native
      *> character set, beginning with the character specified by
      *> literal-1 and ending with the character specified by literal-2,
      *> are each assigned a successive ascending collating position".
      *> GR4d3: of the characters that are not specified "The relative
      *> order within the set of these unspecified characters is
      *> unchanged from the native collating sequence." In THRUASC2 the
      *> sequence is B to D, A and then the others, so the last
      *> character of the native sequence, HIGH-VALUE of THRUASC1, is
      *> still the last one, HIGH-VALUE of THRUASC2 (GR5), unless it is
      *> one of the four letters. Fails if B THRU D takes one position
      *> or a descending order, if A keeps its place before B, or if the
      *> other characters stand in another order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. THRUASC1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LAST-ONE PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE HIGH-VALUE TO LAST-ONE.
           CALL "THRUASC2" USING LAST-ONE.
           STOP RUN.
       END PROGRAM THRUASC1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. THRUASC2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "B" THRU "D" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C-A PIC X VALUE "A".
       01  C-B PIC X VALUE "B".
       01  C-C PIC X VALUE "C".
       01  C-D PIC X VALUE "D".
       LINKAGE SECTION.
       01  LAST-ONE PIC X.
       PROCEDURE DIVISION USING LAST-ONE.
       MAIN-PARA.
           IF C-B < C-C DISPLAY "B BEFORE C"
               ELSE DISPLAY "B NOT BEFORE C".
           IF C-B < C-D DISPLAY "B BEFORE D"
               ELSE DISPLAY "B NOT BEFORE D".
           IF C-D < C-A DISPLAY "D BEFORE A"
               ELSE DISPLAY "D NOT BEFORE A".
           IF LAST-ONE = HIGH-VALUE OR "A" OR "B" OR "C" OR "D"
               DISPLAY "THE LAST CHARACTER IS THE SAME"
               ELSE DISPLAY "THE LAST CHARACTER DIFFERS".
           EXIT PROGRAM.
       END PROGRAM THRUASC2.
