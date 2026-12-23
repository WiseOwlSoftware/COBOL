*>--- conformance-case
*> id: pb8590_argument_of_an_invocation_in_a_position
*> rules: [GR-8.4.3.4.4-1, 2014-GR-8.4.2.4.3-1, 2002-GR-8.4.2.4.3-1]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> An inline invocation "references a temporary data item with the same class, category, and content as the
*> temp-identifier that would be returned from the execution of the applicable form of INVOKE statement"
*> (§2023:8.4.3.4.4 GR1, §2014:8.4.2.4.3 GR1, §2002:8.4.2.4.3 GR1), and its arguments "are the operands specified
*> within parentheses in the inline method invocation" (GR1a), wherever the invocation stands: here in the
*> subscript or the reference-modifier of a receiving operand, among the operands of an arithmetic statement
*> whose receiver's subscript activates a function, in the FROM and BY phrases of PERFORM and in INITIALIZE
*> (kb/Work PB8590).
*>
*> Expected values are DERIVED. T holds 5 4 3 2 1 and N is 3, so T(N) is 3. PLUS1 returns its argument plus 1 and
*> PB8590F its argument, so PLUS1(T(N)) is 4 and PB8590F(N) is 3. Every leg starts from E = 10 20 30 40 50. A
*> method that received a zero, or no argument, in place of T(N) would name E(1), or end the program.
*>   01-05  the subscript of a receiver is 4: E(4) = 40 becomes 7, 40+1, 40-1, 40*2, 40/2.
*>   06     COMPUTE E(4) = 4 + 1.          07  COMPUTE E(3) = 4.       08  E(3) = 30 + 4.
*>   09     position 4 of "abcdef" is z.   10  condition-name SEVEN(4) is made true: C(4) = 7.
*>   11     E(1) is initialized to 4.      12  R from 4 to 5: 4 5.     13  R from 1 by 4: 1 5.
*>   14     E(4) from 1 to 2: 1 2, and it ends at 3.
*>   15-20  the subscript is PLUS1(N + 0) = 4; DIGITS("03") + 1 = 4; PLUS1(PB8590F(T(N))) = 4; PLUS1(V OF O) = 4, V
*>          being 3; T(PLUS1(T(5))) = T(2) = 4; and PB8590F(T(N)) = 3: that element becomes 7.
*>   21     in a method: MOD(MPLUS1(T(N)) 5) + 1 is 5, so E(5) becomes 7.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB8590F.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC 9(3).
01 R PIC 9(3).
PROCEDURE DIVISION USING P RETURNING R.
MAIN.
   MOVE P TO R
   GOBACK.
END FUNCTION PB8590F.

IDENTIFICATION DIVISION.
CLASS-ID. PB8590K INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY. CLASS BASE.
FACTORY.
PROCEDURE DIVISION.
METHOD-ID. PLUS1.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC 9(3).
01 R PIC 9(3).
PROCEDURE DIVISION USING P RETURNING R.
   COMPUTE R = P + 1.
END METHOD PLUS1.
METHOD-ID. DIGITS.
DATA DIVISION.
LINKAGE SECTION.
01 P.
   02 PX PIC X(2).
01 R PIC 9(3).
PROCEDURE DIVISION USING P RETURNING R.
   COMPUTE R = FUNCTION NUMVAL(PX).
END METHOD DIGITS.
END FACTORY.
OBJECT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 V PIC 9(3) PROPERTY VALUE 3.
01 TB.
   02 T PIC 9(3) OCCURS 5.
01 EB.
   02 E PIC 9(3) OCCURS 5.
01 N PIC 9(3) VALUE 3.
01 J PIC 9(3).
PROCEDURE DIVISION.
METHOD-ID. MPLUS1.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC 9(3).
01 R PIC 9(3).
PROCEDURE DIVISION USING P RETURNING R.
   COMPUTE R = P + 1.
END METHOD MPLUS1.
METHOD-ID. INSIDE.
PROCEDURE DIVISION.
   PERFORM VARYING J FROM 1 BY 1 UNTIL J > 5
      COMPUTE T(J) = 6 - J
      COMPUTE E(J) = J * 10
   END-PERFORM
   MOVE 7 TO E(FUNCTION MOD(SELF :: "MPLUS1" (T(N)) 5) + 1)
   DISPLAY "21 " EB.
END METHOD INSIDE.
END OBJECT.
END CLASS PB8590K.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB8590P.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
   CLASS PB8590K
   PROPERTY V
   FUNCTION PB8590F.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O OBJECT REFERENCE PB8590K.
01 TB.
   02 T PIC 9(3) OCCURS 5.
01 EB.
   02 E PIC 9(3) OCCURS 5.
01 CB.
   02 C PIC 9 OCCURS 5.
      88 SEVEN VALUE 7.
01 X PIC X(6).
01 D PIC X(6) VALUE "ab03cd".
01 N PIC 9(3) VALUE 3.
01 R PIC 9(3).
01 J PIC 9(3).
PROCEDURE DIVISION.
MAIN.
   INVOKE PB8590K "NEW" RETURNING O
   PERFORM START-LEG
   MOVE 7 TO E(PB8590K :: "PLUS1" (T(N)))
   DISPLAY "01 " EB
   PERFORM START-LEG
   ADD 1 TO E(PB8590K :: "PLUS1" (T(N)))
   DISPLAY "02 " EB
   PERFORM START-LEG
   SUBTRACT 1 FROM E(PB8590K :: "PLUS1" (T(N)))
   DISPLAY "03 " EB
   PERFORM START-LEG
   MULTIPLY 2 BY E(PB8590K :: "PLUS1" (T(N)))
   DISPLAY "04 " EB
   PERFORM START-LEG
   DIVIDE 2 INTO E(PB8590K :: "PLUS1" (T(N)))
   DISPLAY "05 " EB
   PERFORM START-LEG
   COMPUTE E(PB8590K :: "PLUS1" (T(N))) = PB8590K :: "PLUS1" (T(N)) + 1
   DISPLAY "06 " EB
   PERFORM START-LEG
   COMPUTE E(PB8590F(N)) = PB8590K :: "PLUS1" (T(N))
   DISPLAY "07 " EB
   PERFORM START-LEG
   ADD PB8590K :: "PLUS1" (T(N)) TO E(PB8590F(N))
   DISPLAY "08 " EB
   MOVE "abcdef" TO X
   MOVE "z" TO X(PB8590K :: "PLUS1" (T(N)) : 1)
   DISPLAY "09 " X
   MOVE ZEROS TO CB
   SET SEVEN(PB8590K :: "PLUS1" (T(N))) TO TRUE
   DISPLAY "10 " CB
   PERFORM START-LEG
   INITIALIZE E(1) REPLACING NUMERIC DATA BY PB8590K :: "PLUS1" (T(N))
   DISPLAY "11 " EB
   PERFORM VARYING R FROM PB8590K :: "PLUS1" (T(N)) BY 1 UNTIL R > 5
      DISPLAY "12 " R
   END-PERFORM
   PERFORM VARYING R FROM 1 BY PB8590K :: "PLUS1" (T(N)) UNTIL R > 5
      DISPLAY "13 " R
   END-PERFORM
   PERFORM VARYING E(PB8590K :: "PLUS1" (T(N))) FROM 1 BY 1 UNTIL E(4) > 2
      DISPLAY "14 " E(4)
   END-PERFORM
   DISPLAY "14 " E(4)
   PERFORM START-LEG
   MOVE 7 TO E(PB8590K :: "PLUS1" (N + 0))
   DISPLAY "15 " EB
   PERFORM START-LEG
   MOVE 7 TO E(PB8590K :: "DIGITS" (D(N : 2)) + 1)
   DISPLAY "16 " EB
   PERFORM START-LEG
   MOVE 7 TO E(PB8590K :: "PLUS1" (PB8590F(T(N))))
   DISPLAY "17 " EB
   PERFORM START-LEG
   MOVE 7 TO E(PB8590K :: "PLUS1" (V OF O))
   DISPLAY "18 " EB
   PERFORM START-LEG
   MOVE 7 TO E(T(PB8590K :: "PLUS1" (T(5))))
   DISPLAY "19 " EB
   PERFORM START-LEG
   MOVE 7 TO E(PB8590F(T(N)))
   DISPLAY "20 " EB
   INVOKE O "INSIDE"
   STOP RUN.
START-LEG.
   PERFORM VARYING J FROM 1 BY 1 UNTIL J > 5
      COMPUTE T(J) = 6 - J
      COMPUTE E(J) = J * 10
   END-PERFORM.
END PROGRAM PB8590P.
