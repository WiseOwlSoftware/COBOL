*>--- conformance-case
*> id: pb9111-validate-mixed-alphanumeric-positions
*> rules: [GR-13.18.40.4-15, GR-13.18.40.4-14, GR-14.9.50.4-5, GR-14.9.50.4-6,
*>    GR-13.18.17.4-1, 2014-GR-13.18.40.3-14, 2014-GR-14.9.46.3-6,
*>    2002-GR-13.16.38.3-14, 2014-GR-14.9.46.3-4, GR-14.9.50.4-4,
*>    2002-GR-13.16.16.3-1, 2014-GR-13.18.17.3-1, 2002-GR-14.8.46.3-5,
*>    2014-GR-14.9.46.3-5]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.14]
*> source-format: free
*>---
*> kb/Work PB9111 - an alphanumeric picture that mixes 'A' or '9' with other
*> symbols. ISO §2023:13.18.40.4 GR15 (the 2002 text, 13.16.38.3 GR14, and the
*> 2014 text, 13.18.40.3 GR14, the same) goes by symbol, not by category: "Each
*> symbol 'A' represents a character position that will be checked to contain an
*> alphabetic character", "Each symbol '9' represents a character position that
*> will be checked to contain a numeric character in the range 0 through 9 with
*> the possible inclusion of an operational sign". GR14 NOTE 1: "The symbol 'A'
*> is equivalent to the symbol 'X' except within the execution of a VALIDATE
*> statement." A space is alphabetic (§2023:8.8.4.4.4 GR3 b) and no digit.
*> Each line: the content of the record, then per item "." (valid) or "F" (error
*> on format), then the receiver of A1's DESTINATION clause.
*>   A1 A9XX, B1 X9, C1 99A, D1 AX, E1 A(2)9(2)X, F1 XXXX.
*>   1  "A1??" "Z1" "12A" "B?" "xy34?" "?? 1"  every position suits: ......
*>   2  "2A??" "ZZ" "ABC" "1?" "xy3 ?" "    "  A1 position 1 is no letter, B1
*>      position 2 no digit, C1 positions 1 and 2 no digits, D1 position 1 no
*>      letter, E1 position 4 no digit: FFFFF. and A1's default "B" is moved,
*>      not its content (§2023:13.18.17.4 GR1 a).
*>   3  "    " "Z " "12 " "  " "   0 " "?? 1" A1 position 2, B1 position 2 and
*>      E1 position 3 hold a space, which is no digit; the A and X positions
*>      admit it: FF..F.
*>   4  "A1??" "Z1" "123" ... C1 position 3 holds a digit, no letter: ..F...
*> An item invalid on format undergoes no content and no relation check
*> (§2023:14.9.50.4 GR5), so K1 (X9, CLASS IS NUMERIC, INVALID WHEN FL = 1)
*> holding "1Z" is in error on format alone, "Z1" on content alone, and "11" on
*> relation alone. EC-VALIDATE-FORMAT is raised for the first only (GR6 e).
*> A group whose display items all hold spaces takes its default when "none of
*> their associated internal indicators is set to invalid on format"
*> (§2023:13.18.17.4 GR1 b): G1 (XX, AX) takes "DFLT"; G2 (XX, X9) does not,
*> its 9 position being invalid, and its spaces are moved.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9111VM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 REC.
   02 A1 PIC A9XX DEFAULT IS "B" DESTINATION IS OUT-A.
   02 B1 PIC X9.
   02 C1 PIC 99A.
   02 D1 PIC AX.
   02 E1 PIC A(2)9(2)X.
   02 F1 PIC XXXX.
01 RAW REDEFINES REC PIC X(20).
01 OUT-A PIC X(4).
01 MARKS.
   02 PIC X VALIDATE-STATUS "." WHEN NO ERROR FOR A1 VALIDATE-STATUS "F" WHEN ERROR ON FORMAT FOR A1.
   02 PIC X VALIDATE-STATUS "." WHEN NO ERROR FOR B1 VALIDATE-STATUS "F" WHEN ERROR ON FORMAT FOR B1.
   02 PIC X VALIDATE-STATUS "." WHEN NO ERROR FOR C1 VALIDATE-STATUS "F" WHEN ERROR ON FORMAT FOR C1.
   02 PIC X VALIDATE-STATUS "." WHEN NO ERROR FOR D1 VALIDATE-STATUS "F" WHEN ERROR ON FORMAT FOR D1.
   02 PIC X VALIDATE-STATUS "." WHEN NO ERROR FOR E1 VALIDATE-STATUS "F" WHEN ERROR ON FORMAT FOR E1.
   02 PIC X VALIDATE-STATUS "." WHEN NO ERROR FOR F1 VALIDATE-STATUS "F" WHEN ERROR ON FORMAT FOR F1.
01 FL PIC 9 VALUE 1.
01 KREC.
   02 K1 PIC X9 CLASS IS NUMERIC INVALID WHEN FL = 1.
01 KRAW REDEFINES KREC PIC XX.
01 KF PIC X VALUE SPACE VALIDATE-STATUS "F" WHEN ERROR ON FORMAT FOR K1.
01 KC PIC X VALUE SPACE VALIDATE-STATUS "C" WHEN ERROR ON CONTENT FOR K1.
01 KR PIC X VALUE SPACE VALIDATE-STATUS "R" WHEN ERROR ON RELATION FOR K1.
01 GREC.
   02 G1 DEFAULT IS "DFLT" DESTINATION IS OUT-1.
      03 G1A PIC XX.
      03 G1B PIC AX.
   02 G2 DEFAULT IS "DFLT" DESTINATION IS OUT-2.
      03 G2A PIC XX.
      03 G2B PIC X9.
01 OUT-1 PIC X(4).
01 OUT-2 PIC X(4).
PROCEDURE DIVISION.
DECLARATIVES.
D-FORMAT SECTION.
    USE AFTER EXCEPTION CONDITION EC-VALIDATE-FORMAT.
D-F.
    DISPLAY "format exception " WITH NO ADVANCING.
END DECLARATIVES.
MAIN SECTION.
M-PARA.
    MOVE "A1??Z112AB?xy34??? 1" TO RAW PERFORM CHECK-REC
    MOVE "2A??ZZABC1?xy3 ?    " TO RAW PERFORM CHECK-REC
    MOVE "    Z 12      0 ?? 1" TO RAW PERFORM CHECK-REC
    MOVE "A1??Z1123B?xy34??? 1" TO RAW PERFORM CHECK-REC
    MOVE "1Z" TO KRAW PERFORM CHECK-K
    MOVE "Z1" TO KRAW PERFORM CHECK-K
    MOVE "11" TO KRAW PERFORM CHECK-K
    MOVE SPACES TO GREC
    MOVE "????" TO OUT-1 OUT-2
    VALIDATE GREC
    DISPLAY "[" OUT-1 "] [" OUT-2 "]"
    STOP RUN.
CHECK-REC.
    MOVE "????" TO OUT-A
    VALIDATE REC
    DISPLAY "[" RAW "] " MARKS " [" OUT-A "]".
CHECK-K.
    >>TURN EC-VALIDATE CHECKING ON
    VALIDATE KREC
    >>TURN EC-VALIDATE CHECKING OFF
    DISPLAY "[" KRAW "] " KF KC KR ".".
