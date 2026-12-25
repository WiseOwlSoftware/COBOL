      *>--- conformance-case
      *> id: pb7030_unstring_forms_85
      *> rules: [1985-SR-VI.6.27.3-1, 1985-SR-VI.6.27.3-2,
      *>    1985-SR-VI.6.27.3-3, 1985-SR-VI.6.27.3-4,
      *>    1985-SR-VI.6.27.3-5, 1985-SR-VI.6.27.3-7,
      *>    1985-GR-VI.6.27.4-1, 1985-GR-VI.6.27.4-2,
      *>    1985-GR-VI.6.27.4-4, 1985-GR-VI.6.27.4-6,
      *>    1985-GR-VI.6.27.4-7, 1985-GR-VI.6.27.4-12,
      *>    1985-GR-VI.6.27.4-13, 1985-GR-VI.6.27.4-14,
      *>    1985-GR-VI.6.27.4-15, 1985-GR-VI.6.27.4-16,
      *>    1985-GR-VI.6.27.4-20, 1985-FMT-VI.6.27.2,
      *>    2014-FMT-14.9.44.1, FMT-14.9.48.2, 2002-FMT-14.8.44.1,
      *>    2014-GR-14.9.44.3-11, GR-14.9.48.4-11, GR-14.9.48.4-3,
      *>    GR-14.9.48.4-5, GR-14.9.48.4-12, GR-14.9.48.4-13,
      *>    2014-GR-14.9.44.3-17]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §1985:VI.6.27.4 GR2, GR3, GR4 - SRC (identifier-1, 9 characters
      *> "AA,BBB;CC") is the sending area, the receivers are R1 to R3, a
      *> delimiter is a nonnumeric literal or an identifier (SR1, SR2).
      *> U1 (DELIMITED BY "," OR ";", DELIMITER IN, COUNT IN, POINTER,
      *> TALLYING IN, ON and NOT ON OVERFLOW, identifiers-4 to -8 as SR3
      *> to SR5 describe them): GR13 the characters before each
      *> delimiter move to the receiver (padded with spaces), the
      *> delimiter to its DELIMITER item (the end of the data gives a
      *> space, GR13d), the count of characters excluding the delimiter
      *> to its COUNT item (GR5): AA , 2; BBB ; 3; CC (end) space 2.
      *> GR6, GR14, GR15 - POINTER starts at 1 and ends at 1 plus the
      *> characters examined: 10. GR7, GR14, GR16 - TALLYING, started at 0
      *> by the program, is 3 receivers accessed. GR20 - all data used,
      *> so NOT ON OVERFLOW runs. U8 repeats U1 with the optional words
      *> IN, WITH and ON omitted: the same results.
      *> GR9 - two contiguous delimiters empty the receiving area: U2
      *> "A,,B" gives "A ", spaces, "B "; "1,,3" into numeric items gives
      *> 1, 0, 3. GR8 - the ALL phrase treats contiguous delimiters as
      *> one: U3 "A,,,B" gives "A", "B" with TALLYING 2. GR12 - with
      *> "--" OR "-" each match is one delimiter and no character is in
      *> two: U4 "A--B-C" gives A, B, C with delimiters "--" and "- ".
      *> GR13b - with no DELIMITED BY each receiver takes as many
      *> characters as it holds: U5 "ABCDEFGH" gives ABC, DEF, "GH ".
      *> U6 more data than receivers: overflow; U7 data exhausted: no
      *> overflow. U9 POINTER 4 examines from the fourth character:
      *> BBB, CC, pointer 10, delimiters as identifiers (ALL).
      *> GR13b - U11 a signed receiver whose sign takes no position of its
      *> own: PIC S9(3) examines three characters of "123ABC", so R1 has
      *> ABC. Fails if one character less is examined for every signed
      *> item (12 and 3ABC).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030W1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC PIC X(9) VALUE "AA,BBB;CC".
       01  R1 PIC X(5).
       01  R2 PIC X(5).
       01  R3 PIC X(5).
       01  D1 PIC X.
       01  D2 PIC X.
       01  D3 PIC X.
       01  C1 PIC 99.
       01  C2 PIC 99.
       01  C3 PIC 99.
       01  P PIC 99.
       01  TL PIC 99.
       01  E1 PIC Z9.
       01  E2 PIC Z9.
       01  E3 PIC Z9.
       01  S2 PIC X(4) VALUE "A,,B".
       01  X1 PIC XX.
       01  X2 PIC XX.
       01  X3 PIC XX.
       01  S2N PIC X(4) VALUE "1,,3".
       01  N1 PIC 9.
       01  N2 PIC 9.
       01  N3 PIC 9.
       01  NA1 PIC X.
       01  NA2 PIC X.
       01  NA3 PIC X.
       01  S3 PIC X(5) VALUE "A,,,B".
       01  Y1 PIC XXX.
       01  Y2 PIC XXX.
       01  Y3 PIC XXX.
       01  S4 PIC X(6) VALUE "A--B-C".
       01  Z1 PIC XXX.
       01  Z2 PIC XXX.
       01  Z3 PIC XXX.
       01  DA PIC XX.
       01  DB PIC XX.
       01  S5 PIC X(8) VALUE "ABCDEFGH".
       01  Q1 PIC XXX.
       01  Q2 PIC XXX.
       01  Q3 PIC XXX.
       01  W1 PIC X(5).
       01  S7 PIC X VALUE "A".
       01  S11 PIC X(6) VALUE "123ABC".
       01  SN PIC S9(3).
       01  DL1 PIC X VALUE ";".
       01  DL2 PIC X VALUE ",".
       01  AL1 PIC AAA.
       PROCEDURE DIVISION.
       P1.
           MOVE 1 TO P.
           MOVE 0 TO TL.
           UNSTRING SRC DELIMITED BY "," OR ";"
               INTO R1 DELIMITER IN D1 COUNT IN C1
                    R2 DELIMITER IN D2 COUNT IN C2
                    R3 DELIMITER IN D3 COUNT IN C3
               WITH POINTER P TALLYING IN TL
               ON OVERFLOW DISPLAY "U1 OVERFLOW"
               NOT ON OVERFLOW DISPLAY "U1 OK"
           END-UNSTRING.
           MOVE C1 TO E1
           MOVE C2 TO E2
           MOVE C3 TO E3
           DISPLAY "U1A " R1 "|" D1 "|" E1.
           DISPLAY "U1B " R2 "|" D2 "|" E2.
           DISPLAY "U1C " R3 "|" D3 "|" E3.
           MOVE P TO E1
           MOVE TL TO E2
           DISPLAY "U1D P" E1 " T" E2.
           MOVE SPACES TO R1 R2 R3 D1 D2 D3.
           MOVE 0 TO C1 C2 C3 TL.
           MOVE 1 TO P.
           UNSTRING SRC DELIMITED BY "," OR ";"
               INTO R1 DELIMITER D1 COUNT C1
                    R2 DELIMITER D2 COUNT C2
                    R3 DELIMITER D3 COUNT C3
               POINTER P TALLYING TL
               OVERFLOW DISPLAY "U8 OVERFLOW"
               NOT OVERFLOW DISPLAY "U8 OK"
           END-UNSTRING.
           MOVE C1 TO E1
           MOVE C2 TO E2
           MOVE C3 TO E3
           DISPLAY "U8A " R1 "|" D1 "|" E1.
           DISPLAY "U8B " R2 "|" D2 "|" E2.
           DISPLAY "U8C " R3 "|" D3 "|" E3.
           MOVE P TO E1
           MOVE TL TO E2
           DISPLAY "U8D P" E1 " T" E2.
           UNSTRING S2 DELIMITED BY "," INTO X1 X2 X3.
           DISPLAY "U2 " X1 "|" X2 "|" X3.
           UNSTRING S2N DELIMITED BY "," INTO N1 N2 N3.
           MOVE N1 TO NA1
           MOVE N2 TO NA2
           MOVE N3 TO NA3
           DISPLAY "U2N " NA1 NA2 NA3.
           MOVE SPACES TO Y1 Y2 Y3.
           MOVE 0 TO TL.
           UNSTRING S3 DELIMITED BY ALL "," INTO Y1 Y2 Y3
               TALLYING IN TL.
           MOVE TL TO E1
           DISPLAY "U3 " Y1 "|" Y2 "|" Y3 "|" E1.
           UNSTRING S4 DELIMITED BY "--" OR "-"
               INTO Z1 DELIMITER IN DA Z2 DELIMITER IN DB Z3.
           DISPLAY "U4 " Z1 "|" DA "|" Z2 "|" DB "|" Z3.
           UNSTRING S5 INTO Q1 Q2 Q3.
           DISPLAY "U5 " Q1 "|" Q2 "|" Q3.
           UNSTRING SRC DELIMITED BY "," OR ";" INTO W1
               ON OVERFLOW DISPLAY "U6 OVERFLOW"
               NOT ON OVERFLOW DISPLAY "U6 OK"
           END-UNSTRING.
           DISPLAY "U6 " W1.
           UNSTRING S7 DELIMITED BY "," INTO W1
               ON OVERFLOW DISPLAY "U7 OVERFLOW"
               NOT ON OVERFLOW DISPLAY "U7 OK"
           END-UNSTRING.
           MOVE SPACES TO R1 R2.
           MOVE 4 TO P.
           UNSTRING SRC DELIMITED BY ALL DL1 OR ALL DL2
               INTO R1 R2 WITH POINTER P.
           MOVE P TO E1
           DISPLAY "U9 " R1 "|" R2 "|P" E1.
           UNSTRING S3 DELIMITED BY "," INTO AL1.
           DISPLAY "U10 " AL1.
           UNSTRING S11 INTO SN R1.
           IF SN = 123 AND R1 = "ABC"
               DISPLAY "U11 OK"
           ELSE
               DISPLAY "U11 WRONG".
           STOP RUN.
