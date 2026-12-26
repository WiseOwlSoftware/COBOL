      *>--- conformance-case
      *> id: locale_picture_symbols_and_their_order
      *> rules: [2014-SR-13.18.40.2-30, 2014-SR-13.18.40.2-31,
      *>    2014-SR-13.18.40.5-p9, GR-13.18.40.5-15,
      *>    2014-GR-13.18.40.4-15, 2002-GR-13.16.38.4-15,
      *>    2002-SR-13.16.38.2-28, SR-13.18.40.3-33,
      *>    2002-SR-13.16.38.5-p9]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> E13: of 0.05 the Z positions are spaces and "the decimal point
      *> position" stops the suppression, so the zero after the point
      *> stays, as in E14.
      *> E15 has Z in each digit position, on both sides of the point.
      *> "If the value is not zero, the result is the same as if the
      *> zero suppression with replacement were defined only to the left
      *> of the decimal point position", so 0.05 in E15 is as in E13;
      *> "If the value is zero, all character positions of the item will
      *> contain the character space", the point too (§2014:13.18.40.4
      *> GR15, §2002:13.16.38.4 GR15).
      *> So it is in E16, where the sign and the currency string are
      *> spaces too.
      *> The PICTURE clause with the LOCALE phrase, format 2.
      *> §2014:13.18.40.2 SR30: "Character-string-1 shall contain at
      *> least one of the symbols 'Z' or '9'." E1 has the 9 alone, E2
      *> the Z alone, E3 both.
      *> §2014:13.18.40.2 SR31: "Each of the symbols from the set '+',
      *> '.', the currency symbol may appear only once". E4 has each of
      *> the three once, the others one or two of them.
      *> §2014:13.18.40.5: Table 12 says which symbol may precede
      *> which. Every x of the table stands in one of the items: 9
      *> after 9 (E1), cs (E5), the point (E6), + (E6) and Z (E3); cs
      *> after + (E4); the point after 9 (E5), cs (E7), + (E8) and Z
      *> (E9); Z after cs (E10), the point (E11), + (E12), Z (E2).
      *> What the locale writes is not in the output. Each item has the
      *> 12 positions of its SIZE phrase. 42 stored by 999 and by ZZZ
      *> has other characters, by ZZZ and by ZZ9 the same. Zero stored
      *> by ZZZ is all spaces, by ZZ9 not (§2014:13.18.40.4 GR15).
      *> Fails if a compiler asks for both symbols, refuses a legal
      *> order, or takes 9 and Z for the same symbol.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICLSYM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  E1  PIC 999        LOCALE SIZE IS 12.
           05  E2  PIC ZZZ        LOCALE SIZE IS 12.
           05  E3  PIC ZZ9        LOCALE SIZE IS 12.
           05  E4  PIC +$ZZ9.99   LOCALE SIZE IS 12.
           05  E5  PIC $9.9       LOCALE SIZE IS 12.
           05  E6  PIC +9.9       LOCALE SIZE IS 12.
           05  E7  PIC $.9        LOCALE SIZE IS 12.
           05  E8  PIC +.9        LOCALE SIZE IS 12.
           05  E9  PIC Z.9        LOCALE SIZE IS 12.
           05  E10 PIC $Z9        LOCALE SIZE IS 12.
           05  E11 PIC .ZZ        LOCALE SIZE IS 12.
           05  E12 PIC +Z9        LOCALE SIZE IS 12.
       01  E13 PIC ZZ.99 LOCALE SIZE IS 12.
       01  E14 PIC .99 LOCALE SIZE IS 12.
       01  E15 PIC ZZ.ZZ LOCALE SIZE IS 12.
       01  E16 PIC +$ZZ LOCALE SIZE IS 12.
       01  L PIC 999.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LENGTH (R) TO L
           IF L = 144
               DISPLAY "TWELVE ITEMS OF TWELVE"
           ELSE
               DISPLAY "WRONG SIZE"
           END-IF
           MOVE 42 TO E1 E2 E3
           IF E1 = E2
               DISPLAY "WRONG: 9 IS NOT Z"
           ELSE
               DISPLAY "9 IS NOT Z"
           END-IF
           IF E2 = E3
               DISPLAY "42 BY ZZZ AND BY ZZ9"
           ELSE
               DISPLAY "WRONG: 42 BY ZZZ AND BY ZZ9"
           END-IF
           MOVE 0 TO E2 E3
           IF E2 = SPACES
               DISPLAY "ZERO BY ZZZ IS SPACES"
           ELSE
               DISPLAY "WRONG: ZERO BY ZZZ IS SPACES"
           END-IF
           IF E3 = SPACES
               DISPLAY "WRONG: ZERO BY ZZ9 HAS A DIGIT"
           ELSE
               DISPLAY "ZERO BY ZZ9 HAS A DIGIT"
           END-IF
           MOVE 0.05 TO E13 E14
           IF E13 = E14
               DISPLAY "Z STOPS AT THE POINT"
           ELSE
               DISPLAY "WRONG: Z STOPS AT THE POINT"
           END-IF
           MOVE 0.05 TO E15
           IF E15 = E13
               DISPLAY "ALL Z, NOT ZERO: ZEROS AFTER THE POINT"
           ELSE
               DISPLAY "WRONG: NO ZEROS AFTER THE POINT"
           END-IF
           MOVE 0 TO E15
           IF E15 = SPACES
               DISPLAY "ALL Z, ZERO: SPACES"
           ELSE
               DISPLAY "WRONG: THE POINT OF A ZERO STAYS"
           END-IF
           MOVE 0 TO E16
           IF E16 = SPACES
               DISPLAY "ZERO BY +$ZZ IS SPACES"
           ELSE
               DISPLAY "WRONG: SIGN OR CURRENCY OF A ZERO"
           END-IF
           STOP RUN.
