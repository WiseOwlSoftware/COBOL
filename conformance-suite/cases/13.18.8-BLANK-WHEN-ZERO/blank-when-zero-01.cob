      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb510_figurative_keyword_spellings
      *> rules: [FMT-13.18.8.2, 1985-FMT-VI.5.4.2]
      *> accept: [85]
      *>---
      *> kb/Work PB510 - ZERO, ZEROS and ZEROES (and SPACE/SPACES, QUOTE/QUOTES ...) are DISTINCT
      *> reserved words (ISO 8.9), interchangeable only where the figurative constant itself is written:
      *> 8.3.3.6.2 format 1 lists "ZERO | ZEROES | ZEROS" as alternatives. Where a general format names
      *> ONE of them as a keyword (5.2.2 "They are required in order to select the functionality
      *> associated with that keyword") only that spelling is admitted - BLANK WHEN ZERO (13.18.8.2) and
      *> the sign condition "IS [NOT] { POSITIVE | NEGATIVE | ZERO }" (8.8.4.7.2). This is the POSITIVE
      *> half: every legal spelling, each at its legal position. The negatives are
      *> negative/pb510-blank-when-zeros and negative/pb510-sign-condition-zeroes.
      *> EXPECTED, from the rules (not measured):
      *>   13.18.8.4 GR1 - a BLANK WHEN ZERO item receiving zero is set to all spaces; WHEN is optional
      *>   (not underlined, 5.2.3), so BLANK ZERO is the same clause: B1 = B2 = 3 spaces. A nonzero value
      *>   edits normally: 7 -> 007.
      *>   8.8.4.7 - N1 (VALUE ZEROES = 0) IS ZERO is true; after COMPUTE N1 = ZEROES + 5 - ZEROS (the
      *>   figurative zero is a numeric literal zero in an arithmetic expression, 8.8.1.1) N1 = 5 and
      *>   IS NOT ZERO is true.
      *>   8.3.3.6.4 GR1 - MOVE ZEROS / ZEROES to PIC X(3) fills '000'; SPACE fills spaces; QUOTES fills '"'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB510P1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 9(3) BLANK ZERO.
       01 B2 PIC 9(3) BLANK WHEN ZERO.
       01 N1 PIC S9(3) VALUE ZEROES.
       01 X1 PIC X(3) VALUE SPACES.
       01 X2 PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 0 TO B1 B2
           DISPLAY "B1=[" B1 "] B2=[" B2 "]"
           MOVE 7 TO B1
           DISPLAY "B1=[" B1 "]"
           IF N1 IS ZERO
               DISPLAY "N1 IS ZERO"
           END-IF
           IF N1 = ZEROS AND N1 = ZEROES AND N1 = ZERO
               DISPLAY "N1 = ZEROS, ZEROES, ZERO"
           END-IF
           COMPUTE N1 = ZEROES + 5 - ZEROS
           IF N1 IS NOT ZERO
               DISPLAY "N1 IS NOT ZERO"
           END-IF
           MOVE ZEROS TO X1
           MOVE ZEROES TO X2
           DISPLAY "X1=[" X1 "] X2=[" X2 "]"
           MOVE SPACE TO X1
           MOVE QUOTES TO X2
           DISPLAY "X1=[" X1 "] X2=[" X2 "]"
           EXIT PROGRAM.
       END PROGRAM PB510P1.
      *>--- test
      *> id: pb566_blank_when_zero_stored_value
      *> rules: [GR-13.18.8.4-1, 1985-GR-VI.5.4.4-1]
      *> accept: [85]
      *>---
      *> kb/Work PB566 - BLANK WHEN ZERO blanks on THE VALUE BEING STORED, not on the sending value.
      *> ISO/IEC 1989:2023 13.18.8.4 GR1: "When the BLANK WHEN ZERO clause is specified for a data item, the
      *> content of the data item is set to all spaces when the item is a receiving operand and the value being
      *> stored is zero." 13.18.8.1 says it in one line - the clause "causes the blanking of an item when a
      *> value of zero is being stored in it".
      *> WHICH value is stored is settled by 14.9.25.4 GR6 d), whose closing paragraph sends the store to
      *> 14.6.8 ("Alignment of the numeric value by decimal point, any necessary zero filling, any truncation
      *> of digits, and transfer of the algebraic data into the receiving data item, take place as defined in
      *> 14.6.8"), and for a numeric-edited receiver 14.6.8.2 r5 has "further alignment, zero fill or truncation, and transfer of digits
      *> take place as described in the general rules and editing rules in 13.18.40" - aligned on the decimal
      *> point, with zero fill or truncation at EITHER END as required. So a sending value that truncates away
      *> to zero at either end STORES zero, and the clause blanks. The arithmetic arms reach the same rule
      *> through 14.7.5 / 14.6.8 with the resultant already at the receiver's scale.
      *> Until 2026-09-20 the guard tested the raw SENDING pair, so the MOVE arm rendered digits where the
      *> arithmetic arms on identical items blanked - a silent wrong answer through the commonest verb.
      *>
      *> Each expected line below is derived from the rules above, not from the compiler:
      *>   MOVE-LOW-E   0.4 -> PIC ZZZ9 (scale 0): 14.6.8.2 r5 truncates the fraction; 0 stored -> 4 spaces.
      *>   MOVE-LOW-P   0.4 -> PIC 9(3): the same store; 13.18.8.4 GR2 makes it numeric-edited -> 3 spaces.
      *>   COMP-E/MULG-P  the arithmetic arms of the same two items - identical images (that is the point).
      *>   MOVE-HIGH    100 -> PIC 99: r5's alignment truncates the leading 1 at the OTHER end; 00 stored -> 2 spaces.
      *>   MOVE-HIGH-NZ 101 -> PIC 99: 01 stored, not zero -> "01" (the clause does nothing).
      *>   MOVE-NEG    -0.4 -> PIC ZZZ9: stores zero (algebraic zero has no sign) -> 4 spaces.
      *>   MOVE-CS-0  0.001 -> PIC $$$9.99: r5 truncates to 0.00 -> ALL 7 positions spaces, currency included
      *>                (GR1 says "the content of the data item", so no symbol renders).
      *>   MOVE-CS-NZ  1.25 -> PIC $$$9.99: nonzero, so 13.18.40.5 rule 6 a) floats the '$' to the rightmost
      *>                suppressed position of its zone -> "  $1.25".
      *>   (The VALUE 0 initialization leg is not here: a numeric literal VALUE on a numeric-edited item, the zero
      *>   literal included, is a COBOL-2023 permission - 13.18.63.3 SR6, Annex E.3.3 item 43, kb/Work PB3566 - so
      *>   it is pinned at 2023 by pb3566_numeric_edited_value_zero_2023, item ZB.)
      *>   INIT-VERB    INITIALIZE moves ZEROES to the item (14.9.20.4 GR6 c) -> 3 spaces.
      *>   DEEDIT-BACK  13.18.8.4 GR3 - the blanked item is a sending operand and the object of the operation
      *>                is numeric, so its value is zero -> "000.00", shown "  0.00".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB566BWZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-E      PIC ZZZ9    BLANK WHEN ZERO.
       01 WS-P      PIC 9(3)    BLANK WHEN ZERO.
       01 WS-HI     PIC 99      BLANK WHEN ZERO.
       01 WS-CS     PIC $$$9.99 BLANK WHEN ZERO.
       01 WS-VZ     PIC 9(3)    BLANK WHEN ZERO.
       01 WS-SRC    PIC 9V9     VALUE 0.4.
       01 WS-NSRC   PIC S9V9    VALUE -0.4.
       01 WS-BIG    PIC 9(3)    VALUE 100.
       01 WS-BACK   PIC 9(3)V99 VALUE 55.
       01  WS-BACK-E PIC ZZ9.99.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           MOVE WS-SRC TO WS-E
           DISPLAY "MOVE-LOW-E[" WS-E "]"
           MOVE WS-SRC TO WS-P
           DISPLAY "MOVE-LOW-P[" WS-P "]"
           COMPUTE WS-E = WS-SRC
           DISPLAY "COMP-E[" WS-E "]"
           MULTIPLY WS-SRC BY 1 GIVING WS-P
           DISPLAY "MULG-P[" WS-P "]"
           MOVE WS-BIG TO WS-HI
           DISPLAY "MOVE-HIGH[" WS-HI "]"
           MOVE 101 TO WS-HI
           DISPLAY "MOVE-HIGH-NZ[" WS-HI "]"
           MOVE WS-NSRC TO WS-E
           DISPLAY "MOVE-NEG[" WS-E "]"
           MOVE 0.001 TO WS-CS
           DISPLAY "MOVE-CS-0[" WS-CS "]"
           MOVE 1.25 TO WS-CS
           DISPLAY "MOVE-CS-NZ[" WS-CS "]"
           MOVE 9 TO WS-VZ
           INITIALIZE WS-VZ
           DISPLAY "INIT-VERB[" WS-VZ "]"
           MOVE WS-SRC TO WS-P
           MOVE WS-P TO WS-BACK
           MOVE WS-BACK TO WS-BACK-E
           DISPLAY "DEEDIT-BACK[" WS-BACK-E "]"
           EXIT PROGRAM.
       END PROGRAM PB566BWZ.
