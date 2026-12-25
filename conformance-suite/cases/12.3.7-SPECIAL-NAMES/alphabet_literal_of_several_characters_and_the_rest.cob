      *>--- conformance-case
      *> id: alphabet_literal_of_several_characters_and_the_rest
      *> rules: [2014-GR-12.3.6.3-7, 2002-GR-12.2.6.3-7, GR-12.3.7.4-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.4 GR7 k (§2014:12.3.6.3 GR7 k, §2002:12.2.6.3 GR7
      *> k): "If the value of the literal contains multiple characters,
      *> each character in the literal, starting with the leftmost
      *> character, is assigned successive ascending positions in the
      *> collating sequence being specified." So "CBA" gives C, B, A in
      *> this order, and "X" THRU "Z", ascending, gives X, Y, Z after
      *> them.
      *> A character not specified stands above those, and "The relative
      *> order within the set of these unspecified characters is
      *> unchanged from the native collating sequence". So the highest
      *> character of the native sequence, HIGH-VALUE in the main
      *> program, is the highest one of AL too, HIGH-VALUE in ALPHRESC.
      *> Which character it is is not shown.
      *> ALSO gives P and Q one position: in a comparison by the sequence
      *> they are equal, and neither is equal to C. A second ALSO gives
      *> S the same position, so S is equal to P.
      *> Fails if a longer literal gives one position, if the range is
      *> not ascending, or if the characters not specified have another
      *> order, the reverse one for example, or if only the first ALSO
      *> of an operand shares the position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHREST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NATIVE-HIGH PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE HIGH-VALUE TO NATIVE-HIGH
           CALL "ALPHRESC" USING NATIVE-HIGH
           STOP RUN.
       END PROGRAM ALPHREST.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHRESC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "CBA" "X" THRU "Z" "P" ALSO "Q"
               ALSO "S".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X OCCURS 5.
       01  P-ITEM PIC X VALUE "P".
       01  Q-ITEM PIC X VALUE "Q".
       01  C-ITEM PIC X VALUE "C".
       01  S-ITEM PIC X VALUE "S".
       LINKAGE SECTION.
       01  NATIVE-HIGH PIC X.
       PROCEDURE DIVISION USING NATIVE-HIGH.
       MAIN-P.
           MOVE "Z" TO E (1)
           MOVE "A" TO E (2)
           MOVE "C" TO E (3)
           MOVE "X" TO E (4)
           MOVE "B" TO E (5)
           SORT E ASCENDING E COLLATING SEQUENCE IS AL
           DISPLAY "SPECIFIED " T
           IF NATIVE-HIGH = HIGH-VALUE
               DISPLAY "THE HIGHEST IS THE NATIVE ONE"
           ELSE
               DISPLAY "THE HIGHEST IS ANOTHER"
           END-IF
           IF P-ITEM = Q-ITEM AND P-ITEM NOT = C-ITEM
               DISPLAY "P AND Q ARE EQUAL"
           ELSE
               DISPLAY "P AND Q DIFFER"
           END-IF
           IF P-ITEM = S-ITEM
               DISPLAY "P AND S ARE EQUAL"
           ELSE
               DISPLAY "P AND S DIFFER"
           END-IF
           GOBACK.
       END PROGRAM ALPHRESC.
