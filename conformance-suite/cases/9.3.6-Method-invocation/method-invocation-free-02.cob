*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1063-restricted-pointer-by-content
*> rules: [GR-9.3.6-L3.4]
*> portable: unverified
*>---
      *> kb/Work PB1063 -- ISO 14.8.2.3.3 2): "If the formal parameter is
      *> of class pointer or an object reference described without the
      *> ACTIVE-CLASS phrase, the conformance rules shall be the same as
      *> if a SET statement were performed" with the argument as the
      *> sending operand. DP is a data-pointer restricted to REC-T
      *> (13.18.60.4 GR23) and LP is unrestricted; 14.9.39.3 SR19 refuses
      *> storing a restricted data-pointer into a receiver not restricted
      *> to the same type, so the INVOKE BY CONTENT is COBOL0828. (The
      *> BY REFERENCE twin was already refused by 14.8.2.3.2; before the
      *> fix this BY CONTENT form compiled and printed IN-M.)
       IDENTIFICATION DIVISION.
       CLASS-ID. N1063K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP USAGE POINTER.
       PROCEDURE DIVISION USING BY REFERENCE LP.
           DISPLAY "IN-M"
           GOBACK.
       END METHOD M.
       END OBJECT.
       END CLASS N1063K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1063M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS N1063K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-T IS TYPEDEF STRONG.
          05 A PIC X(2).
       01 DPT IS TYPEDEF USAGE POINTER TO REC-T.
       01 W TYPE REC-T.
       01 DP TYPE DPT.
       01 O USAGE OBJECT REFERENCE N1063K.
       PROCEDURE DIVISION.
           SET DP TO ADDRESS OF W
           INVOKE N1063K "NEW" RETURNING O
           INVOKE O "M" USING BY CONTENT DP
           STOP RUN.
       END PROGRAM N1063M.
*>--- test
*> id: pb1063-restricted-pointer-call-by-content
*> rules: [GR-9.3.6-L3.4]
*> portable: unverified
*>---
      *> kb/Work PB1063 -- the CALL lane of the same rule. ISO 14.8.2.3.3
      *> 2) makes a BY CONTENT argument into a pointer formal "the same as
      *> if a SET statement were performed" (14.9.4.3 SR25 imports it into
      *> a CALL ... AS NESTED). DP is restricted to REC-T and LP is not:
      *> 14.9.39.3 SR19 refuses the SET, so the CALL is COBOL1688.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1063C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-T IS TYPEDEF STRONG.
          05 A PIC X(2).
       01 DPT IS TYPEDEF USAGE POINTER TO REC-T.
       01 W TYPE REC-T.
       01 DP TYPE DPT.
       PROCEDURE DIVISION.
           SET DP TO ADDRESS OF W
           CALL "N1063S" AS NESTED USING BY CONTENT DP
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1063S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP USAGE POINTER.
       PROCEDURE DIVISION USING LP.
           DISPLAY "IN-S"
           GOBACK.
       END PROGRAM N1063S.
       END PROGRAM N1063C.
*>--- test
*> id: pb1063_restricted_pointer_by_content
*> rules: [GR-9.3.6-L3.4]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB1063 -- ISO 14.8.2.3.3 2): "If the formal parameter is
      *> of class pointer or an object reference described without the
      *> ACTIVE-CLASS phrase, the conformance rules shall be the same as
      *> if a SET statement were performed" in the activating runtime
      *> element, the argument SENDING and the formal RECEIVING.
      *> (1) DP, a data-pointer restricted to REC-T, BY CONTENT into LP,
      *>     restricted to an equivalent REC-T (8.5.3.1): 14.9.39.3 SR19
      *>     "identifier-6 shall be the predefined address NULL or shall
      *>     reference a data-pointer restricted to the same type" holds,
      *>     so MR reads the record through LP: MR:OK.
      *> (2) NULL BY CONTENT into LP: SR19's own words admit it: MR:NULL.
      *> (3) PR, a program-pointer restricted to P1063T, BY CONTENT into
      *>     the UNRESTRICTED program-pointer LQ: SR22 conditions only a
      *>     RESTRICTED receiver ("If identifier-7 references a restricted
      *>     program-pointer ..."), and SR21 asks only the category, so
      *>     the SET is valid and MQ runs: MQ:SET.
      *> OO and restricted pointers are COBOL 2002 introductions.
      *> kb/Work PB989 - ISO 12.3.8.4 GR10 a): the details come from a program definition specified PREVIOUSLY in the
      *> compilation group; a definition that follows the REPOSITORY entry is not one. The callee below is therefore
      *> given a program prototype definition (11.10.2 Format 2) ahead of every other unit (10.6.2 SR1), which
      *> supplies the details under GR10 b) - the same signature as the definition (10.6.2 SR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1063T IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM P1063T.
       IDENTIFICATION DIVISION.
       CLASS-ID. P1063K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-T IS TYPEDEF STRONG.
          05 A PIC X(2).
       01 DPT IS TYPEDEF USAGE POINTER TO REC-T.
       PROCEDURE DIVISION.
       METHOD-ID. MR.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 LR TYPE REC-T BASED.
       LINKAGE SECTION.
       01 LP TYPE DPT.
       PROCEDURE DIVISION USING BY REFERENCE LP.
           IF LP = NULL
               DISPLAY "MR:NULL"
           ELSE
               SET ADDRESS OF LR TO LP
               DISPLAY "MR:" A OF LR
           END-IF
           GOBACK.
       END METHOD MR.
       METHOD-ID. MQ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LQ USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION USING BY REFERENCE LQ.
           IF LQ = NULL
               DISPLAY "MQ:NULL"
           ELSE
               DISPLAY "MQ:SET"
           END-IF
           GOBACK.
       END METHOD MQ.
       END OBJECT.
       END CLASS P1063K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1063M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P1063K
           PROGRAM P1063T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-T IS TYPEDEF STRONG.
          05 A PIC X(2).
       01 DPT IS TYPEDEF USAGE POINTER TO REC-T.
       01 PPT IS TYPEDEF USAGE PROGRAM-POINTER TO P1063T.
       01 W TYPE REC-T.
       01 DP TYPE DPT.
       01 PR TYPE PPT.
       01 O USAGE OBJECT REFERENCE P1063K.
       PROCEDURE DIVISION.
           MOVE "OK" TO A OF W
           SET DP TO ADDRESS OF W
           SET PR TO ADDRESS OF PROGRAM P1063T
           INVOKE P1063K "NEW" RETURNING O
           INVOKE O "MR" USING BY CONTENT DP
           INVOKE O "MR" USING BY CONTENT NULL
           INVOKE O "MQ" USING BY CONTENT PR
           STOP RUN.
       END PROGRAM P1063M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1063T.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
           GOBACK.
       END PROGRAM P1063T.
*>--- test
*> id: pb1114_invoke_content_float_formal
*> rules: [GR-9.3.6-L3.4, GR-14.8.2.3.3-L2.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1114 (the INVOKE channel of the CALL lane's defect) - ISO 14.8.2.3.3 2) a): "If the formal
      *> parameter is numeric, the conformance rules are the same as for a COMPUTE statement with the argument
      *> as the sending operand and the corresponding formal parameter as the receiving operand." A method is one
      *> of rule 2's activated elements, and a FLOATING-POINT formal is numeric, so a BY CONTENT identifier,
      *> literal-2 or arithmetic expression of ANY numeric description is moved into it by 14.2.3 GR9's "a COMPUTE
      *> statement without the ROUNDED phrase". Before the fix every such INVOKE was refused at bind ("a float
      *> formal takes the identical float usage - a documented marshalling residue, not ISO 14.8.2.3.3").
      *> EXPECTED VALUES, DERIVED - all exact in binary, so the COMPUTE is exact:
      *>  FIXED  A PIC 9(3)V99 = 12.5 into FLOAT-LONG          => W = +012.50
      *>  NEG    N PIC S9(3)V99 = -7.25 into FLOAT-LONG         => W = -007.25
      *>  LIT    the numeric literal 3.75                       => W = +003.75
      *>  EXPR   the expression A + 1 (13.5)                    => W = +013.50
      *>  SHORT  FS FLOAT-SHORT 0.5 into a FLOAT-LONG formal    => W = +000.50
      *>  LONG   FL FLOAT-LONG 1.5 into a FLOAT-SHORT formal    => W = +001.50
      *>  TRUNC  T PIC 9V9 = 0.1 into FLOAT-SHORT: 0.1 is not a binary32 value; 14.7.4.3 rule 10 (implied
      *>         TRUNCATION, no ROUNDED) lands the nearest value nearer to zero, which is BELOW 0.1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1114OO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CFLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CFLT.
       01 A PIC 9(3)V99 VALUE 12.5.
       01 N PIC S9(3)V99 VALUE -7.25.
       01 T PIC 9V9 VALUE 0.1.
       01 FL USAGE FLOAT-LONG VALUE 1.5.
       01 FS USAGE FLOAT-SHORT VALUE 0.5.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CFLT "NEW" RETURNING O.
           INVOKE O "TAKE-LONG" USING BY CONTENT A.
           INVOKE O "TAKE-LONG" USING BY CONTENT N.
           INVOKE O "TAKE-LONG" USING BY CONTENT 3.75.
           INVOKE O "TAKE-LONG" USING BY CONTENT A + 1.
           INVOKE O "TAKE-LONG" USING BY CONTENT FS.
           INVOKE O "TAKE-SHORT" USING BY CONTENT FL.
           INVOKE O "TAKE-TRUNC" USING BY CONTENT T.
           GOBACK.
       END PROGRAM PB1114OO.

       IDENTIFICATION DIVISION.
       CLASS-ID. CFLT INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKE-LONG.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 W PIC S9(3)V99.
       01 R PIC +999.99.
       LINKAGE SECTION.
       01 LK USAGE FLOAT-LONG.
       PROCEDURE DIVISION USING LK.
       MAIN.
           COMPUTE W = LK.
           MOVE W TO R.
           DISPLAY "L=" R.
       END METHOD TAKE-LONG.

       METHOD-ID. TAKE-SHORT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 W PIC S9(3)V99.
       01 R PIC +999.99.
       LINKAGE SECTION.
       01 LK USAGE FLOAT-SHORT.
       PROCEDURE DIVISION USING LK.
       MAIN.
           COMPUTE W = LK.
           MOVE W TO R.
           DISPLAY "S=" R.
       END METHOD TAKE-SHORT.

       METHOD-ID. TAKE-TRUNC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK USAGE FLOAT-SHORT.
       PROCEDURE DIVISION USING LK.
       MAIN.
           IF LK < 0.1
               DISPLAY "T=BELOW"
           ELSE
               DISPLAY "T=NOT-BELOW"
           END-IF.
       END METHOD TAKE-TRUNC.
       END OBJECT.
       END CLASS CFLT.
*>--- test
*> id: pb1113_content_compute_move_regime
*> rules: [GR-9.3.6-L3.4, GR-14.8.2.3.3-L2.2, GR-14.9.23.4-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1113 - ISO 14.8.2.3.3 2): for a NESTED program and
      *> for a method, a BY CONTENT argument conforms by the rule its
      *> FORMAL selects - a) numeric: "the same as for a COMPUTE
      *> statement"; d) otherwise: "the same as for a MOVE statement with
      *> the argument as the sending operand". A literal or an expression
      *> is DESCRIBED as the sender it is and asked that question, on the
      *> CALL ... AS NESTED lane and the typed INVOKE lane alike (one
      *> verdict, ParameterConformance.ContentConformanceReason, which
      *> asks ArgumentConformance.CallArgumentViolation). Before the fix the
      *> literal/boolean lanes carried hand lists and refused every pair
      *> below except B"1" -> N(4) on CALL.
      *> EXPECTED VALUES, DERIVED (14.9.25.3 Table 16; 14.9.25.4 GR4/GR6):
      *>  E1  123 into PIC ZZ9.99: Numeric-integer -> numeric-edited Yes,
      *>      edited into the mask                         => [123.00]
      *>  E2  12.5 into PIC ZZ9.99: Numeric-noninteger -> numeric-edited
      *>      Yes                                          => [ 12.50]
      *>  N1  12 into PIC N(4): Numeric-integer -> national Yes, national
      *>      space fill                                   => [12  ]
      *>  N2  B"1" into PIC N(4): Boolean -> national Yes   => [1   ]
      *>  N3  B1 B-AND B2 (1100 AND 1010) into PIC N(4)    => [1000]
      *>  X1  -5 into PIC X(4): Numeric-integer -> alphanumeric Yes, and
      *>      GR6 "the operational sign is not moved"      => [5   ]
      *>  G1  B"10" into a 4-character alphanumeric group: a group move
      *>      (GR4), the characters space-filled            => [10  ]
      *>  G2  -12 into the same group: a group move (14.9.25.4 4)), and
      *>      a numeric literal has no internal representation for it
      *>      to preserve, so CONFORMANCE.md D-B4 (kb/Work PB3570, owner
      *>      2026-10-23: GnuCOBOL's choice for this latitude) sends its
      *>      digits only, the sign dropped as GR6 a) drops it for an
      *>      elementary PIC X receiver (X1); PB1113's sign-keeping
      *>      determination is superseded                 => [12  ]
      *>  A1  N3 PIC 9(3) = 123 into PIC N ANY LENGTH: rule 2c makes the
      *>      length match, rule 2d's Table 16 says integer -> national
      *>      Yes                                           => [123]
      *> Each line is printed by the CALL lane (C:) and then the INVOKE
      *> lane (I:).
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1113K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS BASE CLASS PB1113K.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. ME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC ZZ9.99.
       PROCEDURE DIVISION USING L.
           DISPLAY "I:E=[" L "]"
           GOBACK.
       END METHOD ME.
       IDENTIFICATION DIVISION.
       METHOD-ID. MN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC N(4).
       PROCEDURE DIVISION USING L.
           DISPLAY "I:N=[" L "]"
           GOBACK.
       END METHOD MN.
       IDENTIFICATION DIVISION.
       METHOD-ID. MX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
           DISPLAY "I:X=[" L "]"
           GOBACK.
       END METHOD MX.
       IDENTIFICATION DIVISION.
       METHOD-ID. MG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 L1 PIC X(4).
       PROCEDURE DIVISION USING L.
           DISPLAY "I:G=[" L "]"
           GOBACK.
       END METHOD MG.
       IDENTIFICATION DIVISION.
       METHOD-ID. MA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC N ANY LENGTH.
       PROCEDURE DIVISION USING L.
           DISPLAY "I:A=[" L "]"
           GOBACK.
       END METHOD MA.
       END OBJECT.
       END CLASS PB1113K.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1113R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS PB1113K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB1113K.
       01 N3 PIC 9(3) VALUE 123.
       01 B1 PIC 1(4) VALUE B"1100".
       01 B2 PIC 1(4) VALUE B"1010".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1113K "NEW" RETURNING O
           CALL "PB1113E" AS NESTED USING BY CONTENT 123
           INVOKE O "ME" USING BY CONTENT 123
           CALL "PB1113E" AS NESTED USING BY CONTENT 12.5
           INVOKE O "ME" USING BY CONTENT 12.5
           CALL "PB1113N" AS NESTED USING BY CONTENT 12
           INVOKE O "MN" USING BY CONTENT 12
           CALL "PB1113N" AS NESTED USING BY CONTENT B"1"
           INVOKE O "MN" USING BY CONTENT B"1"
           CALL "PB1113N" AS NESTED USING BY CONTENT B1 B-AND B2
           INVOKE O "MN" USING BY CONTENT B1 B-AND B2
           CALL "PB1113X" AS NESTED USING BY CONTENT -5
           INVOKE O "MX" USING BY CONTENT -5
           CALL "PB1113G" AS NESTED USING BY CONTENT B"10"
           INVOKE O "MG" USING BY CONTENT B"10"
           CALL "PB1113G" AS NESTED USING BY CONTENT -12
           INVOKE O "MG" USING BY CONTENT -12
           CALL "PB1113A" AS NESTED USING BY CONTENT N3
           INVOKE O "MA" USING BY CONTENT N3
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1113E.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC ZZ9.99.
       PROCEDURE DIVISION USING L.
           DISPLAY "C:E=[" L "]"
           GOBACK.
       END PROGRAM PB1113E.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1113N.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC N(4).
       PROCEDURE DIVISION USING L.
           DISPLAY "C:N=[" L "]"
           GOBACK.
       END PROGRAM PB1113N.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1113X.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
           DISPLAY "C:X=[" L "]"
           GOBACK.
       END PROGRAM PB1113X.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1113G.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 L1 PIC X(4).
       PROCEDURE DIVISION USING L.
           DISPLAY "C:G=[" L "]"
           GOBACK.
       END PROGRAM PB1113G.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1113A.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC N ANY LENGTH.
       PROCEDURE DIVISION USING L.
           DISPLAY "C:A=[" L "]"
           GOBACK.
       END PROGRAM PB1113A.
       END PROGRAM PB1113R.
*>--- test
*> id: pb1165_active_class_returning_subclass
*> rules: [GR-9.3.6-L3.6, GR-14.8.3.3-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1165 -- an ACTIVE-CLASS returning item of an INHERITED
      *> method, invoked through the SUBCLASS, delivers into a receiver
      *> typed as that subclass.
      *> ISO 14.8.3.3 rule 2): with an ACTIVE-CLASS returning item the
      *> conformance rules are those of a SET in the ACTIVATING element
      *> whose sending operand is described by the INVOCATION:
      *>   b) 1. "If the activated method is invoked with an
      *>         object-class-name, the sending object reference is
      *>         described with that same object-class-name and an ONLY
      *>         phrase."
      *>   b) 4. "If the activated method is invoked with any other object
      *>         reference, the sending operand has the same description
      *>         as that object reference."
      *>   and "the presence or absence of the FACTORY phrase is the same
      *>   as in the returning item of the activated element" (absent).
      *> ISO 14.9.39.3 SR12 a) then admits each sender:
      *>   1  INVOKE P1165SB "MK" RETURNING OS -- b) 1.: sender P1165SB
      *>      ONLY into OS (P1165SB, no ONLY): a) 2., the same class.
      *>   2  INVOKE P1165SB "MK" RETURNING OO -- b) 1.: sender P1165SB
      *>      ONLY into OO (P1165SB ONLY): a) 1., the same class, both ONLY.
      *>   3  INVOKE OS "MA" RETURNING OS2 -- b) 4.: sender described
      *>      P1165SB (OS's own description) into OS2 (P1165SB): a) 2.
      *> The declaring class is P1165BA, so reading the ACTIVE-CLASS sender
      *> as "the class containing it" (P1165BA) would refuse all three
      *> under SR12 b) 2. -- the refusal this note recorded.
      *> DERIVATION of the output: MK is a FACTORY method; invoked on
      *> P1165SB, its SELF is P1165SB's factory object, so INVOKE SELF
      *> "NEW" creates and returns a P1165SB object (16.2.1.2 GR1) and
      *> lines 1 and 2 hold one; MA returns SELF, the P1165SB object OS
      *> holds. WHO is overridden in P1165SB, so each line prints DERIVED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1165AC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P1165SB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OS  USAGE OBJECT REFERENCE P1165SB.
       01 OO  USAGE OBJECT REFERENCE P1165SB ONLY.
       01 OS2 USAGE OBJECT REFERENCE P1165SB.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE P1165SB "MK" RETURNING OS.
           DISPLAY "1=" WITH NO ADVANCING.
           INVOKE OS "WHO".
           INVOKE P1165SB "MK" RETURNING OO.
           DISPLAY "2=" WITH NO ADVANCING.
           INVOKE OO "WHO".
           INVOKE OS "MA" RETURNING OS2.
           DISPLAY "3=" WITH NO ADVANCING.
           INVOKE OS2 "WHO".
           GOBACK.
       END PROGRAM PB1165AC.

       IDENTIFICATION DIVISION.
       CLASS-ID. P1165BA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. MK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING LA.
       MAIN.
           INVOKE SELF "NEW" RETURNING LA.
       END METHOD MK.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA2 USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING LA2.
       MAIN.
           SET LA2 TO SELF.
       END METHOD MA.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "BASE".
       END METHOD WHO.
       END OBJECT.
       END CLASS P1165BA.

       IDENTIFICATION DIVISION.
       CLASS-ID. P1165SB INHERITS FROM P1165BA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P1165BA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WHO OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DERIVED".
       END METHOD WHO.
       END OBJECT.
       END CLASS P1165SB.
*>--- test
*> id: w59-invoke-returning-narrower-receiver
*> rules: [GR-9.3.6-L3.7]
*> portable: unverified
*>---
      *> ISO §2023:9.3.6 match rule 7, first sentence (kb/Work R43 / PB1519, the LIVE half of GR-9.3.6-L3.7): "If the
      *> invocation specifies a returning item and the returning item is not usage OBJECT REFERENCE, POINTER or
      *> INDEX, there shall be a corresponding specification in the invoked method that may be a sending item in
      *> a MOVE statement with the returning item as the receiving item." Every activation is ALSO held to
      *> §2023:14.8.3.3's identical-description rule for the returning item ("the receiving operand shall have the
      *> same ... PICTURE ... clauses"), which is STRICTER than MOVE-ability and which this implementation
      *> enforces for every invocation (COBOL0828). A PIC 9(5) method returning item received into a
      *> PIC 9(3) item is a legal MOVE (it truncates) but not an identical description, so the invocation is
      *> refused — the MOVE-ability half of rule 7 is therefore never weaker than what the compiler checks.
      *> The rule's second sentence introduces the EXACT-MATCH criteria, which only rank two or more same-named
      *> candidates (parametric polymorphism, Annex A.4.10 item 3, not claimed — R43 item 2).
       IDENTIFICATION DIVISION.
       CLASS-ID. W59RETC.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. FIVE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9(5).
       PROCEDURE DIVISION RETURNING LK-R.
       MAIN.
           MOVE 12345 TO LK-R.
       END METHOD FIVE.
       END FACTORY.
       END CLASS W59RETC.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. W59RETP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W59RETC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9(3).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE W59RETC "FIVE" RETURNING WS-R.
           DISPLAY WS-R.
           STOP RUN.
       END PROGRAM W59RETP.
