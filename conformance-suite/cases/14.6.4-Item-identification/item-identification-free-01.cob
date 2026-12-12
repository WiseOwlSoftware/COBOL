*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1123_locale_current_at_editing
*> rules: [GR-14.6.4-1]
*> accept: [2014]
*> portable: unverified
*> main: yes
*>---
      *> PB1123 / GR-14.6.4-1 - ISO 14.6.4 lists "1) locale identification" first in the item identification of an
      *>   identifier, and 14.6.6 r6 says what that identification yields for an edited item: "For a data item
      *>   described with a LOCALE phrase, if a locale-name is specified, locale category LC_MONETARY in that
      *>   locale is used for editing and de-editing of the data item. If a locale-name is not specified, category
      *>   LC_MONETARY in the locale current at the time of editing or de-editing is used."
      *>   (cite.py --check 14.6.6 -> OK 6) and 9); 14.6.4 -> OK 1))
      *> So an item with NO locale-name uses the locale in force WHEN IT IS EDITED, and editing a receiving item
      *> happens after the identifier's subscript (item identification) has been evaluated. A function in the
      *> subscript that switches the locale (a callee's SET LOCALE stands for the run unit, 14.6.6 r9) therefore
      *> changes the locale the edit uses: the locale is not captured at the start of the identifier.
      *> L1 - under the en-US locale the edited value is 1,234.50 (',' grouping, '.' decimal separator).
      *> L2 - MOVE N TO A(FUNCTION SWLOC): SWLOC switches LC_MONETARY to de-DE and returns 1; A(1) is edited
      *>      afterwards, in de-DE: 1.234,50.  Both are shown trimmed so the answer does not depend on how the
      *>      implementor aligns the edited result inside SIZE.
      *>
      *>   L1=1,234.50
      *>   L2=1.234,50
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB1123SWLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE GER IS "de-DE".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           SET LOCALE LC_MONETARY TO GER
           MOVE 1 TO R
           GOBACK.
       END FUNCTION PB1123SWLOC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1123LOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE ENG IS "en-US".
       REPOSITORY.
           FUNCTION PB1123SWLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LOC-TAB.
           05 A PIC ZZZZ9.99 LOCALE SIZE IS 12 OCCURS 2.
       01 N PIC 9(5)V99 VALUE 1234.50.
       PROCEDURE DIVISION.
           SET LOCALE LC_MONETARY TO ENG
           MOVE N TO A(1)
           DISPLAY "L1=" FUNCTION TRIM(A(1))
           MOVE N TO A(FUNCTION PB1123SWLOC)
           DISPLAY "L2=" FUNCTION TRIM(A(1))
           STOP RUN.
       END PROGRAM PB1123LOC.
*>--- test
*> id: l1_item_ident_oo_before_refmod
*> rules: [GR-14.6.4-3, GR-14.6.4-5]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.6.4 3) 5) — inline method invocation and object property evaluation precede reference modification (7)
      *> RULE (§2023:14.6.4, cite.py OK 3) and 5)): "The item identification
      *> steps that are applicable to that identifier are evaluated in the
      *> following order: ... 3) inline method invocation ... 5) object
      *> property evaluation ... 7) reference modification". Also "If a
      *> step in the evaluation of an identifier requires evaluation of
      *> another identifier or an arithmetic expression, that evaluation
      *> is done in full before proceeding to the next step." Agrees with
      *> §2023:8.4.3.1.4 1) e) / d) before g) "a reference modifier applies to
      *> the identifier on the left" (cite.py OK).
      *> INSTRUMENT: the EXTERNAL counter L1IID-K. The factory method GETV
      *> and the get property method PV each CALL L1IIDBMP (K += 1) and
      *> return "wxyz"; the user function L1IIDCTR does K += 1 and returns
      *> the new K. The leftmost position of the reference modifier is
      *> FUNCTION L1IIDCTR, so it reads K AFTER whatever ran before it.
      *> DERIVATION, line 1 (rule 3): K=0. Step 3 runs GETV first: K=1.
      *>   Step 7 then evaluates the modifier: L1IIDCTR -> K=2, returns 2.
      *>   "wxyz"(2:1) = "x"; MOVE to X PIC X(4) pads -> "x   ".
      *>   -> METHOD X=x   |K=2
      *>   (Wrong order would give L1IIDCTR=1 first -> "w", K=2.)
      *> DERIVATION, line 2 (rule 5): identical with the property get
      *>   -> PROPERTY X=x   |K=2
      *> EDITION: OO, user-defined functions and properties are 2002+;
      *> placed at the introducing edition 2002 (identical at 2014/2023).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. L1IIDCTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L1IID-K PIC 9 EXTERNAL.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           ADD 1 TO L1IID-K.
           MOVE L1IID-K TO R.
           GOBACK.
       END FUNCTION L1IIDCTR.
       IDENTIFICATION DIVISION.
       CLASS-ID. L1IIDCLS.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           CALL "L1IIDBMP".
           MOVE "wxyz" TO R.
           GOBACK.
       END METHOD GETV.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET PROPERTY PV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           CALL "L1IIDBMP".
           MOVE "wxyz" TO R.
           GOBACK.
       END METHOD.
       END FACTORY.
       END CLASS L1IIDCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1IIDMN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1IIDCLS
           FUNCTION L1IIDCTR
           PROPERTY PV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L1IID-K PIC 9 EXTERNAL.
       01 X PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 0 TO L1IID-K.
           MOVE L1IIDCLS :: "GETV" (FUNCTION L1IIDCTR : 1) TO X.
           DISPLAY "METHOD X=" X "|K=" L1IID-K.
           MOVE 0 TO L1IID-K.
           MOVE PV OF L1IIDCLS (FUNCTION L1IIDCTR : 1) TO X.
           DISPLAY "PROPERTY X=" X "|K=" L1IID-K.
           GOBACK.
       END PROGRAM L1IIDMN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1IIDBMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L1IID-K PIC 9 EXTERNAL.
       PROCEDURE DIVISION.
           ADD 1 TO L1IID-K.
           GOBACK.
       END PROGRAM L1IIDBMP.
*>--- test
*> id: pb1123_odo_length_before_refmod
*> rules: [GR-14.6.4-6]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB1123 (reference-modified ODO group arm) - ISO 14.6.4: item identification is the ordered list
      *>   "6) length evaluation for an occurs-depending group item  7) reference modification", and the
      *>   evaluation of each step is done in full before the next. (cite.py --check 14.6.4 -> OK, items 6 and 7.)
      *> G is an OCCURS 1 TO 9 DEPENDING ON N group holding "ZZZZZ" with N = 5 (the rest "-"). In
      *> G(FUNCTION SETN(9):) the function SETN stores 9 into N as a side effect and returns 1. The length of G
      *> is evaluated at step 6, BEFORE the reference modifier's function runs at step 7, so G is 5 positions
      *> long when identified and G(1:) is "ZZZZZ" - not the 9-position "ZZZZZ----" that reading N after the
      *> function ran gives.
      *>
      *>   X=ZZZZZ
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB1123SETN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 EXTERNAL.
       LINKAGE SECTION.
       01 V PIC 9.
       01 R PIC 9.
       PROCEDURE DIVISION USING V RETURNING R.
           MOVE V TO N
           MOVE 1 TO R
           GOBACK.
       END FUNCTION PB1123SETN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1123ODO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB1123SETN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 EXTERNAL.
       01 G.
          05 GE PIC X OCCURS 1 TO 9 DEPENDING ON N.
       01 X PIC X(9).
       PROCEDURE DIVISION.
           MOVE 9 TO N
           MOVE ALL "-" TO G
           MOVE 5 TO N
           MOVE "ZZZZZ" TO G
           MOVE G(FUNCTION PB1123SETN(9):) TO X
           DISPLAY "X=" X
           GOBACK.
       END PROGRAM PB1123ODO.
*>--- test
*> id: pb1123_unstring_string_item_identification_once
*> rules: [GR-14.6.4-7]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB1123 (UNSTRING and STRING arms) - ISO 14.6.4 7): "the identifiers within a statement are evaluated in
      *>   left to right order as the first operation of the execution of that statement."
      *>   (cite.py --check 14.6.4 -> OK 7))  14.9.48.4 (UNSTRING) and 14.9.43.4 (STRING) state no other timing,
      *>   unlike MOVE (14.9.25.4 GR1) or SET, so every subscript of the statement is evaluated BEFORE the first
      *>   store: a subscript that names an EARLIER receiver of the same statement keeps the value it had at the
      *>   start of the statement.
      *> U1 - UNSTRING "3,QQ,RR" INTO I UE(I): the first area stores 3 into I, the second area is UE(1) - I was 1
      *>      when UE(I) was identified - so UE(1) = "QQ" and the table reads QQ------.
      *> U2 - WITH POINTER PE(I) while I is the INTO receiver: the pointer item is PE(1), which receives the
      *>      pointer's final value 3 (the "3," consumed) => 03010101.
      *> U3 - DELIMITER IN DL(I) and COUNT IN CE(I) with I the INTO receiver: DL(1) holds the "," delimiter and
      *>      CE(1) the count 1 => DL = ",---" and CE = 1000.
      *> U4 - TALLYING IN TE(I) with I the INTO receiver: TE(1) is incremented once for the one area
      *>      acted upon => TE = 1000.
      *> S1 - STRING "3" INTO I WITH POINTER PE(I) with I the receiver: PE(1) (identified with I = 1)
      *>      receives the final pointer 2 => PE = 02010101 (PE(3) is not touched).
      *>
      *>   U1=QQ------
      *>   U2=03010101
      *>   U3=,--- 1000
      *>   U4=1000
      *>   S1=02010101
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1123UNS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 1.
       01 S PIC X(10) VALUE "3,QQ,RR".
       01 U.
          05 UE PIC X(2) OCCURS 4 VALUE "--".
       01 PT.
          05 PE PIC 99 OCCURS 4 VALUE 1.
       01 DT.
          05 DL PIC X OCCURS 4 VALUE "-".
       01 CT.
          05 CE PIC 9 OCCURS 4 VALUE 0.
       01 TL.
          05 TE PIC 9 OCCURS 4 VALUE 0.
       PROCEDURE DIVISION.
           UNSTRING S DELIMITED "," INTO I UE(I)
           DISPLAY "U1=" U
           MOVE 1 TO I
           UNSTRING S DELIMITED "," INTO I WITH POINTER PE(I)
           DISPLAY "U2=" PT
           MOVE 1 TO I
           UNSTRING S DELIMITED "," INTO I
              DELIMITER IN DL(I) COUNT IN CE(I)
           DISPLAY "U3=" DT " " CT
           MOVE 1 TO I
           UNSTRING S DELIMITED "," INTO I TALLYING IN TE(I)
           DISPLAY "U4=" TL
           MOVE 1 TO I
           MOVE 1 TO PE(1) PE(2) PE(3) PE(4)
           STRING "3" DELIMITED BY SIZE INTO I WITH POINTER PE(I)
           DISPLAY "S1=" PT
           GOBACK.
END PROGRAM PB1123UNS.
*>--- test
*> id: pb1123_returning_item_identification_once
*> rules: [GR-14.6.4-7, GR-14.9.23.4-7]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB1123 (CALL and INVOKE RETURNING arms) - ISO 14.9.23.4 GR7 a): "Arithmetic-expression-1,
      *>   boolean-expression-1, identifier-1, identifier-2, identifier-3, and identifier-5 are evaluated and item
      *>   identification is done for identifier-4 at the beginning of the execution of the INVOKE statement."
      *>   (cite.py --check 14.9.23.4 -> OK 7)); the CALL twin is 14.9.4.4 GR3 a).
      *> The method (program) adds 1 to its BY REFERENCE first argument I and returns 10 * its BY CONTENT
      *> second argument V = 5, so RETURNING T(I) delivers 50 into the occurrence identified at the START
      *> (T(1)); a store that re-evaluated I after the callee bumped it would land in T(2).
      *> C1 - CALL "BUMPP" USING I BY CONTENT V RETURNING T(I)  => I=0002 T1=0050 T2=0000 T3=0000
      *> I1 - INVOKE OBJ "BUMP" USING I BY CONTENT V RETURNING T(I)    => the same line.
      *>
      *>   C1=I=0002 T1=0050 T2=0000 T3=0000
      *>   I1=I=0002 T1=0050 T2=0000 T3=0000
       IDENTIFICATION DIVISION.
       CLASS-ID. CBUMP INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. BUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK PIC 9(4).
       01 LV PIC 9(4).
       01 LR PIC 9(4).
       PROCEDURE DIVISION USING LK LV RETURNING LR.
           ADD 1 TO LK
           COMPUTE LR = LV * 10.
       END METHOD BUMP.
       END OBJECT.
       END CLASS CBUMP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1123RET.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CBUMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE CBUMP.
       01 I PIC 9(4) VALUE 1.
       01 V PIC 9(4) VALUE 5.
       01 TT.
          05 T PIC 9(4) OCCURS 3 VALUE 0.
       PROCEDURE DIVISION.
           CALL "PB1123BUMPP" USING I BY CONTENT V RETURNING T(I)
           DISPLAY "C1=I=" I " T1=" T(1) " T2=" T(2) " T3=" T(3)
           MOVE 1 TO I
           MOVE 0 TO T(1) T(2) T(3)
           INVOKE CBUMP "NEW" RETURNING OBJ
           INVOKE OBJ "BUMP" USING I BY CONTENT V RETURNING T(I)
           DISPLAY "I1=I=" I " T1=" T(1) " T2=" T(2) " T3=" T(3)
           GOBACK.
       END PROGRAM PB1123RET.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1123BUMPP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK PIC 9(4).
       01 LV PIC 9(4).
       01 LR PIC 9(4).
       PROCEDURE DIVISION USING LK LV RETURNING LR.
           ADD 1 TO LK
           COMPUTE LR = LV * 10
           GOBACK.
       END PROGRAM PB1123BUMPP.
