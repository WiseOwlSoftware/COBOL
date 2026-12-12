*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb969-empty-parentheses-on-data-item
*> rules: [FMT-8.4.3.2.2]
*> portable: unverified
*>---
      *> ISO 8.4.2.3.2 writes a subscript list as `( subscript ... )` - at least one subscript - and 8.4.3.3.2
      *> a reference modifier as `( leftmost-position : [ length ] )`. Empty parentheses are the zero-argument
      *> form of a function-identifier (8.4.3.2.2 brackets argument-1 inside them), and WS-X is a data item,
      *> so `WS-X()` is neither form a parenthesis after a data-name can take (kb/Work PB969: the grammar
      *> admits the empty group for the function-identifier, and the resolver refuses it by name here).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB969NEG1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY WS-X()
           STOP RUN.
*>--- test
*> id: udf_returning_every_category
*> rules: [GR-8.4.3.2.4-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 8.4.3.2.4 GR1: "If function-prototype-name-1 is specified, the description, class, and category of
      *> the temporary data item is that specified by the description in the linkage section of the item
      *> specified in the RETURNING phrase of the procedure division header of the function prototype", and
      *> 14.2.2 SR5 places no category restriction on a function's RETURNING item. So a FLOAT, a BOOLEAN, a
      *> data-pointer, an index and every shape of group result is a legal function-identifier, read by the
      *> statements that admit its class and category. Each leg fails if its RETURNING category is refused or
      *> delivered wrongly:
      *>   FLT  - FLOAT-LONG 3 / 2 = 1.5 into PIC 9(4)V99: 000150.
      *>   BOOL - PIC 1(4) holding B"1010": MOVE gives 1010; B-NOT gives 0101 (8.8.2); B-AND B"1100" gives 1000.
      *>   BIT  - PIC 1 holding B"1": a simple boolean condition (8.8.4.3) over the function is true.
      *>   IDX  - a USAGE INDEX result set to occurrence 3 equals an index data item set to 3 (8.8.4.2.13).
      *>   PTR  - a data-pointer result is NULL for one function and not NULL for the other (8.8.4.2.16).
      *>   RED  - a group with an internal REDEFINES: 1234 read both ways.
      *>   ODO  - an OCCURS DEPENDING group of 2 occurrences moves as its current extent, 3 characters "2XY"
      *>          (13.18.38.4 GR8 a), padded with spaces by the alphanumeric receiver.
      *>   STR  - a strongly typed group displays its character image: 12AB.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UEVFLT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R USAGE FLOAT-LONG.
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           COMPUTE L-R = L-X / 2.
           GOBACK.
       END FUNCTION UEVFLT.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UEVBOOL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 1(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           MOVE B"1010" TO L-R.
           GOBACK.
       END FUNCTION UEVBOOL.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UEVBIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 1.
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           MOVE B"1" TO L-R.
           GOBACK.
       END FUNCTION UEVBIT.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UEVIDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F-TBL.
          05 F-EL PIC 9(2) OCCURS 5 INDEXED BY F-IX.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R USAGE INDEX.
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           SET F-IX TO 3.
           SET L-R TO F-IX.
           GOBACK.
       END FUNCTION UEVIDX.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UEVPNUL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R USAGE POINTER.
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           SET L-R TO NULL.
           GOBACK.
       END FUNCTION UEVPNUL.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UEVPSET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F-ITEM PIC X(4).
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R USAGE POINTER.
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           SET L-R TO ADDRESS OF F-ITEM.
           GOBACK.
       END FUNCTION UEVPSET.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UEVRED.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R.
          05 R-A PIC X(4).
          05 R-B REDEFINES R-A PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           MOVE "1234" TO R-A.
           GOBACK.
       END FUNCTION UEVRED.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UEVODO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R.
          05 O-N PIC 9.
          05 O-T PIC X OCCURS 1 TO 5 DEPENDING ON O-N.
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           MOVE 2 TO O-N.
           MOVE "X" TO O-T (1).
           MOVE "Y" TO O-T (2).
           GOBACK.
       END FUNCTION UEVODO.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UEVSTR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-T TYPEDEF STRONG.
          05 T-A PIC 9(2).
          05 T-B PIC X(2).
       01 L-R TYPE L-T.
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           MOVE 12 TO T-A OF L-R.
           MOVE "AB" TO T-B OF L-R.
           GOBACK.
       END FUNCTION UEVSTR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UEVERY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION UEVFLT
           FUNCTION UEVBOOL
           FUNCTION UEVBIT
           FUNCTION UEVIDX
           FUNCTION UEVPNUL
           FUNCTION UEVPSET
           FUNCTION UEVRED
           FUNCTION UEVODO
           FUNCTION UEVSTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FIX PIC 9(4)V99.
       01 WS-B PIC 1(4).
       01 WS-TBL.
          05 WS-EL PIC 9(2) OCCURS 5 INDEXED BY WS-IX.
       01 WS-DI USAGE INDEX.
       01 WS-RED.
          05 WS-RA PIC X(4).
          05 WS-RB REDEFINES WS-RA PIC 9(4).
       01 WS-ANY PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE WS-FIX = FUNCTION UEVFLT(3).
           DISPLAY "FLT=" WS-FIX.
           MOVE FUNCTION UEVBOOL(3) TO WS-B.
           DISPLAY "BOOL=" WS-B.
           COMPUTE WS-B = B-NOT FUNCTION UEVBOOL(3).
           DISPLAY "NOT=" WS-B.
           COMPUTE WS-B = FUNCTION UEVBOOL(3) B-AND B"1100".
           DISPLAY "AND=" WS-B.
           IF FUNCTION UEVBIT(3) DISPLAY "BIT=TRUE"
               ELSE DISPLAY "BIT=FALSE".
           SET WS-IX TO 3.
           SET WS-DI TO WS-IX.
           IF FUNCTION UEVIDX(1) = WS-DI DISPLAY "IDX=EQ"
               ELSE DISPLAY "IDX=NE".
           IF FUNCTION UEVPNUL(1) = NULL DISPLAY "PNUL=NULL"
               ELSE DISPLAY "PNUL=SET".
           IF FUNCTION UEVPSET(1) = NULL DISPLAY "PSET=NULL"
               ELSE DISPLAY "PSET=SET".
           MOVE FUNCTION UEVRED(1) TO WS-RED.
           DISPLAY "RED=" WS-RA " " WS-RB.
           MOVE FUNCTION UEVODO(1) TO WS-ANY.
           DISPLAY "ODO=[" WS-ANY "]".
           DISPLAY "STR=" FUNCTION UEVSTR(1).
           GOBACK.
       END PROGRAM UEVERY.
*>--- test
*> id: pb3586-function-returning-usage-bit-85
*> rules: [GR-8.4.3.2.4-1, GR-15.2-2]
*> portable: unverified
*>---
      *> kb/Work PB3586 - the negative of pb3586_function_returning_usage_bit: a user-defined function whose RETURNING
      *> item is PIC 1(8) USAGE BIT. Both the FUNCTION-ID paragraph (ISO 11.5) and the boolean data (ISO 8.5.2.5 Boolean
      *> category) are COBOL-2002 introductions; COBOL-85 has neither, so the gate names the edition.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB3586N.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9.
       01 L-R PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           MOVE B"00001010" TO L-R.
           GOBACK.
       END FUNCTION PB3586N.
*>--- test
*> id: pb3586_function_returning_usage_bit
*> rules: [GR-8.4.3.2.4-1, GR-15.2-2]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3586 - ISO 8.4.3.2.4 GR1: "the description, class, and category of the temporary data item is that
      *> specified by the description in the linkage section of the item specified in the RETURNING phrase of the
      *> procedure division header of the function prototype", and 14.6.5: "The result of the execution of a program,
      *> function, or method that specifies a RETURNING phrase in its procedure division header, is the content of the
      *> data item referenced by that RETURNING phrase". A RETURNING item described PIC 1(n) USAGE BIT therefore
      *> delivers all n boolean positions it holds to the caller (the same function without USAGE BIT already did; the
      *> bit form delivered a single position, so the caller read all zeros).
      *>
      *> DERIVATION. PB3586F8 moves the boolean literal B"00001010" to its 8-position RETURNING item, PB3586F12 moves
      *> B"101010101111" to its 12-position one (more than one storage character, not a multiple of eight), and the
      *> called program PB3586S moves B"01010101" to its RETURNING item. A boolean MOVE of equal length copies the
      *> positions unchanged, so each receiver, each DISPLAY and the relation condition hold exactly those positions.
      *> Each leg fails alone: F8-ITEM and F12-ITEM (the function result moved to a USAGE BIT receiver), F8-DISP (to a
      *> display-usage boolean receiver), F8-DIRECT (the function-identifier as a DISPLAY operand), F8-EQ (a boolean
      *> relation condition) and CALL-RET (the CALL ... RETURNING twin of the same boundary).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB3586F8.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9.
       01 L-R PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           MOVE B"00001010" TO L-R.
           GOBACK.
       END FUNCTION PB3586F8.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB3586F12.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9.
       01 L-R PIC 1(12) USAGE BIT.
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           MOVE B"101010101111" TO L-R.
           GOBACK.
       END FUNCTION PB3586F12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3586MAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB3586F8
           FUNCTION PB3586F12.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B8   PIC 1(8) USAGE BIT.
       01 B8D  PIC 1(8).
       01 B12  PIC 1(12) USAGE BIT.
       01 BC   PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION.
           MOVE FUNCTION PB3586F8(3) TO B8
           DISPLAY "F8-ITEM=" B8
           MOVE FUNCTION PB3586F8(3) TO B8D
           DISPLAY "F8-DISP=" B8D
           MOVE FUNCTION PB3586F12(3) TO B12
           DISPLAY "F12-ITEM=" B12
           DISPLAY "F8-DIRECT=" FUNCTION PB3586F8(3)
           IF FUNCTION PB3586F8(3) = B"00001010"
               DISPLAY "F8-EQ=YES"
           ELSE
               DISPLAY "F8-EQ=NO"
           END-IF
           CALL "PB3586S" RETURNING BC
           DISPLAY "CALL-RET=" BC
           GOBACK.
       END PROGRAM PB3586MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3586S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-R PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION RETURNING L-R.
       P.
           MOVE B"01010101" TO L-R.
           GOBACK.
       END PROGRAM PB3586S.
*>--- test
*> id: pb1932_property_argument_order
*> rules: [GR-8.4.3.2.4-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1932 -- an object property written as a FUNCTION ARGUMENT
      *> is evaluated in its place in the left-to-right argument order.
      *> ISO 8.4.3.2.4 GR2: a function's arguments "are evaluated
      *> individually in the order specified in the list of arguments,
      *> from left to right".  ISO 8.4.3.9.4 GR1: a property used as a
      *> sending item is temp-1, whose value "is determined as though the
      *> associated get property method were invoked" -- so the GET IS that
      *> argument's evaluation.  Here the GET of P adds 1 to the EXTERNAL
      *> counter CNT (shared with the main program, 13.18.22.1) and returns
      *> it; CNT is reset to 0 before each line.
      *> The GET used to run ahead of every argument of the statement, so an
      *> argument to the LEFT of P read the incremented CNT (each line 2).
      *>  1 = 1   SUM(CNT, P OF A): CNT is evaluated first (0), then the
      *>          GET (1); 0 + 1.
      *>  2 = 1   SUM(CNT, MAX(P OF A, 0)): the same order one function deep.
      *>  3 = 2   SUM(P OF A, CNT): the GET is first (1), then CNT (1).
      *>  4 = 1   the user function P1932F(CNT + 0, P OF A): the expression
      *>          argument is evaluated (0) before the GET (1); 0 + 1.
      *>  5 = 2   P1932F(CNT, P OF A): CNT is an identifier "permitted as a
      *>          receiving operand", so it is passed BY REFERENCE (8.4.3.2.4
      *>          GR5 a)) and its value is "made available to the activated
      *>          function at the time control is transferred" (GR6 a)) --
      *>          after the GET has run: 1 + 1.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P1932F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(4).
       01 Y PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING X Y RETURNING R.
       MAIN.
           COMPUTE R = X + Y.
       END FUNCTION P1932F.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1932AO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P1932C
           PROPERTY P
           FUNCTION P1932F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(4) EXTERNAL.
       01 A   USAGE OBJECT REFERENCE P1932C.
       01 W   PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE P1932C "NEW" RETURNING A.
           MOVE 0 TO CNT.
           COMPUTE W = FUNCTION SUM(CNT, P OF A).
           DISPLAY "1=" W.
           MOVE 0 TO CNT.
           COMPUTE W = FUNCTION SUM(CNT, FUNCTION MAX(P OF A, 0)).
           DISPLAY "2=" W.
           MOVE 0 TO CNT.
           COMPUTE W = FUNCTION SUM(P OF A, CNT).
           DISPLAY "3=" W.
           MOVE 0 TO CNT.
           COMPUTE W = FUNCTION P1932F(CNT + 0, P OF A).
           DISPLAY "4=" W.
           MOVE 0 TO CNT.
           COMPUTE W = FUNCTION P1932F(CNT, P OF A).
           DISPLAY "5=" W.
           GOBACK.
       END PROGRAM PB1932AO.

       IDENTIFICATION DIVISION.
       CLASS-ID. P1932C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(4) EXTERNAL.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY P.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9(4).
       PROCEDURE DIVISION RETURNING LK-R.
       MAIN.
           ADD 1 TO CNT.
           MOVE CNT TO LK-R.
       END METHOD.
       END OBJECT.
       END CLASS P1932C.
*>--- test
*> id: udf_arg_order
*> rules: [GR-8.4.3.2.4-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 8.4.3.2.4 GR2: "At the time reference is made to a function, its arguments are evaluated
      *> individually in the order specified in the list of arguments, from left to right. An argument being
      *> evaluated may itself be a function-identifier or may be an expression containing function-identifiers."
      *> GR1 makes the user-defined function and the intrinsic function the same kind of function-identifier,
      *> so one rule orders both. GR6a: the values of argument-1 are made available to the activated function
      *> "at the time control is transferred" - a BY REFERENCE identifier designates the caller's storage and
      *> is read there, so a change to that storage during the activation is visible to the argument on its
      *> left. 13.7.3 SR5 forbids a function to store into its formal parameter, so each function below
      *> changes the argument's storage through the EXTERNAL item both programs describe (WS-A, WS-I, WS-S,
      *> WS-BA); the formal, which occupies that same storage (14.2.3 GR8), reads the new value.
      *> Each leg fails if an earlier argument's value is read AFTER a later argument's activation changed it:
      *>   EXPR  - an arithmetic expression (BY CONTENT) to the left of an activation that changes its operand:
      *>           WS-A + 0 is evaluated first, 4, so the result is 4 * 1000 + 10 = 4010 (not 5010).
      *>   INTR  - an intrinsic function whose first argument is that data item: SUM(4, 10) = 14 (not 15).
      *>   NEST  - an intrinsic function nested as the first argument: MAX(4, 1) = 4 so 4010 (not 5010).
      *>   REF   - a BY REFERENCE identifier names the storage, so the function's store is seen: 5010.
      *>   VAL   - a BY VALUE formal: the value is taken at the argument, 5 * 10 + 10 = 60 (not 70).
      *>   SUB   - a subscripted identifier: WS-E (1) = 7 is the value, so 7 * 10 + 5 = 75 (not 85).
      *>   ORD   - alphanumeric arguments: the first WS-S is ABCD, the second QQQQ, the third is read after
      *>           UAOCHG stored ZZZZ; the least is the first, so ORD-MIN = 1 (not 2, the QQQQ it is without).
      *>   BOOL  - a boolean expression argument (8.8.2): WS-BA B-AND WS-BB is B"1" when it is evaluated, before
      *>           UAOCLR stores B"0" into WS-BA, so the activated function sees B"1" and answers 1 (not 0).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UAOF2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-Y PIC 9(4).
       01 L-R PIC 9(8).
       PROCEDURE DIVISION USING L-X L-Y RETURNING L-R.
       P.
           COMPUTE L-R = L-X * 1000 + L-Y.
           GOBACK.
       END FUNCTION UAOF2.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UAOVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-Y PIC 9(4).
       01 L-R PIC 9(8).
       PROCEDURE DIVISION USING BY VALUE L-X L-Y RETURNING L-R.
       P.
           COMPUTE L-R = L-X * 10 + L-Y.
           GOBACK.
       END FUNCTION UAOVAL.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UAOBMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(4) EXTERNAL.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           ADD 1 TO WS-A.
           COMPUTE L-R = L-X * 2.
           IF L-R < 10 MOVE 5 TO L-R END-IF.
           GOBACK.
       END FUNCTION UAOBMP.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UAOBMI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-I PIC 9(4) EXTERNAL.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           ADD 1 TO WS-I.
           COMPUTE L-R = L-X * 2.
           IF L-R < 10 MOVE 5 TO L-R END-IF.
           GOBACK.
       END FUNCTION UAOBMI.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UAOCHG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-S PIC X(4) EXTERNAL.
       LINKAGE SECTION.
       01 L-X PIC X(4).
       01 L-R PIC X(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           MOVE "ZZZZ" TO WS-S.
           MOVE "QQQQ" TO L-R.
           GOBACK.
       END FUNCTION UAOCHG.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UAOCLR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-BA PIC 1 EXTERNAL.
       LINKAGE SECTION.
       01 L-X PIC 1.
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           MOVE B"0" TO WS-BA.
           MOVE 5 TO L-R.
           GOBACK.
       END FUNCTION UAOCLR.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UAOBOOL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-P PIC 1.
       01 L-Y PIC 9(4).
       01 L-R PIC 9(8).
       PROCEDURE DIVISION USING L-P L-Y RETURNING L-R.
       P.
           IF L-P MOVE 1 TO L-R ELSE MOVE 0 TO L-R.
           GOBACK.
       END FUNCTION UAOBOOL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UARGORD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION UAOF2
           FUNCTION UAOVAL
           FUNCTION UAOBMP
           FUNCTION UAOBMI
           FUNCTION UAOCHG
           FUNCTION UAOCLR
           FUNCTION UAOBOOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(4) EXTERNAL.
       01 WS-I PIC 9(4) EXTERNAL.
       01 WS-T.
          05 WS-E PIC 9(4) OCCURS 3.
       01 WS-S PIC X(4) EXTERNAL.
       01 WS-R PIC 9(8).
       01 WS-BA PIC 1 EXTERNAL.
       01 WS-BB PIC 1.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 4 TO WS-A.
           COMPUTE WS-R = FUNCTION UAOF2(WS-A + 0,
               FUNCTION UAOBMP(WS-A)).
           DISPLAY "EXPR=" WS-R " A=" WS-A.
           MOVE 4 TO WS-A.
           COMPUTE WS-R = FUNCTION SUM(WS-A, FUNCTION UAOBMP(WS-A)).
           DISPLAY "INTR=" WS-R " A=" WS-A.
           MOVE 4 TO WS-A.
           COMPUTE WS-R = FUNCTION UAOF2(FUNCTION MAX(WS-A, 1),
               FUNCTION UAOBMP(WS-A)).
           DISPLAY "NEST=" WS-R " A=" WS-A.
           MOVE 4 TO WS-A.
           COMPUTE WS-R = FUNCTION UAOF2(WS-A, FUNCTION UAOBMP(WS-A)).
           DISPLAY "REF=" WS-R " A=" WS-A.
           MOVE 4 TO WS-A.
           COMPUTE WS-R = FUNCTION UAOVAL(WS-A + 1,
               FUNCTION UAOBMP(WS-A)).
           DISPLAY "VAL=" WS-R " A=" WS-A.
           MOVE 1 TO WS-I.
           MOVE 7 TO WS-E (1).
           MOVE 8 TO WS-E (2).
           COMPUTE WS-R = FUNCTION UAOVAL(WS-E (WS-I),
               FUNCTION UAOBMI(WS-I)).
           DISPLAY "SUB=" WS-R " I=" WS-I.
           MOVE "ABCD" TO WS-S.
           COMPUTE WS-R = FUNCTION ORD-MIN(WS-S,
               FUNCTION UAOCHG(WS-S), WS-S).
           DISPLAY "ORD=" WS-R " S=" WS-S.
           MOVE B"1" TO WS-BA.
           MOVE B"1" TO WS-BB.
           COMPUTE WS-R = FUNCTION UAOBOOL(WS-BA B-AND WS-BB,
               FUNCTION UAOCLR(WS-BA)).
           DISPLAY "BOOL=" WS-R " BA=" WS-BA.
           GOBACK.
       END PROGRAM UARGORD.
*>--- test
*> id: pb1100_class_repository_function_program
*> rules: [GR-8.4.3.2.4-3, GR-12.3.8.4-12]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:12.3.4 GR1 + §2023:12.3.8.4 GR10/GR12 - a CLASS definition's
      *> REPOSITORY reaches its methods (kb/Work PB1100)
      *> RULE §2023:12.3.4 GR1: "The entries explicitly or implicitly
      *>   specified in the configuration section of a source unit that
      *>   contains other source units apply to each directly or
      *>   indirectly contained source unit."
      *>   cite.py --check 12.3.4 "apply to each directly or indirectly
      *>   contained source unit" -> OK §2023:12.3.4 GR1
      *> RULE §2023:12.3.8.4 GR12: "Within the scope of the containing
      *>   environment division, a reference to function-prototype-
      *>   name-1 is a reference to a user-defined function".
      *>   cite.py --check 12.3.8.4 "a reference to function-prototype-
      *>   name-1 is a reference to a user-defined function" -> OK
      *>   §2023:12.3.8.4 GR12
      *> RULE §2023:12.3.8.4 GR10: "Program-prototype-name-1 is the name of
      *>   a program prototype that may be used throughout the scope of
      *>   the containing environment division."
      *>   cite.py --check 12.3.8.4 "Program-prototype-name-1 is the name
      *>   of a program prototype that may be used throughout the scope
      *>   of the containing environment division" -> OK §2023:12.3.8.4 GR10
      *> §2023:12.3.3 SR3 bars the REPOSITORY paragraph only in a FACTORY or
      *>   OBJECT paragraph, and SR2 bars a configuration section in a
      *>   method, so the CLASS-ID's own environment division is the
      *>   one that carries it (cite.py --check 12.3.3 "The SOURCE-
      *>   COMPUTER, OBJECT-COMPUTER, and REPOSITORY paragraphs shall not
      *>   be specified in a factory definition or an instance
      *>   definition" -> OK §2023:12.3.3 SR3).
      *> SET-UP: PB1100D doubles its argument. Class PB1100C's
      *>   REPOSITORY names FUNCTION PB1100D and PROGRAM PB1100S (adds
      *>   100 to its argument). The FACTORY method FTWICE and the
      *>   OBJECT method OTWICE reference PB1100D; the FACTORY method
      *>   FCALL calls PB1100S by its program-prototype-name.
      *> EXPECTED OUTPUT, DERIVED:
      *>   F=0043  FTWICE: PB1100D(21) + 1 = 42 + 1.
      *>   O=0010  OTWICE on a new object: PB1100D(5) = 10.
      *>   C=0121  FCALL: CALL PB1100S USING X adds 100 to X (21, by
      *>           reference) and returns X: 121.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1100P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1100C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-R PIC 9(4) VALUE 0.
       01 W-N PIC 9(4) VALUE 21.
       01 W-M PIC 9(4) VALUE 5.
       01 W-O USAGE OBJECT REFERENCE PB1100C.
       PROCEDURE DIVISION.
       P-MAIN.
           INVOKE PB1100C "FTWICE" USING W-N RETURNING W-R
           DISPLAY "F=" W-R
           INVOKE PB1100C "NEW" RETURNING W-O
           INVOKE W-O "OTWICE" USING W-M RETURNING W-R
           DISPLAY "O=" W-R
           INVOKE PB1100C "FCALL" USING W-N RETURNING W-R
           DISPLAY "C=" W-R
           GOBACK.
       END PROGRAM PB1100P.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB1100D.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING N RETURNING R.
       P-MAIN.
           COMPUTE R = N * 2
           GOBACK.
       END FUNCTION PB1100D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1100S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       PROCEDURE DIVISION USING N.
       P-MAIN.
           ADD 100 TO N
           GOBACK.
       END PROGRAM PB1100S.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1100C INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           FUNCTION PB1100D
           PROGRAM PB1100S.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. FTWICE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING X RETURNING R.
       P-MAIN.
           COMPUTE R = FUNCTION PB1100D(X) + 1.
       END METHOD FTWICE.
       METHOD-ID. FCALL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING X RETURNING R.
       P-MAIN.
           CALL PB1100S USING X
           MOVE X TO R.
       END METHOD FCALL.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. OTWICE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING X RETURNING R.
       P-MAIN.
           MOVE FUNCTION PB1100D(X) TO R.
       END METHOD OTWICE.
       END OBJECT.
       END CLASS PB1100C.
*>--- test
*> id: pb3760_function_parenthesized_literal_group_formal_refused
*> rules: [GR-8.4.3.2.4-5]
*> portable: unverified
*>---
*> kb/Work PB3760, the user-defined function lane of pb3760_parenthesized_literal_group_formal_refused. The manner
*> of passing a function argument is decided by what the argument IS:
*>   cite.py --check 8.4.3.2.4 "BY CONTENT is assumed when the BY REFERENCE phrase is specified or implied for the corresponding formal parameter and argument-1 is a literal, an arithmetic expression"
*>   -> OK  8.4.3.2.4 5)  (General rules)
*> (3) is an arithmetic expression ("an arithmetic expression enclosed in parentheses", 8.8.1.1), so 8.4.3.2.3 SR13
*> asks 14.8.2.2 rule 2's MOVE question of it opposite the group formal LX, and an arithmetic expression is no MOVE
*> sender: refused (COBOL2470). The function-argument binder used to map the bound (3) back to the literal 3.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB3760CF.
DATA DIVISION.
LINKAGE SECTION.
01 LX.
   05 LXA PIC X(4).
01 LR PIC 9.
PROCEDURE DIVISION USING LX RETURNING LR.
    MOVE 1 TO LR
    GOBACK.
END FUNCTION PB3760CF.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3760C.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION PB3760CF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R PIC 9.
PROCEDURE DIVISION.
MAIN.
    MOVE FUNCTION PB3760CF((3)) TO R
    STOP RUN.
END PROGRAM PB3760C.
*>--- test
*> id: pb1422_function_argument_exception_no_activation
*> rules: [GR-8.4.3.2.4-6]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB1422 - the evaluation of a user-defined function's
      *> arguments precedes its activation, and an exception condition
      *> raised there stops the activation.
      *> RULE (8.4.3.2.4 GR6 a): "Each argument-1 is evaluated at the
      *> beginning of the evaluation of the function-identifier. If an
      *> exception condition exists, no function is activated and
      *> execution proceeds as specified in General rule 6f."
      *> GR6 f): "If an exception condition exists, any declarative or
      *> WHEN phrase of a PERFORM statement that is associated with that
      *> exception condition is executed. Execution then proceeds as
      *> defined for the exception condition and execution of the
      *> declarative" - here RESUME AT NEXT STATEMENT (14.9.33).
      *> The argument WA / WB divides by zero (EC-SIZE-ZERO-DIVIDE, on by
      *> the directive), the declarative runs and resumes after the
      *> COMPUTE: FACT never prints ACTIVATED and R keeps its value 7.
      *> With WB = 3 the argument is 5 / 3 = 1 (the no-ROUNDED store of
      *> 14.8.2.3.3 rule 2 a into PIC S9(4)), FACT activates, R = 1.
       >>TURN EC-SIZE-ZERO-DIVIDE CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB1422FACT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG1 PIC S9(4).
       01 RES PIC S9(4).
       PROCEDURE DIVISION USING ARG1 RETURNING RES.
           DISPLAY "ACTIVATED"
           MOVE ARG1 TO RES
           GOBACK.
       END FUNCTION PB1422FACT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1422FARG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB1422FACT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WA PIC S9(4) VALUE 5.
       01 WB PIC S9(4) VALUE 0.
       01 R  PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ZERO-DIVIDE.
       D1A.
           DISPLAY "DECL"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
           DISPLAY "START"
           COMPUTE R = FUNCTION PB1422FACT(WA / WB)
           DISPLAY "R=" R
           MOVE 3 TO WB
           COMPUTE R = FUNCTION PB1422FACT(WA / WB)
           DISPLAY "R=" R
           STOP RUN.
*>--- test
*> id: pb971_function_arg_omitted
*> rules: [GR-8.4.3.2.4-8]
*> accept: [2014]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB971 - ISO 8.4.3.2.4 GR8: "If a parameter for which the
      *> omitted-argument condition is true is referenced in an activated
      *> function, except as an argument or in the omitted-argument condition,
      *> the EC-FUNCTION-ARG-OMITTED exception condition is set to exist and the
      *> results of the execution of the function are undefined." The name is
      *> the FUNCTION one - never EC-PROGRAM-ARG-OMITTED - because the rule is
      *> keyed to the kind of the activated element. Both references below (X,
      *> and G1 under the group formal G) raise it; the function's own
      *> declarative reports each and RESUME AT NEXT STATEMENT abandons the
      *> interrupted MOVE, so R keeps "XOMT" from the IS OMITTED test, which
      *> raises nothing. The second activation supplies both arguments.
      >>TURN EC-FUNCTION-ARG-OMITTED CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P971FN.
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
           USE AFTER EXCEPTION CONDITION EC-FUNCTION-ARG-OMITTED.
       H-P.
           ADD 1 TO N
           DISPLAY "  F-CAUGHT " N "=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           MOVE "----" TO R
           IF X IS OMITTED MOVE "XOMT" TO R END-IF
           MOVE X TO R
           MOVE G1 TO R
           GOBACK.
       END FUNCTION P971FN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P971FM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION P971FN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       01 WA PIC X(4) VALUE "ABCD".
       01 WG PIC X(4) VALUE "GHIJ".
       PROCEDURE DIVISION.
           MOVE FUNCTION P971FN(OMITTED, OMITTED) TO W
           DISPLAY "W=[" W "]"
           MOVE FUNCTION P971FN(WA, WG) TO W
           DISPLAY "W=[" W "]"
           STOP RUN.
       END PROGRAM P971FM.
*>--- test
*> id: pb10-inspect-fn-replacing
*> rules: [SR-8.4.3.2.3-1]
*> portable: unverified
*>---
*> PB10 - a FUNCTION-IDENTIFIER as INSPECT identifier-1 in Format 2 (REPLACING).
*> 8.4.3.1.2 Format 1 makes a function-identifier an IDENTIFIER, so INSPECT identifier-1 admits one - but only
*> where it is SENDING. 14.9.22.4 GR1 concedes only that "for purposes of determining its length, identifier-1
*> is treated as a sending data item", a SCOPED concession that would be unnecessary if it were generally
*> sending. GR7 replaces matched characters IN identifier-1, so it is a RECEIVING operand.
*> 8.4.3.2.3 SR1: "A function-identifier shall not be specified as a receiving operand."
*> The SENDING format (Format 1, TALLYING only) IS legal and is pinned by the positive golden
*> conformance:cases/8.4.3.1-Identifier/pb10_function_identifier_sending.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB10INSP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-X PIC X(11) VALUE "hello world".
01 N PIC 9(3) VALUE 0.
PROCEDURE DIVISION.
MAIN.
    INSPECT FUNCTION UPPER-CASE(WS-X) REPLACING ALL "O" BY "0"
    STOP RUN.
*>--- test
*> id: pb1418-function-by-value-index
*> rules: [SR-8.4.3.2.3-10]
*> portable: unverified
*>---
      *> kb/Work PB1418 - ISO 8.4.3.2.3 SR10: "If function-prototype-name-1
      *> or function-pointer-name-1 is specified and the formal parameter
      *> corresponding to argument-1 is specified with a BY VALUE phrase,
      *> argument-1 shall be of class numeric, object, or pointer."
      *> 13.18.60.4 GR10: "The class and category of an index data item
      *> are index." WI is USAGE INDEX -> COBOL1554. (Before the fix
      *> the screen tested the item's storage category, numeric, and the
      *> function ran.)
      *> cite.py --check 8.4.3.2.3 "argument-1 shall be of class numeric,
      *>   object, or pointer" -> OK  8.4.3.2.3 10)  (Syntax rules)
      *> cite.py --check 13.18.60.4 "The class and category of an index
      *>   data item are index" -> OK  13.18.60.4 10)  (General rules)
       IDENTIFICATION DIVISION.
       FUNCTION-ID. N1418IF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC S9(9) BINARY.
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE L-X RETURNING L-R.
           MOVE L-X TO L-R
           GOBACK.
       END FUNCTION N1418IF.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1418IM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION N1418IF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WI USAGE INDEX.
       01 WR PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE WR = FUNCTION N1418IF(WI)
           DISPLAY "I=" WR
           STOP RUN.
       END PROGRAM N1418IM.
