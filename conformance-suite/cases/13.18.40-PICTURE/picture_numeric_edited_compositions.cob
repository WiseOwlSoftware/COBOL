      *>--- conformance-case
      *> id: picture_numeric_edited_compositions
      *> rules: [2014-GR-13.18.40.3-12, GR-13.18.40.4-13,
      *>    2002-GR-13.16.38.3-12, 2002-GR-14.5.8-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.3 GR12 a), §2014:13.18.40.3 GR12 a) and
      *> §2023:13.18.40.4 GR13 a) name
      *> what makes an item a fixed-point numeric-edited one: a 'Z' or
      *> an '*' (A1, A2); two identical symbols from '+', '-' and the
      *> currency symbol (B1 to B3); a '9' with one of 'B', 'CR',
      *> 'DB', '0', '/', ',', '.', '+', '-' and the currency symbol
      *> (C1 to C10, in that order). By b) the significand is the
      *> character-string of a numeric item (D1) or of a fixed-point
      *> numeric-edited one (D2).
      *> Only a numeric-edited item is edited, so each item displays
      *> its value with the insertion characters of the editing rules
      *> (§2002:13.16.38.4, §2014:13.18.40.4, §2023:13.18.40.5):
      *> simple insertion puts
      *> a space, '0', '/' or ',' in the place of its symbol; 'CR',
      *> 'DB' and '-' stand for a negative value; of two floating
      *> symbols one position is a digit. The exponent of D1 is 0,
      *> for 123 is 123 times 1; that of D2 is 2.
      *> Fails if a character-string is refused or edited otherwise.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMEDCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A1  PIC Z9.
       01  A2  PIC *9.
       01  B1  PIC ++.
       01  B2  PIC --.
       01  B3  PIC $$.
       01  C1  PIC 99B99.
       01  C2  PIC 99CR.
       01  C3  PIC 99DB.
       01  C4  PIC 9900.
       01  C5  PIC 99/99.
       01  C6  PIC 9,999.
       01  C7  PIC 9.9.
       01  C8  PIC +99.
       01  C9  PIC 99-.
       01  C10 PIC $99.
       01  D1  PIC 9(3)E+99.
       01  D2  PIC -9.9E+99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO A1
           DISPLAY "A1=[" A1 "]"
           MOVE 5 TO A2
           DISPLAY "A2=[" A2 "]"
           MOVE 5 TO B1
           DISPLAY "B1=[" B1 "]"
           MOVE -5 TO B2
           DISPLAY "B2=[" B2 "]"
           MOVE 5 TO B3
           DISPLAY "B3=[" B3 "]"
           MOVE 1234 TO C1
           DISPLAY "C1=[" C1 "]"
           MOVE -5 TO C2
           DISPLAY "C2=[" C2 "]"
           MOVE -5 TO C3
           DISPLAY "C3=[" C3 "]"
           MOVE 12 TO C4
           DISPLAY "C4=[" C4 "]"
           MOVE 1234 TO C5
           DISPLAY "C5=[" C5 "]"
           MOVE 1234 TO C6
           DISPLAY "C6=[" C6 "]"
           MOVE 1.2 TO C7
           DISPLAY "C7=[" C7 "]"
           MOVE 12 TO C8
           DISPLAY "C8=[" C8 "]"
           MOVE -12 TO C9
           DISPLAY "C9=[" C9 "]"
           MOVE 12 TO C10
           DISPLAY "C10=[" C10 "]"
           MOVE 123 TO D1
           DISPLAY "D1=[" D1 "]"
           MOVE -120 TO D2
           DISPLAY "D2=[" D2 "]"
           STOP RUN.
