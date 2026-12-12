      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1544_literal_alias_arguments
      *> rules: [SR-8.3.3.6.3-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1544G1.
      *> A word that stands for a literal is literal-2 of the
      *> program-prototype CALL (ISO 14.9.4.2 Format 2), never
      *> identifier-2 (kb/Work PB1544):
      *>   a constant-name - 13.10.4 GR1: "the effect of specifying
      *>   constant-name-1 in other than this entry is as if
      *>   literal-1 ... were written where constant-name-1 is
      *>   written";
      *>   a symbolic-character - 12.3.7.4 GR11 a): "Symbolic-
      *>   character-1 defines a figurative constant", and 8.3.3.6.3
      *>   SR1: "A figurative constant may be used whenever 'literal'
      *>   appears in a format".
      *> Literal-2 never meets 14.9.4.3 SR3, so a keyword-less one is
      *> passed BY CONTENT (14.9.4.4 GR9 a) 2.).
      *>
      *> C1  BY CONTENT KT   the literal "Q" moved to P PIC X(3):
      *>                     [Q  ]
      *> C2  BY CONTENT SA   SA IS 66, the 66th character of the
      *>                     native set, "A"; a figurative constant
      *>                     moved to a fixed-length item is repeated
      *>                     to its size (8.3.3.6.4 GR2, and GR10:
      *>                     "one or more of the character"): [AAA]
      *> C3  USING SA        the same argument, BY CONTENT by GR9:
      *>                     [AAA]
      *> F1  FUNCTION ORD(SA)          66
      *> I1  INSPECT ... FOR ALL SA    "BANANA" holds three "A": 03
      *> V1  INVOKE ... USING SA       literal-2 of INVOKE (14.9.23.2),
      *>                               BY CONTENT (14.9.23.4 GR6 a) 2.),
      *>                               filled to LX PIC X(3): [AAA]
      *> V2  INVOKE ... BY CONTENT KT  [Q  ]
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SA IS 66.
       REPOSITORY.
           CLASS PB1544K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 KT CONSTANT AS "Q".
       01 X PIC X(6) VALUE "BANANA".
       01 N PIC 99 VALUE 0.
       01 R PIC 999.
       01 O USAGE OBJECT REFERENCE PB1544K.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1544K "NEW" RETURNING O.
           DISPLAY "V1" WITH NO ADVANCING.
           INVOKE O "TAKEX" USING SA.
           DISPLAY "V2" WITH NO ADVANCING.
           INVOKE O "TAKEX" USING BY CONTENT KT.
           DISPLAY "C1" WITH NO ADVANCING.
           CALL "PB1544S" AS NESTED USING BY CONTENT KT.
           DISPLAY "C2" WITH NO ADVANCING.
           CALL "PB1544S" AS NESTED USING BY CONTENT SA.
           DISPLAY "C3" WITH NO ADVANCING.
           CALL "PB1544S" AS NESTED USING SA.
           MOVE FUNCTION ORD(SA) TO R.
           DISPLAY "F1 " R.
           INSPECT X TALLYING N FOR ALL SA.
           DISPLAY "I1 " N.
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1544S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(3).
       PROCEDURE DIVISION USING P.
       S0.
           DISPLAY " [" P "]".
           GOBACK.
       END PROGRAM PB1544S.
       END PROGRAM PB1544G1.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1544K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKEX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC X(3).
       PROCEDURE DIVISION USING LX.
           DISPLAY " [" LX "]".
       END METHOD TAKEX.
       END OBJECT.
       END CLASS PB1544K.
      *>--- test
      *> id: pb3830-compute-all-zero-numeric
      *> rules: [SR-8.3.3.6.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB3830, branch review R2-1 sibling sweep. ISO 8.3.3.6.3
      *> SR1 a): "If the literal is restricted to a numeric literal, the only
      *> figurative constant permitted is ZERO (ZEROS, ZEROES) without the
      *> ALL phrase" (cite.py --check 8.3.3.6.3 -> OK). The right side of
      *> COMPUTE X, X numeric, is an arithmetic expression (8.8.1.1), so ALL
      *> ZERO there is barred from 2002 (VCR Table 7 row 7.28, kb/Work
      *> PB1415) exactly as in ADD ALL ZERO TO X; at 85 the ALL is redundant
      *> (conformance pb1415_all_zero_numeric_85). Before the fix the COMPUTE
      *> re-route built a bare zero and compiled this clean at 2023, while
      *> ADD ALL ZERO TO X was refused COBOL0902.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3830N8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X    PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE X = ALL ZERO
           DISPLAY "X=" X
           STOP RUN.
      *>--- test
      *> id: pb3846-all-zero-in-expression
      *> rules: [SR-8.3.3.6.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB3846. ISO 8.3.3.6.3 SR1 a): "If the literal is
      *> restricted to a numeric literal, the only figurative constant
      *> permitted is ZERO (ZEROS, ZEROES) without the ALL phrase"
      *> (cite.py --check 8.3.3.6.3 -> OK). An operand of an arithmetic
      *> expression is such a position (8.8.1.1), so ALL ZERO beside an
      *> operator is barred from 2002 (VCR Table 7 row 7.28, kb/Work
      *> PB1415) exactly as in ADD ALL ZERO TO X; at 85 it is accepted
      *> (pb3846_all_zero_in_expression_85). Before the fix this was a
      *> bare COBOL0001 at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3846N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X    PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE X = 1 + ALL ZERO
           DISPLAY "X=" X
           STOP RUN.
      *>--- test
      *> id: pb3846-value-list-all-zero-signed
      *> rules: [SR-8.3.3.6.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB3846. ISO 8.3.3.6.3 SR1 a): "If the literal is
      *> restricted to a numeric literal, the only figurative constant
      *> permitted is ZERO (ZEROS, ZEROES) without the ALL phrase"
      *> (cite.py --check 8.3.3.6.3 -> OK), and 13.18.63.3 SR2 restricts
      *> each literal of a numeric subject's VALUE clause to a numeric
      *> literal. Here a signed literal follows ALL ZERO in the level-88
      *> list, so the ZERO reaches the VALUE clause as the arithmetic
      *> zero the token rewriter marks; it is still the figurative ALL
      *> ZERO and is barred from 2002 as VALUE ALL ZERO is (kb/Work PB1415,
      *> pb1415-value-all-zero-numeric). Accepted at 85 by
      *> pb3846_all_zero_in_expression_85. Before the fix it parsed only
      *> after PB3846's grammar arm, and then failed in the C# backend
      *> (CS0103 'ALL0L').
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3846V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V    PIC S9 VALUE 0.
          88 C VALUE ALL ZERO -5.
       PROCEDURE DIVISION.
       MAIN-P.
           IF C
               DISPLAY "C TRUE"
           END-IF
           STOP RUN.
      *>--- test
      *> id: pb5342-send-advancing-all-zero
      *> rules: [SR-8.3.3.6.3-1]
      *> portable: unverified
      *>---
      *> ALL ZERO AS SEND ... ADVANCING integer-1 (kb/Work PB5342).
      *> §2023:8.3.3.6.3 SR1a (2002: 8.3.1.2.5.2 SR1 a): "If the literal
      *> is restricted to a numeric literal, the only figurative constant
      *> permitted is ZERO (ZEROS, ZEROES) without the ALL phrase."
      *> Integer-1 of ISO/IEC 1989:2002 A.2.6.1 is such a literal, and
      *> A.2.6.2 SR6 lets it be zero. Edge DERIVED at 2002 (VCR Table 7
      *> row 7.28): at 85 the word ALL is redundant, and the 85 twin is
      *> XIV.3.6@1985-SEND-STATEMENT/pb5289_send_integer_operands_85.
      *> Refused at 2002, COBOL0902; from 2014 the whole facility is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5342A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG PIC X(10) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           STATUS KEY IS OUT-ST
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       P-PARA.
           SEND OUT-CD FROM MSG WITH EMI
               BEFORE ADVANCING ALL ZERO LINES.
           STOP RUN.
      *>--- test
      *> id: pb1415_all_zero_numeric_85
      *> rules: [SR-8.3.3.6.3-1, 1985-SR-IV.4.2.2.2.3-p4]
      *> accept: [85]
      *>---
      *> ALL ZERO WHERE THE LITERAL IS NUMERIC-RESTRICTED, AT COBOL-85 (kb/Work PB1415).
      *> ISO/IEC 1989:2023 §2023:8.3.3.6.3 SR1a admits ZERO in a numeric-restricted
      *> position only "without the ALL phrase"; the edge is DERIVED at 2002 (VCR Table 7
      *> row 7.28), and at 85 the word ALL before a figurative word is redundant: CCVS-85
      *> writes VALUE ALL ZEROS on PIC 999 (NC201A). So each ALL ZERO below IS the
      *> figurative ZERO (§2023:8.3.3.6.4 GR4, the numeric value 0):
      *>   V6 PIC 9(3) VALUE ALL ZEROES      -> 0
      *>   V7 packed VALUE ALL ZEROS          -> V7 ZERO
      *>   88 C4 VALUE ALL ZERO over V4 = 0   -> C4 TRUE
      *>   ADD ALL ZERO TO N (N = 5)          -> 5
      *>   IF ALL ZEROS IS POSITIVE (0 > 0)   -> NOT POS
      *>   COMPUTE N = ALL ZERO (N = 5)       -> 0 (kb/Work PB3830 R2-1:
      *>     the COMPUTE re-route reads its operand through the same gate)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1415AZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V6 PIC 9(3) VALUE ALL ZEROES.
       01 V7 PIC S9(3)V9 PACKED-DECIMAL VALUE ALL ZEROS.
       01 V4 PIC 9 VALUE 0.
          88 C4 VALUE ALL ZERO.
       01 N PIC 9(3) VALUE 5.
       01  V6-E PIC ZZ9.
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           MOVE V6 TO V6-E
           DISPLAY V6-E
           IF V7 = ZERO
               DISPLAY "V7 ZERO"
           ELSE
               DISPLAY "V7 NONZERO"
           END-IF
           IF C4
               DISPLAY "C4 TRUE"
           ELSE
               DISPLAY "C4 FALSE"
           END-IF
           ADD ALL ZERO TO N
           MOVE N TO N-E
           DISPLAY N-E
           IF ALL ZEROS IS POSITIVE
               DISPLAY "POS"
           ELSE
               DISPLAY "NOT POS"
           END-IF
           COMPUTE N = ALL ZERO
           MOVE N TO N-E
           DISPLAY N-E
           EXIT PROGRAM.
       END PROGRAM PB1415AZ.
      *>--- test
      *> id: pb3846_all_zero_in_expression_85
      *> rules: [SR-8.3.3.6.3-1, 1985-SR-IV.4.2.2.2.3-p4]
      *> accept: [85]
      *>---
      *> ALL ZERO AS AN OPERAND INSIDE AN ARITHMETIC EXPRESSION, AT 85
      *> (kb/Work PB3846). ISO 8.8.1.1: "An arithmetic expression may be
      *> ... the figurative constant ZERO (ZEROS, ZEROES)", and 8.3.3.6.2
      *> Format 1 prints that constant with ALL as an optional word.
      *> 8.3.3.6.3 SR1 a) bars "ZERO ... without the ALL phrase" where a
      *> literal is numeric-restricted, an edge DERIVED at 2002 (VCR Table
      *> 7 row 7.28, kb/Work PB1415): at 85 the ALL is redundant and each
      *> ALL ZERO below is the numeric value 0 (8.3.3.6.4 GR4). The 2002
      *> refusal is pb3846-all-zero-in-expression. Before the fix every
      *> leg but the last was a bare COBOL0001 (the operator's neighbour
      *> was the ALL, so the ZERO was not read as arithmetic); the last
      *> parsed and failed in the C# backend. Each leg fails if the
      *> operand is not 0 or its position is lost:
      *>   1 + ALL ZERO            -> 1  (right operand)
      *>   ALL ZEROS + 2           -> 2  (left operand)
      *>   (ALL ZEROES) + 3        -> 3  (parenthesised, left)
      *>   4 - (ALL ZERO)          -> 4  (parenthesised, right)
      *>   - ALL ZERO              -> 0  (unary minus)
      *>   2 ** ALL ZERO           -> 1  (exponent: 2 ** 0 = 1)
      *>   3 * ALL ZERO + 6        -> 6  (product, then sum)
      *>   IF X + ALL ZERO = 6     -> EQ    (a relation's operand)
      *>   T(ALL ZERO + 2:2)       -> BC    (a ref-mod position, ABCD)
      *>   88 C VALUE ALL ZERO -5  -> C TRUE over V = 0 (a VALUE list,
      *>     where the next signed literal made the ZERO arithmetic)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3846A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X    PIC 9(4) VALUE 7.
       01 T    PIC X(4) VALUE "ABCD".
       01 V    PIC S9 VALUE 0.
          88 C VALUE ALL ZERO -5.
       01  X-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE X = 1 + ALL ZERO
           MOVE X TO X-E
           DISPLAY X-E
           COMPUTE X = ALL ZEROS + 2
           MOVE X TO X-E
           DISPLAY X-E
           COMPUTE X = (ALL ZEROES) + 3
           MOVE X TO X-E
           DISPLAY X-E
           COMPUTE X = 4 - (ALL ZERO)
           MOVE X TO X-E
           DISPLAY X-E
           COMPUTE X = - ALL ZERO
           MOVE X TO X-E
           DISPLAY X-E
           COMPUTE X = 2 ** ALL ZERO
           MOVE X TO X-E
           DISPLAY X-E
           COMPUTE X = 3 * ALL ZERO + 6
           MOVE X TO X-E
           DISPLAY X-E
           IF X + ALL ZERO = 6
               DISPLAY "EQ"
           ELSE
               DISPLAY "NE"
           END-IF
           DISPLAY T(ALL ZERO + 2:2)
           IF C
               DISPLAY "C TRUE"
           ELSE
               DISPLAY "C FALSE"
           END-IF
           EXIT PROGRAM.
       END PROGRAM PB3846A.
