      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb6107_function_arg_omitted_2002
      *> rules: [2002-GR-8.4.2.2.3-7]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:8.4.2.2.3 GR7 - "If a parameter for which the
      *>   omitted-argument condition is true is referenced in an
      *>   activated function, except as an argument or in the
      *>   omitted-argument condition, the EC-PROGRAM-ARG-OMITTED
      *>   exception condition is set to exist and the results of the
      *>   execution of the function are undefined." COBOL-2002 has ONE
      *>   omitted-argument condition for a called program, a function
      *>   and a method; §2014 split it by element kind
      *>   (EC-FUNCTION-ARG-OMITTED, §2014:E.2 item 18), so the 2002
      *>   program enables and handles the PROGRAM name for a FUNCTION.
      *> DERIVATION of every .out line:
      *>   F-CAUGHT 01 - the first activation omits X and G: MOVE X
      *>     references X, so the condition is set to exist; checking
      *>     is on, so the USE procedure H runs
      *>     (§2002:14.5.12.1.2 GR2) and FUNCTION EXCEPTION-STATUS
      *>     there is the condition's name.
      *>   F-CAUGHT 02 - MOVE G1 references the omitted group G.
      *>   RESUME AT NEXT STATEMENT abandons the interrupted MOVE, so R
      *>     keeps "XOMT", which the IS OMITTED test (the exempt use)
      *>     moved there without raising anything: W=[XOMT].
      *>   W=[GH  ] - the second activation supplies both arguments,
      *>     so nothing is raised and MOVE G1 TO R leaves "GH" padded.
       >>TURN EC-PROGRAM-ARG-OMITTED CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P6107FN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(2) VALUE 0.
       LINKAGE SECTION.
       01 X PIC X(4).
       01 G.
          05 G1 PIC X(2).
          05 G2 PIC X(2).
       01 R PIC X(4).
       PROCEDURE DIVISION USING OPTIONAL X OPTIONAL G RETURNING R.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-ARG-OMITTED.
       H-P.
           ADD 1 TO N
           DISPLAY "F-CAUGHT " N "=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           MOVE "----" TO R
           IF X IS OMITTED MOVE "XOMT" TO R END-IF
           MOVE X TO R
           MOVE G1 TO R
           GOBACK.
       END FUNCTION P6107FN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6107FM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION P6107FN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       01 WA PIC X(4) VALUE "ABCD".
       01 WG PIC X(4) VALUE "GHIJ".
       PROCEDURE DIVISION.
           MOVE FUNCTION P6107FN(OMITTED, OMITTED) TO W
           DISPLAY "W=[" W "]"
           MOVE FUNCTION P6107FN(WA, WG) TO W
           DISPLAY "W=[" W "]"
           STOP RUN.
       END PROGRAM P6107FM.
      *>--- test
      *> id: pb6107_function_arg_omitted_name_refused_2002
      *> rules: [2002-GR-8.4.2.2.3-7]
      *> portable: unverified
      *>---
      *> §2002:7.2.19.2 SR2 - "Exception-name-1 shall be one of the
      *>   exception names listed in 14.5.12.1, Exception conditions."
      *>   §2002:14.5.12.1.5 lists EC-PROGRAM-ARG-OMITTED for every
      *>   reference to an omitted argument and has no
      *>   EC-FUNCTION-ARG-OMITTED, a §2014 name (§2014:E.2 item 18), so
      *>   the TURN directive below is refused at 2002. Beside the
      *>   accepted case pb6107_function_arg_omitted_2002.
       >>TURN EC-FUNCTION-ARG-OMITTED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6107RF.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM P6107RF.
      *>--- test
      *> id: g2-function-receive-into-function
      *> rules: [2002-SR-8.4.2.2.2-1]
      *> portable: unverified
      *>---
      *> §2002:8.4.2.2.2 SR1 - "A function-identifier shall not be
      *> specified as a receiving operand." RECEIVE ... INTO
      *> identifier-1
      *> (2002 Annex A, the communication facility) transfers the
      *> message "to the receiving character positions of the area
      *> referenced by identifier-1" (§2002:A.2.5.3 GR3): identifier-1
      *> is a receiving operand, so FUNCTION UPPER-CASE (W) there is
      *> refused. RECEIVE CDIN MESSAGE INTO W, the same statement with
      *> a data item, compiles.
      *> The communication facility is obsolete at 2002 (COBOL0903).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FNR01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(10).
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ
           MESSAGE COUNT IS MC.
       PROCEDURE DIVISION.
           RECEIVE CDIN MESSAGE INTO FUNCTION UPPER-CASE (W)
               NO DATA DISPLAY "NO DATA"
           END-RECEIVE.
           STOP RUN.
      *>--- test
      *> id: g2-function-prototype-name-sources
      *> rules: [2002-SR-8.4.2.2.2-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:8.4.2.2.2 SR3 - "Function-prototype-name-1 shall be the
      *> user-function-name of the containing function definition or a
      *> function prototype specified in the REPOSITORY paragraph."
      *> Both branches are written:
      *> - G2FACT references itself as FUNCTION G2FACT with no
      *>   REPOSITORY paragraph of its own: the user-function-name of
      *>   the containing function definition. A user-defined function
      *>   "always possesses the recursive attribute and may call
      *>   itself" (§2002:9.4), so G2FACT (5) = 5*4*3*2*1 = 120;
      *> - G2MAIN names G2DBL and G2FACT in its REPOSITORY paragraph:
      *>   FUNCTION G2DBL (A) = 21 * 2 = 0042.
      *> Each leg can fail: a refused name fails the compile, a wrong
      *> activation prints another value. The refused half is
      *> g2-function-prototype-not-in-repository beside it.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2DBL.
       DATA DIVISION.
       LINKAGE SECTION.
       01  X   PIC 9(4).
       01  R   PIC 9(4).
       PROCEDURE DIVISION USING X RETURNING R.
           COMPUTE R = X * 2.
           GOBACK.
       END FUNCTION G2DBL.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2FACT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  M   PIC 9(2).
       LINKAGE SECTION.
       01  N   PIC 9(2).
       01  F   PIC 9(6).
       PROCEDURE DIVISION USING N RETURNING F.
           IF N NOT > 1
               MOVE 1 TO F
           ELSE
               COMPUTE M = N - 1
               COMPUTE F = N * FUNCTION G2FACT (M)
           END-IF.
           GOBACK.
       END FUNCTION G2FACT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION G2DBL
           FUNCTION G2FACT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A   PIC 9(4) VALUE 21.
       01  A5  PIC 9(2) VALUE 5.
       01  W   PIC 9(4).
       01  W6  PIC 9(6).
       PROCEDURE DIVISION.
           COMPUTE W = FUNCTION G2DBL (A).
           DISPLAY "P1 " W.
           COMPUTE W6 = FUNCTION G2FACT (A5).
           DISPLAY "P2 " W6.
           GOBACK.
       END PROGRAM G2MAIN.
      *>--- test
      *> id: g2-function-prototype-not-in-repository
      *> rules: [2002-SR-8.4.2.2.2-3]
      *> portable: unverified
      *>---
      *> §2002:8.4.2.2.2 SR3 - "Function-prototype-name-1 shall be the
      *> user-function-name of the containing function definition or a
      *> function prototype specified in the REPOSITORY paragraph."
      *> G2NRM is a program, not the function G2NDBL, and has no
      *> REPOSITORY paragraph, so FUNCTION G2NDBL (A) names neither and
      *> is refused. The accepted half is
      *> g2-function-prototype-name-sources beside it.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2NDBL.
       DATA DIVISION.
       LINKAGE SECTION.
       01  X   PIC 9(4).
       01  R   PIC 9(4).
       PROCEDURE DIVISION USING X RETURNING R.
           COMPUTE R = X * 2.
           GOBACK.
       END FUNCTION G2NDBL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2NRM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A   PIC 9(4) VALUE 21.
       01  W   PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE W = FUNCTION G2NDBL (A).
           DISPLAY W.
           STOP RUN.
       END PROGRAM G2NRM.
      *>--- test
      *> id: g2fni01_paren_after_function_is_its_argument_list
      *> rules: [2002-SR-8.4.2.2.2-4]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:8.4.2.2.2 SR4 - "If a function's definition permits
      *> arguments and a left parenthesis immediately follows
      *> function-prototype-name-1 or intrinsic-function-name-1, the
      *> left parenthesis is always treated as the left parenthesis of
      *> that function's arguments." RANDOM permits an optional
      *> argument (§2002:15.62.1 FUNCTION RANDOM [ ( [ argument-1 ] ) ]).
      *> §2002:15.62.3 RV1: RANDOM's "returned value is greater than or
      *> equal to zero and less than one"; §2002:15.47.3 RV1: MAX returns
      *> "the content of the argument-1 having the greatest value".
      *> A = 9, B = 5, N PIC 9 (MOVE keeps the integer part).
      *>   L1 MAX (RANDOM (A) B): the "(" after RANDOM is RANDOM's
      *>      argument list, so MAX sees two arguments RANDOM(9) < 1
      *>      and 5: N = 5. Reading "(A)" as a second MAX argument
      *>      would give 9 - the leg fails on that misparse.
      *>   L2 MAX ((RANDOM) (A) B): no "(" follows RANDOM, so A is a
      *>      MAX argument: 9.
      *>   L3 MAX (RANDOM () A B): RANDOM's argument list is empty: 9.
      *>   L4 MAX (RANDOM A B): RANDOM takes no argument list: 9.
      *> L2-L4 fail if a following operand is swallowed as RANDOM's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FNI01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A   PIC 9 VALUE 9.
       01  B   PIC 9 VALUE 5.
       01  N   PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION MAX (FUNCTION RANDOM (A) B) TO N.
           DISPLAY "L1 " N.
           MOVE FUNCTION MAX ( (FUNCTION RANDOM) (A) B) TO N.
           DISPLAY "L2 " N.
           MOVE FUNCTION MAX (FUNCTION RANDOM () A B) TO N.
           DISPLAY "L3 " N.
           MOVE FUNCTION MAX (FUNCTION RANDOM A B) TO N.
           DISPLAY "L4 " N.
           STOP RUN.
      *>--- test
      *> id: g2fni02_argument_forms_and_passing_manner
      *> rules: [2002-SR-8.4.2.2.2-6, 2002-GR-8.4.2.2.3-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:8.4.2.2.2 SR6 - "Argument-1 shall be an identifier, a
      *> literal, a boolean expression, or an arithmetic expression."
      *> Each of the four granted forms is passed to a user-defined
      *> function below and must be accepted and deliver its value.
      *> §2002:8.4.2.2.3 GR4 - the manner of passing for
      *> function-prototype-name-1:
      *>  a) BY REFERENCE for a receiving-capable identifier when BY
      *>     REFERENCE is specified or implied (implied: §2002:14.1.3 GR4);
      *>  b) BY CONTENT for a literal, an arithmetic or boolean
      *>     expression, or an identifier not permitted as a receiving
      *>     operand (a function-identifier, §2002:8.4.2.2.2 SR1);
      *>  c) BY VALUE when the formal says BY VALUE.
      *> A function may not store into its formal (§2002:13.6.2 SR5 of the
      *> linkage section), so G2FNR and G2FNV change the
      *> caller's storage through the EXTERNAL item WX that both sides
      *> describe, then return their formal unchanged: only a formal
      *> that OCCUPIES the argument's storage (BY REFERENCE,
      *> §2002:14.1.3 GR8) sees the change.
      *> DERIVATION:
      *>  R  WX = 41, identifier, implied BY REFERENCE (a): G2FNR adds 1
      *>     to WX and returns its formal, which is WX: "R=0042 X=0042"
      *>  V  WX = 42, BY VALUE formal (c): the formal is a copy made
      *>     before the call (§2002:14.1.3 GR10); G2FNV adds 1 to WX and
      *>     returns the copy: "V=0042 X=0043"
      *>  E  WX + 1 = 44, arithmetic expression, BY CONTENT (b): G2FNF
      *>     returns 44 + 1: "E=0045 X=0043"
      *>  T  2.7 + 1, arithmetic expression, BY CONTENT into the PIC 9(4)
      *>     formal as a COMPUTE without ROUNDED (§2002:14.1.3 GR9): 3,
      *>     returned + 1: "T=0004"
      *>  N  numeric literal 7, BY CONTENT: "N=0008"
      *>  B  WB B-AND B"1010" = 1100 B-AND 1010 = 1000, a boolean
      *>     expression, BY CONTENT into the PIC 1(4) formal: "B=1000"
      *>  L  alphanumeric literal "wxyz", BY CONTENT: "L=wxyz"
      *>  U  FUNCTION UPPER-CASE(WA), a function-identifier (not a
      *>     receiving operand), BY CONTENT with value "ABCD": "U=ABCD"
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2FNR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WX PIC 9(4) EXTERNAL.
       LINKAGE SECTION.
       01  L-X PIC 9(4).
       01  L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           ADD 1 TO WX.
           MOVE L-X TO L-R.
           GOBACK.
       END FUNCTION G2FNR.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2FNV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WX PIC 9(4) EXTERNAL.
       LINKAGE SECTION.
       01  L-X PIC 9(4).
       01  L-R PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE L-X RETURNING L-R.
           ADD 1 TO WX.
           MOVE L-X TO L-R.
           GOBACK.
       END FUNCTION G2FNV.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2FNF.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-X PIC 9(4).
       01  L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           COMPUTE L-R = L-X + 1.
           GOBACK.
       END FUNCTION G2FNF.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2FNB.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-B PIC 1(4).
       01  L-S PIC 1(4).
       PROCEDURE DIVISION USING L-B RETURNING L-S.
           MOVE L-B TO L-S.
           GOBACK.
       END FUNCTION G2FNB.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2FNA.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A PIC X(4).
       01  L-U PIC X(4).
       PROCEDURE DIVISION USING L-A RETURNING L-U.
           MOVE L-A TO L-U.
           GOBACK.
       END FUNCTION G2FNA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FNI02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION G2FNR
           FUNCTION G2FNV
           FUNCTION G2FNF
           FUNCTION G2FNB
           FUNCTION G2FNA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WX PIC 9(4) EXTERNAL.
       01  WB PIC 1(4) VALUE B"1100".
       01  WA PIC X(4) VALUE "abcd".
       01  WR PIC 9(4).
       01  WS PIC X(4).
       01  WT PIC 1(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 41 TO WX.
           COMPUTE WR = FUNCTION G2FNR(WX).
           DISPLAY "R=" WR " X=" WX.
           COMPUTE WR = FUNCTION G2FNV(WX).
           DISPLAY "V=" WR " X=" WX.
           COMPUTE WR = FUNCTION G2FNF(WX + 1).
           DISPLAY "E=" WR " X=" WX.
           COMPUTE WR = FUNCTION G2FNF(2.7 + 1).
           DISPLAY "T=" WR.
           COMPUTE WR = FUNCTION G2FNF(7).
           DISPLAY "N=" WR.
           MOVE FUNCTION G2FNB(WB B-AND B"1010") TO WT.
           DISPLAY "B=" WT.
           MOVE FUNCTION G2FNA("wxyz") TO WS.
           DISPLAY "L=" WS.
           MOVE FUNCTION G2FNA(FUNCTION UPPER-CASE(WA)) TO WS.
           DISPLAY "U=" WS.
           GOBACK.
       END PROGRAM G2FNI02.
