      *>--- conformance-case
      *> id: pb5577-validate-edited-format
      *> rules: [GR-14.9.50.4-6, GR-13.18.40.4-15, GR-13.18.40.4-19, DOC-A.1-86,
      *>    2014-GR-13.18.40.3-14, 2014-DOC-A.1-79]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.50.4 GR6 a: stage one checks each elementary
      *> item "for compatibility with the PICTURE, SIGN, and USAGE
      *> clauses"; §2023:13.18.40.4 GR15 says, symbol by symbol, what
      *> each character position of an edited item "will be checked to
      *> contain". Each line shows the content, then " invalid" when
      *> EC-VALIDATE-FORMAT is raised:
      *>   - ZZ9.99: a Z position holds a space only as a leading zero
      *>     (" 12.34" valid, "1 2.34" invalid), a 9 a digit ("  1.5 "
      *>     invalid);
      *>   - -ZZ9: the '-' position holds a space or '-' ("+ 12"
      *>     invalid); 99/99/99: '/' holds a slant; 999CR: CR or two
      *>     spaces (Table 8), never DB; $$$9.99: the floating currency
      *>     symbol lands left of the first digit; ***9: '*' only as a
      *>     leading zero;
      *>   - XXBXX, AA/99, NNBNN: B a space, '/' a slant, A an
      *>     alphabetic character, 9 a digit; X and N anything;
      *>   - +9.9E+99: the 'E' position holds E;
      *>   - ZZ9 BLANK WHEN ZERO all spaces is valid (the edit of zero);
      *>     9.99 all spaces is not;
      *>   - E13 is invalid on format, so its DEFAULT 7 is what its
      *>     DESTINATION clause moves (§2023:13.18.18.4 GR3): "  7".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PE1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1.
           05  E1        PIC ZZ9.99.
       01  R1X REDEFINES R1 PIC X(6).
       01  R2.
           05  E2        PIC -ZZ9.
       01  R2X REDEFINES R2 PIC X(4).
       01  R3.
           05  E3        PIC 99/99/99.
       01  R3X REDEFINES R3 PIC X(8).
       01  R4.
           05  E4        PIC XXBXX.
       01  R4X REDEFINES R4 PIC X(5).
       01  R5.
           05  E5        PIC AA/99.
       01  R5X REDEFINES R5 PIC X(5).
       01  R6.
           05  E6        PIC +9.9E+99.
       01  R6X REDEFINES R6 PIC X(8).
       01  R7.
           05  E7        PIC 999CR.
       01  R7X REDEFINES R7 PIC X(5).
       01  R8.
           05  E8        PIC $$$9.99.
       01  R8X REDEFINES R8 PIC X(7).
       01  R9.
           05  E9        PIC ZZ9 BLANK WHEN ZERO.
       01  R9X REDEFINES R9 PIC X(3).
       01  R10.
           05  E10       PIC 9.99.
       01  R10X REDEFINES R10 PIC X(4).
       01  R11.
           05  E11       PIC ***9.
       01  R11X REDEFINES R11 PIC X(4).
       01  R12.
           05  E12       PIC NNBNN.
       01  R12X REDEFINES R12 PIC N(5).
       01  R13.
           05  E13       PIC ZZ9 DEFAULT 7 DESTINATION OUT-E.
       01  R13X REDEFINES R13 PIC X(3).
       01  OUT-E         PIC ZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FORMAT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-FORMAT.
       D-F.
           DISPLAY " invalid" WITH NO ADVANCING.
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           MOVE " 12.34" TO R1X PERFORM V1
           MOVE "  1.5 " TO R1X PERFORM V1
           MOVE "1 2.34" TO R1X PERFORM V1
           MOVE "  0.00" TO R1X PERFORM V1
           MOVE "- 12" TO R2X PERFORM V2
           MOVE "+ 12" TO R2X PERFORM V2
           MOVE "  12" TO R2X PERFORM V2
           MOVE "12/31/99" TO R3X PERFORM V3
           MOVE "12-31-99" TO R3X PERFORM V3
           MOVE "AB CD" TO R4X PERFORM V4
           MOVE "ABXCD" TO R4X PERFORM V4
           MOVE "XY/12" TO R5X PERFORM V5
           MOVE "X1/12" TO R5X PERFORM V5
           MOVE "XY/1A" TO R5X PERFORM V5
           MOVE "+1.5E+02" TO R6X PERFORM V6
           MOVE "+1.5X+02" TO R6X PERFORM V6
           MOVE "123CR" TO R7X PERFORM V7
           MOVE "123  " TO R7X PERFORM V7
           MOVE "123DB" TO R7X PERFORM V7
           MOVE "  $1.50" TO R8X PERFORM V8
           MOVE "$  1.50" TO R8X PERFORM V8
           MOVE "   " TO R9X PERFORM V9
           MOVE "    " TO R10X PERFORM V10
           MOVE "**12" TO R11X PERFORM V11
           MOVE "*1*2" TO R11X PERFORM V11
           MOVE N"AB CD" TO R12X PERFORM V12
           MOVE N"AB/CD" TO R12X PERFORM V12
           MOVE "1 2" TO R13X PERFORM V13
           DISPLAY "OUT-E [" OUT-E "]"
           STOP RUN.
       V1.
           DISPLAY "[" R1X "]" WITH NO ADVANCING
           VALIDATE R1
           DISPLAY " ".
       V2.
           DISPLAY "[" R2X "]" WITH NO ADVANCING
           VALIDATE R2
           DISPLAY " ".
       V3.
           DISPLAY "[" R3X "]" WITH NO ADVANCING
           VALIDATE R3
           DISPLAY " ".
       V4.
           DISPLAY "[" R4X "]" WITH NO ADVANCING
           VALIDATE R4
           DISPLAY " ".
       V5.
           DISPLAY "[" R5X "]" WITH NO ADVANCING
           VALIDATE R5
           DISPLAY " ".
       V6.
           DISPLAY "[" R6X "]" WITH NO ADVANCING
           VALIDATE R6
           DISPLAY " ".
       V7.
           DISPLAY "[" R7X "]" WITH NO ADVANCING
           VALIDATE R7
           DISPLAY " ".
       V8.
           DISPLAY "[" R8X "]" WITH NO ADVANCING
           VALIDATE R8
           DISPLAY " ".
       V9.
           DISPLAY "[" R9X "]" WITH NO ADVANCING
           VALIDATE R9
           DISPLAY " ".
       V10.
           DISPLAY "[" R10X "]" WITH NO ADVANCING
           VALIDATE R10
           DISPLAY " ".
       V11.
           DISPLAY "[" R11X "]" WITH NO ADVANCING
           VALIDATE R11
           DISPLAY " ".
       V12.
           DISPLAY "[" R12X "]" WITH NO ADVANCING
           VALIDATE R12
           DISPLAY " ".
       V13.
           DISPLAY "[" R13X "]" WITH NO ADVANCING
           VALIDATE R13
           DISPLAY " ".
