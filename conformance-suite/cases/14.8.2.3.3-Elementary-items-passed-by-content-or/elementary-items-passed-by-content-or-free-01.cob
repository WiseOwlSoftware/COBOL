*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1112-active-class-content-invocation
*> rules: [GR-14.8.2.3.3-1, GR-14.8.2.3.3-2]
*> portable: unverified
*>---
      *> kb/Work PB1112 -- ISO 14.8.2.3.3: an ACTIVE-CLASS formal passed BY
      *> CONTENT conforms by one of two alternatives, each a condition on
      *> the invocation AND a SET: 1) invoked with SELF, SUPER or an
      *> ACTIVE-CLASS reference, and the argument SETs into an ACTIVE-CLASS
      *> receiver; 2) "invoked with an object-class-name or with an object
      *> reference described with an object-class-name and the ONLY
      *> phrase", and the argument SETs into "an object reference
      *> described with that object-class-name and the ONLY phrase". The
      *> program invokes M through X (C1 ONLY) with the argument O
      *> (described C1, no ONLY): alternative 1)'s invocation fails, and
      *> 14.9.39.3 SR12 a)1. refuses O into a C1 ONLY receiver --
      *> COBOL0828. (Before the fix only SR14 into the formal was asked.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB12C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C12C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE OBJECT REFERENCE C12C ONLY.
       01 O USAGE OBJECT REFERENCE C12C.
       PROCEDURE DIVISION.
           INVOKE C12C "NEW" RETURNING X
           SET O TO X
           INVOKE X "M" USING BY CONTENT O
           STOP RUN.
       END PROGRAM PB12C.
       IDENTIFICATION DIVISION.
       CLASS-ID. C12C INHERITS FROM BASE.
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
       01 LK USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING LK.
           DISPLAY "IN-M".
       END METHOD M.
       END OBJECT.
       END CLASS C12C.
*>--- test
*> id: pb1014-content-boolean-into-numeric-formal
*> rules: [GR-14.8.2.3.3-L2.2]
*> portable: unverified
*>---
      *> kb/Work PB1014 -- ISO 14.8.2.3.3 2) a): a numeric formal's
      *> conformance rules are those of a COMPUTE with the argument as
      *> the sending operand, and a boolean value is not a numeric
      *> sending operand. The BY CONTENT boolean literal into the PIC 9(4)
      *> method formal is COBOL0828, so the boolean argument record
      *> (CallEmitter.BooleanArgumentRecord) never has a numeric formal to
      *> fill: the MOVE receiving store it routes through has no numeric
      *> arm for a boolean sender.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1014N INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS BASE CLASS PB1014N.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING L.
           DISPLAY "IN-MN"
           GOBACK.
       END METHOD MN.
       END OBJECT.
       END CLASS PB1014N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1014M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS PB1014N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB1014N.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1014N "NEW" RETURNING O
           INVOKE O "MN" USING BY CONTENT B"10"
           STOP RUN.
       END PROGRAM PB1014M.
*>--- test
*> id: pb1014_content_boolean_move_store
*> rules: [GR-14.8.2.3.3-L2.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1014 - ISO 14.8.2.3.3 2) d): "Otherwise, the conformance
      *> rules are the same as for a MOVE statement with the argument as the
      *> sending operand and the corresponding formal parameter as the
      *> receiving operand." A BY CONTENT boolean literal or boolean
      *> expression argument therefore lands in its formal as the MOVE of
      *> that boolean value lands: 14.9.25.4 6) "If the sending item is of
      *> class boolean, its boolean value shall be moved", 14.9.25.4 6) a)
      *> alignment "as defined in 14.6.8" (JUSTIFIED included), 14.6.8.6 for
      *> a boolean receiver, and the receiving item's own EDITING (14.9.25.4
      *> 6): "along with any editing specified for ... the receiving data
      *> item", simple insertion 13.18.40.5). 14.8.2.3.3 2) c) and
      *> 13.18.2.4 1) b): an ANY LENGTH formal takes the length of the
      *> argument.
      *> EXPECTED VALUES, DERIVED (S = B"10", or B1 B-AND B2 = B"11" B-AND
      *> B"10" = B"10"; W = B3 B-AND B4 = B"1011" B-AND B"1111" = B"1011"):
      *>  X1  S into PIC XBX (the B is a space insertion between the two
      *>      data positions)                          => [1 0]
      *>  X2  W into PIC XBX: the four boolean characters are cut to the
      *>      two data positions                        => [1 0]
      *>  N1  S into PIC NBN (national-edited)          => [1 0]
      *>  J1  S into PIC X(4) JUSTIFIED RIGHT           => [  10]
      *>  B1  S into PIC 1(4): zero fill on the right   => [1000]
      *>  B2  W into PIC 1(2): truncated on the right   => [10]
      *>  L1  W into PIC X ANY LENGTH: length 4         => [1011]4
      *>  L2  W into PIC 1 ANY LENGTH: length 4         => [1011]4
      *> The literal S (X1 N1 J1 B1) and the expression S (X1 N1 J1) are
      *> both sent; each line is printed by the CALL lane (C:) and then
      *> the INVOKE lane (I:). Before the fix the editing formals (X1, N1)
      *> printed [10 ] on the INVOKE lane (both senders) and the CALL lane
      *> (the expression): the boolean value was stored by a second, hand
      *> written store that did not edit.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1014K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS BASE CLASS PB1014K.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MXE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC XBX.
       PROCEDURE DIVISION USING L.
           DISPLAY "I:XE=[" L "]"
           GOBACK.
       END METHOD MXE.
       IDENTIFICATION DIVISION.
       METHOD-ID. MNE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC NBN.
       PROCEDURE DIVISION USING L.
           DISPLAY "I:NE=[" L "]"
           GOBACK.
       END METHOD MNE.
       IDENTIFICATION DIVISION.
       METHOD-ID. MJ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4) JUSTIFIED RIGHT.
       PROCEDURE DIVISION USING L.
           DISPLAY "I:J=[" L "]"
           GOBACK.
       END METHOD MJ.
       IDENTIFICATION DIVISION.
       METHOD-ID. MB4.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(4).
       PROCEDURE DIVISION USING L.
           DISPLAY "I:B4=[" L "]"
           GOBACK.
       END METHOD MB4.
       IDENTIFICATION DIVISION.
       METHOD-ID. MB2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(2).
       PROCEDURE DIVISION USING L.
           DISPLAY "I:B2=[" L "]"
           GOBACK.
       END METHOD MB2.
       IDENTIFICATION DIVISION.
       METHOD-ID. MLX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING L.
           DISPLAY "I:LX=[" L "]" FUNCTION LENGTH(L)
           GOBACK.
       END METHOD MLX.
       IDENTIFICATION DIVISION.
       METHOD-ID. MLB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1 ANY LENGTH.
       PROCEDURE DIVISION USING L.
           DISPLAY "I:LB=[" L "]" FUNCTION LENGTH(L)
           GOBACK.
       END METHOD MLB.
       END OBJECT.
       END CLASS PB1014K.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1014R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS PB1014K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB1014K.
       01 B1 PIC 1(2) VALUE B"11".
       01 B2 PIC 1(2) VALUE B"10".
       01 B3 PIC 1(4) VALUE B"1011".
       01 B4 PIC 1(4) VALUE B"1111".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1014K "NEW" RETURNING O
           CALL "PB1014XE" AS NESTED USING BY CONTENT B"10"
           INVOKE O "MXE" USING BY CONTENT B"10"
           CALL "PB1014XE" AS NESTED USING BY CONTENT B1 B-AND B2
           INVOKE O "MXE" USING BY CONTENT B1 B-AND B2
           CALL "PB1014XE" AS NESTED USING BY CONTENT B3 B-AND B4
           INVOKE O "MXE" USING BY CONTENT B3 B-AND B4
           CALL "PB1014NE" AS NESTED USING BY CONTENT B"10"
           INVOKE O "MNE" USING BY CONTENT B"10"
           CALL "PB1014J" AS NESTED USING BY CONTENT B"10"
           INVOKE O "MJ" USING BY CONTENT B"10"
           CALL "PB1014J" AS NESTED USING BY CONTENT B1 B-AND B2
           INVOKE O "MJ" USING BY CONTENT B1 B-AND B2
           CALL "PB1014B4" AS NESTED USING BY CONTENT B"10"
           INVOKE O "MB4" USING BY CONTENT B"10"
           CALL "PB1014B2" AS NESTED USING BY CONTENT B3 B-AND B4
           INVOKE O "MB2" USING BY CONTENT B3 B-AND B4
           CALL "PB1014LX" AS NESTED USING BY CONTENT B3 B-AND B4
           INVOKE O "MLX" USING BY CONTENT B3 B-AND B4
           CALL "PB1014LB" AS NESTED USING BY CONTENT B3 B-AND B4
           INVOKE O "MLB" USING BY CONTENT B3 B-AND B4
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1014XE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC XBX.
       PROCEDURE DIVISION USING L.
           DISPLAY "C:XE=[" L "]"
           GOBACK.
       END PROGRAM PB1014XE.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1014NE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC NBN.
       PROCEDURE DIVISION USING L.
           DISPLAY "C:NE=[" L "]"
           GOBACK.
       END PROGRAM PB1014NE.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1014J.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4) JUSTIFIED RIGHT.
       PROCEDURE DIVISION USING L.
           DISPLAY "C:J=[" L "]"
           GOBACK.
       END PROGRAM PB1014J.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1014B4.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(4).
       PROCEDURE DIVISION USING L.
           DISPLAY "C:B4=[" L "]"
           GOBACK.
       END PROGRAM PB1014B4.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1014B2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(2).
       PROCEDURE DIVISION USING L.
           DISPLAY "C:B2=[" L "]"
           GOBACK.
       END PROGRAM PB1014B2.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1014LX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING L.
           DISPLAY "C:LX=[" L "]" FUNCTION LENGTH(L)
           GOBACK.
       END PROGRAM PB1014LX.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1014LB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1 ANY LENGTH.
       PROCEDURE DIVISION USING L.
           DISPLAY "C:LB=[" L "]" FUNCTION LENGTH(L)
           GOBACK.
       END PROGRAM PB1014LB.
       END PROGRAM PB1014R.
*>--- test
*> id: pb1113-content-noninteger-into-any-length-national
*> rules: [GR-14.8.2.3.3-L2.2]
*> portable: unverified
*>---
      *> kb/Work PB1113 -- ISO 14.8.2.3.3 2) c): "If the formal parameter
      *> is described with the ANY LENGTH clause, its length is considered
      *> to match the length of the corresponding argument" -- a statement
      *> about LENGTH only, so the category pair is still 2) d)'s MOVE
      *> question, and 14.9.25.3 Table 16 says numeric-noninteger ->
      *> national is "No". The BY CONTENT PIC 9V9 argument into the
      *> PIC N ANY LENGTH method formal is COBOL0828. (Before the fix an
      *> ANY LENGTH formal skipped the question and the method printed the
      *> digits.)
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1113L INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS BASE CLASS PB1113L.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC N ANY LENGTH.
       PROCEDURE DIVISION USING L.
           DISPLAY "IN-MA"
           GOBACK.
       END METHOD MA.
       END OBJECT.
       END CLASS PB1113L.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1113M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS PB1113L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB1113L.
       01 NI PIC 9V9 VALUE 1.5.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1113L "NEW" RETURNING O
           INVOKE O "MA" USING BY CONTENT NI
           STOP RUN.
       END PROGRAM PB1113M.
*>--- test
*> id: pb1113-content-numeric-into-index
*> rules: [GR-14.8.2.3.3-L2.2]
*> portable: unverified
*>---
      *> kb/Work PB1113 -- ISO 14.8.2.3.3 2) b): "If the formal parameter
      *> is an index data item, the conformance rules are the same as for
      *> a SET statement with the argument as the sending operand and the
      *> corresponding formal parameter as the receiving operand." SET
      *> Format 1 into a class-index item takes identifier-2 "of class
      *> index" (14.9.39.3 SR2) and refuses arithmetic-expression-1 (SR3),
      *> so neither a PIC 9(4) item nor the literal 3 conforms -- both are
      *> COBOL1688. (Before the fix an index data item, which carries
      *> category numeric, took the COMPUTE arm and both ran.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1113I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N4 PIC 9(4) VALUE 3.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB1113J" AS NESTED USING BY CONTENT N4
           CALL "PB1113J" AS NESTED USING BY CONTENT 3
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1113J.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE INDEX.
       PROCEDURE DIVISION USING L.
           DISPLAY "IN-J"
           GOBACK.
       END PROGRAM PB1113J.
       END PROGRAM PB1113I.
*>--- test
*> id: pb1114_call_content_float_formal
*> rules: [GR-14.8.2.3.3-L2.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1114 - ISO 14.8.2.3.3 2) a): "If the formal parameter is numeric, the conformance rules are
      *> the same as for a COMPUTE statement with the argument as the sending operand and the corresponding
      *> formal parameter as the receiving operand." A FLOATING-POINT formal is numeric, so a CALL ... AS NESTED
      *> (rule 2's second leg) moves a BY CONTENT / BY VALUE argument into it by 14.2.3 GR9's "a COMPUTE
      *> statement without the ROUNDED phrase" (9: "if the formal parameter is numeric"). Before the fix the
      *> activator's COMPUTE covered fixed-point formals only, and the float formal read 0 (BY CONTENT), or the
      *> program was refused outright (BY VALUE formal: COBOL0899; a numeric literal or an expression:
      *> COBOL1688).
      *> EXPECTED VALUES, DERIVED - every value is exact in binary, so the COMPUTE is exact:
      *>  L1  A PIC 9(3)V99 = 12.5 BY CONTENT into FLOAT-LONG   => L = 12.5   => W = +012.50
      *>  L2  N PIC S9(3)V99 = -7.25 BY CONTENT                  => L = -7.25   => W = -007.25
      *>  L3  the numeric literal 3.75 BY CONTENT                => W = +003.75
      *>  L4  the expression A + 1 BY CONTENT (13.5)              => W = +013.50
      *>  L5  FS FLOAT-SHORT 0.5 BY CONTENT into FLOAT-LONG      => W = +000.50
      *>  S1  FL FLOAT-LONG 1.5 BY CONTENT into FLOAT-SHORT      => W = +001.50
      *>  V1  A BY VALUE into a BY VALUE FLOAT-LONG formal (14.2.2 SR2: class numeric; GR10: a detached record
      *>      of the formal's description): the callee sees 12.5, adds 1 to ITS copy (13.5), and the caller's A
      *>      is unchanged (01250) - the record "does not occupy the same storage area as the argument".
      *>  V2  the literal 4.5 BY VALUE into a BY VALUE FLOAT-SHORT formal => W = +004.50
      *>  T1  T PIC 9V9 = 0.1 into FLOAT-SHORT: 0.1 is not a binary32 value, and 14.7.4.3 rule 10 - "If the
      *>      TRUNCATION phrase is specified or implied, and the arithmetic value cannot be represented exactly
      *>      in the resultant identifier, the arithmetic value is rounded to the nearest value nearer to zero
      *>      that can be represented" - implied by the absence of ROUNDED, so the landed value is the largest
      *>      binary32 not above 0.1, which is BELOW 0.1. (Round-to-nearest would store 0.1000000015, not below.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1114C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3)V99 VALUE 12.5.
       01 N PIC S9(3)V99 VALUE -7.25.
       01 T PIC 9V9 VALUE 0.1.
       01 FL USAGE FLOAT-LONG VALUE 1.5.
       01 FS USAGE FLOAT-SHORT VALUE 0.5.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB1114L" AS NESTED USING BY CONTENT A
           CALL "PB1114L" AS NESTED USING BY CONTENT N
           CALL "PB1114L" AS NESTED USING BY CONTENT 3.75
           CALL "PB1114L" AS NESTED USING BY CONTENT A + 1
           CALL "PB1114L" AS NESTED USING BY CONTENT FS
           CALL "PB1114S" AS NESTED USING BY CONTENT FL
           CALL "PB1114V" AS NESTED USING BY VALUE A
           DISPLAY "A=" A
           CALL "PB1114W" AS NESTED USING BY VALUE 4.5
           CALL "PB1114T" AS NESTED USING BY CONTENT T
           CALL "PB1114I" AS NESTED USING BY CONTENT A
           CALL "PB1114J" AS NESTED USING BY VALUE A
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1114L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC S9(3)V99.
       01 R PIC +999.99.
       LINKAGE SECTION.
       01 LK USAGE FLOAT-LONG.
       PROCEDURE DIVISION USING LK.
       MAIN.
           COMPUTE W = LK
           MOVE W TO R
           DISPLAY "L=" R
           GOBACK.
       END PROGRAM PB1114L.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1114S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC S9(3)V99.
       01 R PIC +999.99.
       LINKAGE SECTION.
       01 LK USAGE FLOAT-SHORT.
       PROCEDURE DIVISION USING LK.
       MAIN.
           COMPUTE W = LK
           MOVE W TO R
           DISPLAY "S=" R
           GOBACK.
       END PROGRAM PB1114S.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1114V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC S9(3)V99.
       01 R PIC +999.99.
       LINKAGE SECTION.
       01 LK USAGE FLOAT-LONG.
       PROCEDURE DIVISION USING BY VALUE LK.
       MAIN.
           COMPUTE W = LK
           MOVE W TO R
           DISPLAY "V=" R
           ADD 1 TO LK
           COMPUTE W = LK
           MOVE W TO R
           DISPLAY "V+1=" R
           GOBACK.
       END PROGRAM PB1114V.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1114W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC S9(3)V99.
       01 R PIC +999.99.
       LINKAGE SECTION.
       01 LK USAGE FLOAT-SHORT.
       PROCEDURE DIVISION USING BY VALUE LK.
       MAIN.
           COMPUTE W = LK
           MOVE W TO R
           DISPLAY "W=" R
           GOBACK.
       END PROGRAM PB1114W.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1114T.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK USAGE FLOAT-SHORT.
       PROCEDURE DIVISION USING LK.
       MAIN.
           IF LK < 0.1
               DISPLAY "T=BELOW"
           ELSE
               DISPLAY "T=NOT-BELOW"
           END-IF
           GOBACK.
       END PROGRAM PB1114T.

      *> I1/J1 - the same crossing into a formal that a REDEFINES makes IMAGE-CARRIED (it keeps a callee-local
      *> field and reads the landed record through its own IEEE description): BY CONTENT A and BY VALUE A are
      *> 12.5 => W = +012.50 each.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1114I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC S9(3)V99.
       01 R PIC +999.99.
       LINKAGE SECTION.
       01 LK USAGE FLOAT-LONG.
       01 LKX REDEFINES LK PIC X(8).
       PROCEDURE DIVISION USING LK.
       MAIN.
           COMPUTE W = LK
           MOVE W TO R
           DISPLAY "I=" R
           GOBACK.
       END PROGRAM PB1114I.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1114J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC S9(3)V99.
       01 R PIC +999.99.
       LINKAGE SECTION.
       01 LK USAGE FLOAT-LONG.
       01 LKX REDEFINES LK PIC X(8).
       PROCEDURE DIVISION USING BY VALUE LK.
       MAIN.
           COMPUTE W = LK
           MOVE W TO R
           DISPLAY "J=" R
           GOBACK.
       END PROGRAM PB1114J.
       END PROGRAM PB1114C.
*>--- test
*> id: pb3101-content-space-into-boolean
*> rules: [GR-14.8.2.3.3-L2.2]
*> portable: unverified
*>---
      *> kb/Work PB3101 - a figurative constant BY CONTENT takes 14.8.2.3.3 rule 2 d)'s MOVE, the WHOLE
      *> 14.9.25.3 question: SR7 "Any figurative constant for which the associated character or characters
      *> are not boolean characters shall not be moved to a boolean data item", so SPACE into the PIC 1(4)
      *> formal of a method does not conform (14.9.23.3 SR5 c) applies 14.8.2) -> COBOL0828 naming SR7.
      *> The INVOKE lane asked Table 16 alone of a figurative, under any category it could take, and the
      *> program ran.
      *> cite.py --check 14.9.25.3 "Any figurative constant for which the associated character or characters
      *>   are not boolean characters shall not be moved to a boolean data item" -> OK 14.9.25.3 7)
      *> cite.py --check 14.9.23.3 "The rules for conformance as specified in 14.8.2, Parameters and 14.8.3,
      *>   Returning items apply" -> OK 14.9.23.3 5) c)
       IDENTIFICATION DIVISION.
       CLASS-ID. K3101S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS K3101S.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. MB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 B PIC 1(4).
       PROCEDURE DIVISION USING BY REFERENCE B.
           DISPLAY B
           GOBACK.
       END METHOD MB.
       END FACTORY.
       END CLASS K3101S.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3101S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS K3101S.
       PROCEDURE DIVISION.
           INVOKE K3101S "MB" USING BY CONTENT SPACE
           STOP RUN.
       END PROGRAM N3101S.
*>--- test
*> id: pb3101-content-zero-into-alphabetic
*> rules: [GR-14.8.2.3.3-L2.2]
*> portable: unverified
*>---
      *> kb/Work PB3101 - a figurative constant BY CONTENT takes 14.8.2.3.3 rule 2 d)'s MOVE, the WHOLE
      *> 14.9.25.3 question: SR6 "The figurative constant ZERO shall not be moved to an alphabetic data item",
      *> so ZERO into the PIC A(4) formal of a contained program activated with the NESTED phrase does not
      *> conform -> COBOL1688 naming SR6. The activation lanes asked Table 16 alone of a figurative, whose
      *> row the context chooses, and the program ran, storing "0000" in an alphabetic item.
      *> cite.py --check 14.9.25.3 "The figurative constant ZERO shall not be moved to an alphabetic data
      *>   item" -> OK 14.9.25.3 6)
      *> cite.py --check 14.8.2.3.3 "Otherwise, the conformance rules are the same as for a MOVE statement"
      *>   -> OK 14.8.2.3.3 2) d)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3101Z.
       PROCEDURE DIVISION.
           CALL "N3101ZA" AS NESTED USING BY CONTENT ZERO
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3101ZA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC A(4).
       PROCEDURE DIVISION USING A.
           DISPLAY A
           GOBACK.
       END PROGRAM N3101ZA.
       END PROGRAM N3101Z.
*>--- test
*> id: pb3101_content_one_relation
*> rules: [GR-14.8.2.3.3-L2.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB3101 - a BY CONTENT argument is asked the ONE relation the run-time CALL lane asks
      *> (ArgumentConformance.CallArgumentViolation) on every bind-time lane: CALL with the NESTED phrase and
      *> INVOKE alike. Each verdict below is derived from the rule, not measured:
      *>  C1 a group argument BY CONTENT into a NUMERIC formal of a contained program (NESTED): 14.8.2.1 sends
      *>     the pair to 14.8.2.2, since one side is a group, and its rule 2 is "the same as for a MOVE
      *>     statement"; a MOVE of a group to an elementary item is valid (Table 16's group row), so the pair
      *>     conforms and the formal holds the group's characters, "1234". The bind-time screen used to refuse
      *>     it ("a group argument does not conform to a numeric formal").
      *>  C2 the same pair through INVOKE (14.9.23.3 SR5 c) applies 14.8.2): "5678".
      *>  C3 ALL "01" BY CONTENT into a PIC 1(4) formal: 14.9.25.3 SR7 bars only a figurative constant "for
      *>     which the associated character or characters are not boolean characters", and these are, so the
      *>     MOVE is valid; the formal holds "01" repeated to its four positions (8.3.3.6.4 GR2), "0101".
      *> cite.py --check 14.8.2.2 "If the argument is passed by content, the conformance rules are the same as
      *>   for a MOVE statement" -> OK 14.8.2.2 2)
      *> cite.py --check 14.9.23.3 "The rules for conformance as specified in 14.8.2, Parameters and 14.8.3,
      *>   Returning items apply" -> OK 14.9.23.3 5) c)
      *> cite.py --check 14.9.25.3 "Any figurative constant for which the associated character or characters
      *>   are not boolean characters shall not be moved to a boolean data item" -> OK 14.9.25.3 7)
      *> cite.py --check 8.3.3.6.4 "the string of characters is repeated character by character"
      *>   -> OK 8.3.3.6.4 2)
       IDENTIFICATION DIVISION.
       CLASS-ID. K3101C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS K3101C.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. MN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       PROCEDURE DIVISION USING BY REFERENCE N.
           DISPLAY "C2 N=" N
           GOBACK.
       END METHOD MN.
       END FACTORY.
       END CLASS K3101C.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3101C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS K3101C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 G1 PIC X(2) VALUE "12".
          05 G2 PIC X(2) VALUE "34".
       01 H.
          05 H1 PIC X(2) VALUE "56".
          05 H2 PIC X(2) VALUE "78".
       PROCEDURE DIVISION.
           CALL "N3101C" AS NESTED USING BY CONTENT G
           INVOKE K3101C "MN" USING BY CONTENT H
           CALL "N3101B" AS NESTED USING BY CONTENT ALL "01"
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3101C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       PROCEDURE DIVISION USING N.
           DISPLAY "C1 N=" N
           GOBACK.
       END PROGRAM N3101C.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3101B.
       DATA DIVISION.
       LINKAGE SECTION.
       01 B PIC 1(4).
       PROCEDURE DIVISION USING B.
           DISPLAY "C3 B=" B
           GOBACK.
       END PROGRAM N3101B.
       END PROGRAM P3101C.
*>--- test
*> id: pb3605-content-space-into-numeric-edited
*> rules: [GR-14.8.2.3.3-L2.2, SR-14.9.25.3-5]
*> portable: unverified
*>---
      *> kb/Work PB3605 - a figurative constant BY CONTENT takes 14.8.2.3.3 rule 2 d)'s MOVE, the WHOLE
      *> 14.9.25.3 question, and SR5 keeps SPACE out of a numeric-edited item at every edition. So SPACE into the
      *> PIC ZZ9 formal of a contained program activated with the NESTED phrase does not conform -> COBOL1688
      *> naming SR5. (A numeric formal is rule 2 a)'s COMPUTE, which takes no SPACE either.)
      *>   cite.py --check 14.9.25.3 "In all other cases, the move of an alphanumeric figurative constant (SPACE,
      *>     QUOTE, HIGH-VALUE, LOW-VALUE, ALL "literal", or ALL symbolic-character) to either a numeric item or a
      *>     numeric-edited item is prohibited" -> OK §2023:14.9.25.3 SR5
      *>   cite.py --check 14.8.2.3.3 "the conformance rules are the same as for a MOVE statement" -> OK
      *>     §2023:14.8.2.3.3 2) d)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3605C.
       PROCEDURE DIVISION.
           CALL "N3605CA" AS NESTED USING BY CONTENT SPACE
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3605CA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 E PIC ZZ9.
       PROCEDURE DIVISION USING E.
           DISPLAY E
           GOBACK.
       END PROGRAM N3605CA.
       END PROGRAM N3605C.
*>--- test
*> id: pb3755-call-content-high-value-numeric-edited-2023
*> rules: [GR-14.8.2.3.3-L2.2, SR-14.9.25.3-5]
*> portable: unverified
*>---
      *> kb/Work PB3755 - 14.8.2.3.3 rule 2 d): a BY CONTENT argument into a formal that is neither numeric, index nor ANY
      *> LENGTH "conform[s] as for a MOVE statement with the argument as the sending operand and the corresponding formal
      *> parameter as the receiving operand". MOVE HIGH-VALUE TO <a numeric-edited item> is removed at 2023 (14.9.25.3
      *> SR5; Annex E.2 item 1 bullet 1: it was valid through 2014), so HIGH-VALUE BY CONTENT into the PIC ZZ9 formal of a
      *> contained program activated with the NESTED phrase is COBOL0902 at 2023. Before this the SR5 edition rows were
      *> asked only by MOVE and INITIALIZE, and this compiled clean. The positive twin is
      *> pb3755_content_figurative_numeric_edited_formal (2002, 2014).
      *>   cite.py --check 14.8.2.3.3 "the conformance rules are the same as for a MOVE statement" -> OK
      *>     14.8.2.3.3 2) d)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3755CL.
       PROCEDURE DIVISION.
           CALL "N3755CA" AS NESTED USING BY CONTENT HIGH-VALUE
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3755CA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 E PIC ZZ9.
       PROCEDURE DIVISION USING E.
           DISPLAY "ENTERED"
           GOBACK.
       END PROGRAM N3755CA.
       END PROGRAM N3755CL.
*>--- test
*> id: pb3755-function-content-all-literal-numeric-edited-2023
*> rules: [GR-14.8.2.3.3-L2.2, SR-14.9.25.3-5]
*> portable: unverified
*>---
      *> kb/Work PB3755, the user-defined-function lane of pb3755-call-content-high-value-numeric-edited-2023:
      *> 14.2.3 GR2 sends a function's formal parameters to 14.8.2, and 14.8.2.3.3 rule 2 lists "a function" among the
      *> activations whose BY CONTENT formal takes the MOVE rules, so a non-digit ALL literal into the PIC ZZ9 formal of a
      *> function conforms as MOVE ALL "X" TO <a numeric-edited item> does - valid through 2014, removed at 2023
      *> (14.9.25.3 SR5; Annex E.2 item 1 bullet 1) - and is COBOL0902 at 2023.
      *>   cite.py --check 14.2.3 "The conformance requirements for formal parameters and returning items are specified
      *>     in 14.8.2, Parameters and 14.8.3, Returning items." -> OK 14.2.3 2)
       IDENTIFICATION DIVISION.
       FUNCTION-ID. F3755F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 E PIC ZZ9.
       01 R PIC 9.
       PROCEDURE DIVISION USING E RETURNING R.
           MOVE 1 TO R
           GOBACK.
       END FUNCTION F3755F.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3755F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION F3755F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9.
       PROCEDURE DIVISION.
           COMPUTE WS-R = FUNCTION F3755F(ALL "X")
           DISPLAY WS-R
           STOP RUN.
       END PROGRAM P3755F.
