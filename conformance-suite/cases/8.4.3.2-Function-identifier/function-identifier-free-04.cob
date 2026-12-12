*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: func-omitted-arg
*> rules: [SR-8.4.3.2.3-7]
*> portable: unverified
*>---
*> ISO 8.4.3.2 SR7 - OMITTED shall not be specified as an intrinsic-function argument (P7 Step 12:
*> the functionArgument grammar admits the 8.4.3.2.2 format's OMITTED alternative as a superset parse;
*> the binder rejects it for intrinsics with COBOL1544).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGFOMIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R PIC 9(3).
PROCEDURE DIVISION.
MAIN-PARA.
    COMPUTE R = FUNCTION MAX(OMITTED, 4).
    DISPLAY R.
    STOP RUN.
*>--- test
*> id: pb1060_address_identifier_evaluate_argument
*> rules: [SR-8.4.3.2.3-8, SR-8.4.3.2.3-10, SR-14.9.13.3-7, GR-14.9.13.4-3, AR-15.14.3-1, AR-15.50.3-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1060 - an ADDRESS-IDENTIFIER (ISO/IEC 1989:2023 8.4.3.1.2
      *> identifier Format 9) is an identifier in two more operand positions:
      *> an EVALUATE selection subject / object, and a function argument.
      *> RULE (14.9.13.3 SR7 a): selection objects "shall be valid operands
      *> for comparison to the corresponding operand in the set of
      *> selection subjects in accordance with 8.8.4.2" - the relation that
      *> compares data-pointers (8.8.4.2.2 Format 3), and 8.4.3.11.4 GR1
      *> makes ADDRESS OF a "unique data item of class pointer".
      *> RULE (8.4.3.2.3 SR8): "Argument-1 shall be an identifier, a
      *> literal, a boolean expression, or an arithmetic expression";
      *> SR10: a BY VALUE formal of a user-defined function takes an
      *> argument "of class numeric, object, or pointer".
      *> RULE (15.14.3 r1 / 15.50.3 r1): BYTE-LENGTH / LENGTH admit "a data
      *> item of any class or category" - the pointer item, 8 bytes in
      *> this implementation (the USAGE POINTER carrier width).
      *> Before the fix the EVALUATE drew COBOL2318 "used as a
      *> condition" and the argument COBOL0901 "ADDRESS is a reserved
      *> word". The sweep found a WRONG ANSWER beside it: a POINTER subject
      *> read by two WHEN arms is held in an intermediate (14.9.13.4 GR3),
      *> and the copy into it was a MOVE, which stores no pointer - so
      *> EVALUATE P WHEN Q ... WHEN P ... took WHEN OTHER (section D).
      *> EXPECTED OUTPUT, derived line by line (P holds ADDRESS OF B):
      *>   A  ADDRESS OF A against B then A: the second arm matches -> A A
      *>   B  P (= ADDRESS OF B) against ADDRESS OF A, then B        -> B B
      *>   C  ADDRESS OF B ALSO TRUE, WHEN P ALSO (A = A)            -> C BOTH
      *>   D  P against Q (ADDRESS OF A), then P itself              -> D P
      *>   E  BYTE-LENGTH(ADDRESS OF A) = 8, LENGTH(ADDRESS OF A) = 8 -> E 8 8
      *>   F  the function receives ADDRESS OF WX BY VALUE (not NULL),
      *>      bases V-B on it (14.9.39.4 GR13) and returns "AT" followed
      *>      by the two characters there - WX's VALUE "QZ"          -> F ATQZ
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB1060F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V-B PIC X(2) BASED.
       LINKAGE SECTION.
       01 L-P USAGE POINTER.
       01 L-R PIC X(4).
       PROCEDURE DIVISION USING BY VALUE L-P RETURNING L-R.
           IF L-P = NULL
               MOVE "NULL" TO L-R
           ELSE
               SET ADDRESS OF V-B TO L-P
               MOVE "AT" TO L-R
               MOVE V-B TO L-R(3:2)
           END-IF.
           GOBACK.
       END FUNCTION PB1060F.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1060M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB1060F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X.
       01 B PIC X.
       01 WX PIC X(2) VALUE "QZ".
       01 P USAGE POINTER.
       01 Q USAGE POINTER.
       01 N1 PIC 9.
       01 N2 PIC 9.
       PROCEDURE DIVISION.
           SET P TO ADDRESS OF B
           SET Q TO ADDRESS OF A
           EVALUATE ADDRESS OF A
             WHEN ADDRESS OF B DISPLAY "A B"
             WHEN ADDRESS OF A DISPLAY "A A"
             WHEN OTHER DISPLAY "A OTHER"
           END-EVALUATE
           EVALUATE P
             WHEN ADDRESS OF A DISPLAY "B A"
             WHEN ADDRESS OF B DISPLAY "B B"
             WHEN OTHER DISPLAY "B OTHER"
           END-EVALUATE
           EVALUATE ADDRESS OF B ALSO TRUE
             WHEN P ALSO ADDRESS OF A = ADDRESS OF A DISPLAY "C BOTH"
             WHEN OTHER DISPLAY "C OTHER"
           END-EVALUATE
           EVALUATE P
             WHEN Q DISPLAY "D Q"
             WHEN P DISPLAY "D P"
             WHEN OTHER DISPLAY "D OTHER"
           END-EVALUATE
           MOVE FUNCTION BYTE-LENGTH(ADDRESS OF A) TO N1
           MOVE FUNCTION LENGTH(ADDRESS OF A) TO N2
           DISPLAY "E " N1 " " N2
           DISPLAY "F " FUNCTION PB1060F(ADDRESS OF WX)
           GOBACK.
       END PROGRAM PB1060M.
*>--- test
*> id: pb1418_function_argument_manner
*> rules: [SR-8.4.3.2.3-8, SR-8.4.3.2.3-13, GR-8.4.3.2.4-5]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB1418 - a user-defined function's arguments cross in
      *> the ISO 8.4.3.2.4 GR5 manner and meet the 14.8.2 conformance
      *> rules that 8.4.3.2.3 SR13 imports.
      *> RULE (8.4.3.2.4 GR5): "a) BY REFERENCE is assumed when the BY
      *> REFERENCE phrase is specified or implied for the corresponding
      *> formal parameter and argument-1 is an identifier that is
      *> permitted as a receiving operand, other than an object
      *> property or object data item. b) BY CONTENT is assumed when
      *> ... argument-1 is a literal, an arithmetic expression, a
      *> boolean expression, an object property, object data item, or
      *> any identifier that is not permitted as a receiving operand."
      *> RULE (13.18.15.3 SR2): "Neither the data item described by the
      *> subject of the entry nor any data item subordinate to the
      *> subject of the entry shall be specified as a receiving data
      *> item." - so a CONSTANT RECORD item crosses BY CONTENT.
      *> RULE (8.4.3.2.3 SR8): "Argument-1 shall be an identifier, a
      *> literal, a boolean expression, or an arithmetic expression."
      *> RULE (15.4): "The evaluation of a function produces a returned
      *> value in a temporary elementary data item."
      *> cite.py --check 8.4.3.2.4 "is an identifier that is permitted
      *>   as a receiving operand, other than an object property or
      *>   object data item" -> OK  8.4.3.2.4 5)  (General rules)
      *> cite.py --check 13.18.15.3 "Neither the data item described by
      *>   the subject of the entry nor any data item subordinate to the
      *>   subject of the entry shall be specified as a receiving data
      *>   item" -> OK  13.18.15.3 2)  (Syntax rules)
      *> cite.py --check 8.4.3.2.3 "Argument-1 shall be an identifier,
      *>   a literal, a boolean expression, or an arithmetic expression"
      *>   -> OK  8.4.3.2.3 8)  (Syntax rules)
      *> cite.py --check 8.3.3.6.4 "in association with a fixed-length
      *>   data item, literal, or intermediate result, the string of
      *>   characters is repeated character by character" -> OK
      *>   8.3.3.6.4 2)  (General rules)
      *> 13.7.3 SR5: "A formal parameter of a function shall not be used as a
      *> receiving operand." (cite.py --check 13.7.3 -> OK 13.7.3 5)), so no
      *> function here stores into its formal. P1418G changes the argument's
      *> storage through the EXTERNAL item WX that the caller describes too,
      *> and returns its formal: only a formal that OCCUPIES the argument's
      *> storage (a BY REFERENCE crossing, 14.2.3 GR8) reads the change.
      *> P1418F returns its formal plus 1; P1418B and P1418U return their
      *> formal unchanged.
      *> DERIVATION of every output line:
      *>  R: WX (41) is a receiving-capable identifier -> BY REFERENCE
      *>     (GR5 a): P1418G adds 1 to WX, which the formal occupies, so it
      *>     returns 42. "R=0042 X=0042".
      *>  C: CX is subordinate to a CONSTANT RECORD, not permitted as a
      *>     receiving operand -> BY CONTENT (GR5 b): the formal holds 5,
      *>     the function returns 5 + 1; the constant keeps 5.
      *>     "C=0006 K=0005".
      *>  E: WX + 1 (= 43) is an arithmetic expression -> BY CONTENT;
      *>     the function returns 44 and WX keeps 42. "E=0044 X=0042".
      *>  B: WB B-AND B"1010" = B"1100" B-AND B"1010" = B"1000", a
      *>     boolean expression -> BY CONTENT into the PIC 1(4) formal,
      *>     moved to the PIC X(4) returning item as its characters
      *>     (Table 16 boolean -> alphanumeric). "B=1000".
      *>  U: FUNCTION UPPER-CASE(WA) is a function-identifier whose
      *>     temporary is alphanumeric "ABCD" (15.4); it crosses BY
      *>     CONTENT with that value. "U=ABCD".
      *>  F: ALL "*" is a figurative constant, a literal (8.3.3.6.3 SR1)
      *>     -> BY CONTENT; "in association with a fixed-length data
      *>     item" it is "repeated character by character" to the item's
      *>     4 character positions (8.3.3.6.4 GR2). "F=****".
      *>  Z: ZERO likewise fills the PIC X(4) formal. "Z=0000".
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P1418F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           COMPUTE L-R = L-X + 1
           GOBACK.
       END FUNCTION P1418F.

       IDENTIFICATION DIVISION.
       FUNCTION-ID. P1418G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WX PIC 9(4) EXTERNAL.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           ADD 1 TO WX
           MOVE L-X TO L-R
           GOBACK.
       END FUNCTION P1418G.

       IDENTIFICATION DIVISION.
       FUNCTION-ID. P1418B.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-B PIC 1(4).
       01 L-S PIC X(4).
       PROCEDURE DIVISION USING L-B RETURNING L-S.
           MOVE L-B TO L-S
           GOBACK.
       END FUNCTION P1418B.

       IDENTIFICATION DIVISION.
       FUNCTION-ID. P1418U.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC X(4).
       01 L-U PIC X(4).
       PROCEDURE DIVISION USING L-A RETURNING L-U.
           MOVE L-A TO L-U
           GOBACK.
       END FUNCTION P1418U.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1418M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION P1418F
           FUNCTION P1418G
           FUNCTION P1418B
           FUNCTION P1418U.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WX PIC 9(4) EXTERNAL.
       01 CR CONSTANT RECORD.
          05 CX PIC 9(4) VALUE 5.
       01 WB PIC 1(4) VALUE B"1100".
       01 WA PIC X(4) VALUE "abcd".
       01 WR PIC 9(4).
       01 WS PIC X(4).
       PROCEDURE DIVISION.
           MOVE 41 TO WX
           COMPUTE WR = FUNCTION P1418G(WX)
           DISPLAY "R=" WR " X=" WX
           COMPUTE WR = FUNCTION P1418F(CX)
           DISPLAY "C=" WR " K=" CX
           COMPUTE WR = FUNCTION P1418F(WX + 1)
           DISPLAY "E=" WR " X=" WX
           MOVE FUNCTION P1418B(WB B-AND B"1010") TO WS
           DISPLAY "B=" WS
           MOVE FUNCTION P1418U(FUNCTION UPPER-CASE(WA)) TO WS
           DISPLAY "U=" WS
           MOVE FUNCTION P1418U(ALL "*") TO WS
           DISPLAY "F=" WS
           MOVE FUNCTION P1418U(ZERO) TO WS
           DISPLAY "Z=" WS
           GOBACK.
       END PROGRAM P1418M.
*>--- test
*> id: pb757-function-omitted-not-optional
*> rules: [SR-8.4.3.2.3-9, GR-14.2.3-3]
*> portable: unverified
*>---
      *> kb/Work PB757 -- ISO 8.4.3.2.3 SR9: "If the word OMITTED is specified, the OPTIONAL phrase shall be
      *> specified for the corresponding formal parameter."  PB757G's formal A carries no OPTIONAL phrase,
      *> so the OMITTED argument is a syntax-rule violation (COBOL2238, the user-defined-function twin of
      *> CALL's COBOL1685 and INVOKE's COBOL2237).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB757G.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(4).
       01 R PIC X.
       PROCEDURE DIVISION USING A RETURNING R.
           MOVE "P" TO R.
           GOBACK.
       END FUNCTION PB757G.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB757N2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB757G.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION PB757G(OMITTED).
           STOP RUN.
       END PROGRAM PB757N2.
*>--- test
*> id: pb757_invoke_omitted
*> rules: [SR-8.4.3.2.3-9, GR-8.4.3.2.4-7, SR-8.8.4.8.3-1, GR-8.8.4.8.4-1, GR-8.8.4.8.4-2, SR-14.9.23.3-18, GR-14.9.23.4-9]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB757 -- the OMITTED argument and the OPTIONAL formal on the METHOD, CALL and FUNCTION arms
      *> of the one omitted-argument model.  ISO 14.9.23.2 prints the INVOKE USING operand as
      *>     [ BY REFERENCE ] { identifier-3 | OMITTED }
      *> (OMITTED underlined; the brace outside the bracket -- 5.2.6.2 / 5.2.6.3), so both
      *> `USING BY REFERENCE OMITTED` and bare `USING OMITTED` are printed spellings.  Before PB757 both
      *> were COBOL0001 and a method's OPTIONAL formal was COBOL0899.
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT.
      *>   14.9.23.4 GR9: "If an OMITTED phrase is specified or a trailing argument is omitted, the
      *>     omitted-argument condition for that parameter shall be true in the invoked method."
      *>     -> TAKE OMITTED (both spellings); TWO ... B OMITTED (trailing B, 14.8.2.1).
      *>   8.8.4.8.4 GR1 c): true "if the argument corresponding to data-name-1 is itself a formal
      *>     parameter for which the omitted-argument condition is true" -> FWD forwards its omitted F
      *>     to a METHOD (INVOKE SELF) and to a PROGRAM (CALL): TAKE OMITTED / SUB OMITTED; SUB2 forwards
      *>     its own omitted program formal to a METHOD: TAKE OMITTED.
      *>   14.2.3 GR8 (BY REFERENCE): a present argument is the caller's storage, so TAKE's MOVE "WXYZ"
      *>     reaches W4 -> W4=WXYZ.
      *>   8.4.3.2.4 GR7: the same condition in a user-defined FUNCTION, for OMITTED and a trailing
      *>     omission -> OP / PO / PO / PP.
      *>   A universal receiver (14.9.23.4 GR7c) carries the same omission -> TAKE OMITTED, B OMITTED.
      *>   kb/Work PB2103 - 12.3.8.3 SR14: PB757S2's definition follows the REPOSITORY paragraph, so the
      *>     program prototype definition ahead of every unit (10.6.2 SR1) supplies GR10 b)'s details.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB757S2 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(4).
       PROCEDURE DIVISION USING OPTIONAL P.
       END PROGRAM PB757S2.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB757F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(4).
       01 B PIC X(4).
       01 R PIC X(2).
       PROCEDURE DIVISION USING OPTIONAL A OPTIONAL B RETURNING R.
           MOVE "PP" TO R.
           IF A IS OMITTED MOVE "O" TO R(1:1) END-IF.
           IF B IS OMITTED MOVE "O" TO R(2:1) END-IF.
           GOBACK.
       END FUNCTION PB757F.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB757M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB757C
           FUNCTION PB757F
           PROGRAM PB757S2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB757C.
       01 U USAGE OBJECT REFERENCE.
       01 W4 PIC X(4) VALUE "ABCD".
       01 N PIC 9(3) VALUE 7.
       01 WG.
          05 WG1 PIC X(2) VALUE "GG".
          05 WG2 PIC 9(2) VALUE 42.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PB757C "NEW" RETURNING O.
           INVOKE O "TAKE" USING BY REFERENCE OMITTED.
           INVOKE O "TAKE" USING OMITTED.
           INVOKE O "TAKE" USING W4.
           DISPLAY "W4=" W4.
           INVOKE O "TWO" USING N.
           INVOKE O "TWO" USING N W4.
           INVOKE O "FWD" USING OMITTED.
           INVOKE O "FWD" USING W4.
           INVOKE O "GRP" USING OMITTED.
           INVOKE O "GRP" USING WG.
           SET U TO O.
           INVOKE U "TAKE" USING OMITTED.
           INVOKE U "TWO" USING N.
           CALL "PB757S2" AS PB757S2 USING OMITTED.
           CALL "PB757S2" USING W4.
           DISPLAY "F(OMITTED W4)=" FUNCTION PB757F(OMITTED W4).
           DISPLAY "F(W4 OMITTED)=" FUNCTION PB757F(W4 OMITTED).
           DISPLAY "F(W4)=" FUNCTION PB757F(W4).
           DISPLAY "F(W4 W4)=" FUNCTION PB757F(W4 W4).
           STOP RUN.
       END PROGRAM PB757M.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB757S1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(4).
       PROCEDURE DIVISION USING OPTIONAL P.
           IF P IS OMITTED
               DISPLAY "SUB OMITTED"
           ELSE
               DISPLAY "SUB GIVEN " P
           END-IF.
           GOBACK.
       END PROGRAM PB757S1.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB757S2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB757C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O2 USAGE OBJECT REFERENCE PB757C.
       LINKAGE SECTION.
       01 P PIC X(4).
       PROCEDURE DIVISION USING OPTIONAL P.
           INVOKE PB757C "NEW" RETURNING O2.
           DISPLAY "SUB2 FORWARDS".
           INVOKE O2 "TAKE" USING P.
           GOBACK.
       END PROGRAM PB757S2.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB757C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.

       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-U PIC X(4).
       PROCEDURE DIVISION USING OPTIONAL LK-U.
           IF LK-U IS OMITTED
               DISPLAY "TAKE OMITTED"
           ELSE
               DISPLAY "TAKE GIVEN " LK-U
               MOVE "WXYZ" TO LK-U
           END-IF.
       END METHOD TAKE.

       METHOD-ID. TWO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9(3).
       01 B PIC X(4).
       PROCEDURE DIVISION USING A OPTIONAL B.
           IF B IS NOT OMITTED
               DISPLAY "TWO A=" A " B=" B
           ELSE
               DISPLAY "TWO A=" A " B OMITTED"
           END-IF.
       END METHOD TWO.

       METHOD-ID. FWD.
       DATA DIVISION.
       LINKAGE SECTION.
       01 F PIC X(4).
       PROCEDURE DIVISION USING OPTIONAL F.
           INVOKE SELF "TAKE" USING F.
           CALL "PB757S1" USING F.
       END METHOD FWD.

       METHOD-ID. GRP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 G1 PIC X(2).
          05 G2 PIC 9(2).
       PROCEDURE DIVISION USING OPTIONAL G.
           IF G IS OMITTED
               DISPLAY "GRP OMITTED"
           ELSE
               DISPLAY "GRP GIVEN " G1 " " G2
           END-IF.
       END METHOD GRP.
       END OBJECT.
       END CLASS PB757C.
