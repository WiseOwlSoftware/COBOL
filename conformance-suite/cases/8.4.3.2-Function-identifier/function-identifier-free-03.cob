*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb5922-concat-integer-function-unsigned-2014
*> rules: [SR-8.4.3.2.3-12]
*> portable: unverified
*>---
      *> kb/Work PB5922 - a diagnostic at --std 2014 cites the rule of 2014. §2014:8.4.2.2.2 SR12: "An integer function other than the
      *> integer form of the ABS function shall not be specified where an unsigned integer is required."
      *>   cite.py: OK  §2014:8.4.2.2.2 SR12
      *> FUNCTION CONCAT's numeric argument must be an unsigned integer and FUNCTION INTEGER is an integer function that is
      *> not ABS, so COBOL1627 names the rule of 2014 (CONCAT itself begins in COBOL-2023, which the edition gate also says).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5922U14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(10).
       PROCEDURE DIVISION.
           MOVE FUNCTION CONCAT(FUNCTION INTEGER(3) "A") TO W
           STOP RUN.
*>--- test
*> id: pb1115_function_objref_conforming
*> rules: [SR-8.4.3.2.3-13, GR-14.8.2.3.2-1, GR-14.8.2.3.2-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1115 - a user-defined function's object-reference
      *> arguments meet ISO 14.8.2.3.2 (8.4.3.2.3 SR13 imports it), and a
      *> CONFORMING pair still compiles and crosses BY REFERENCE.
      *> RULE (8.4.3.2.3 SR13): "If function-prototype-name-1 or
      *> function-pointer-name-1 is specified, the rules for conformance
      *> specified in 14.8.2, Parameters and 14.8.3, Returning items,
      *> apply."
      *> RULE (14.8.2.3.2 rule 1): "If either the argument or the formal
      *> parameter is a universal object reference, the corresponding
      *> formal parameter or argument shall be a universal object
      *> reference."
      *> RULE (14.8.2.3.2 rule 3): "If either the argument or the formal
      *> parameter is described with an object-class-name, the
      *> corresponding formal parameter or argument shall be described
      *> with the same object-class-name, and the FACTORY and ONLY
      *> phrases shall be the same."
      *> cite.py --check 8.4.3.2.3 "the rules for conformance specified
      *>   in 14.8.2, Parameters and 14.8.3, Returning items, apply"
      *>   -> OK  8.4.3.2.3 13)  (Syntax rules)
      *> cite.py --check 14.8.2.3.2 "If either the argument or the
      *>   formal parameter is a universal object reference" -> OK
      *>   14.8.2.3.2 1)
      *> cite.py --check 14.8.2.3.2 "and the FACTORY and ONLY phrases
      *>   shall be the same" -> OK  14.8.2.3.2 3)
      *> Each function tests its formal and returns "OBJ " or "NULL";
      *> (13.7.3 SR5 forbids a function to store into its formal parameter,
      *> so none of them SETs its formal.)
      *> DERIVATION of every output line:
      *>  T: W-T (OBJECT REFERENCE P1115C) holds a new instance and meets
      *>     a formal with the same class-name and no ONLY on either side
      *>     (rule 3) -> conforming; BY REFERENCE (8.4.3.2.4 GR5 a), so
      *>     the function sees the object ("OBJ "). "T=OBJ ".
      *>  U: W-U is universal and so is the formal (rule 1); it holds the
      *>     same instance. "U=OBJ ".
      *>  O: W-O is OBJECT REFERENCE P1115C ONLY into a formal described
      *>     the same way, ONLY on both sides (rule 3); W-O is NULL.
      *>     "O=NULL".
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P1115T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P1115C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-O USAGE OBJECT REFERENCE P1115C.
       01 L-R PIC X(4).
       PROCEDURE DIVISION USING L-O RETURNING L-R.
           IF L-O = NULL MOVE "NULL" TO L-R ELSE MOVE "OBJ " TO L-R
           END-IF
           GOBACK.
       END FUNCTION P1115T.

       IDENTIFICATION DIVISION.
       FUNCTION-ID. P1115U.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-O USAGE OBJECT REFERENCE.
       01 L-R PIC X(4).
       PROCEDURE DIVISION USING L-O RETURNING L-R.
           IF L-O = NULL MOVE "NULL" TO L-R ELSE MOVE "OBJ " TO L-R
           END-IF
           GOBACK.
       END FUNCTION P1115U.

       IDENTIFICATION DIVISION.
       FUNCTION-ID. P1115O.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P1115C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-O USAGE OBJECT REFERENCE P1115C ONLY.
       01 L-R PIC X(4).
       PROCEDURE DIVISION USING L-O RETURNING L-R.
           IF L-O = NULL MOVE "NULL" TO L-R ELSE MOVE "OBJ " TO L-R
           END-IF
           GOBACK.
       END FUNCTION P1115O.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1115M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION P1115T
           FUNCTION P1115U
           FUNCTION P1115O
           CLASS P1115C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-T USAGE OBJECT REFERENCE P1115C.
       01 W-U USAGE OBJECT REFERENCE.
       01 W-O USAGE OBJECT REFERENCE P1115C ONLY.
       01 WS PIC X(4).
       PROCEDURE DIVISION.
           INVOKE P1115C "NEW" RETURNING W-T
           SET W-U TO W-T
           MOVE FUNCTION P1115T(W-T) TO WS
           DISPLAY "T=" WS
           MOVE FUNCTION P1115U(W-U) TO WS
           DISPLAY "U=" WS
           MOVE FUNCTION P1115O(W-O) TO WS
           DISPLAY "O=" WS
           GOBACK.
       END PROGRAM P1115M.

       IDENTIFICATION DIVISION.
       CLASS-ID. P1115C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS P1115C.
*>--- test
*> id: pb1418-function-arg-picture-mismatch
*> rules: [SR-8.4.3.2.3-13, SR-13.7.3-3]
*> portable: unverified
*>---
      *> kb/Work PB1418 - ISO 8.4.3.2.3 SR13: "If function-prototype-name-1
      *> or function-pointer-name-1 is specified, the rules for conformance
      *> specified in 14.8.2, Parameters and 14.8.3, Returning items,
      *> apply." WX is an identifier permitted as a receiving operand, so
      *> 8.4.3.2.4 GR5 a) passes it BY REFERENCE, and 14.8.2.3.2 rule 2
      *> (whose list names "a function") requires the formal and the
      *> argument to "have the same ALIGN, BLANK WHEN ZERO, DYNAMIC
      *> LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses". PIC X(4)
      *> against PIC 9(4) differs -> COBOL2470. (Before the fix the
      *> function aliased WX's characters and printed X=0013.)
      *> cite.py --check 8.4.3.2.3 "the rules for conformance specified
      *>   in 14.8.2, Parameters and 14.8.3, Returning items, apply"
      *>   -> OK  8.4.3.2.3 13)  (Syntax rules)
       IDENTIFICATION DIVISION.
       FUNCTION-ID. N1418PF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           MOVE L-X TO L-R
           GOBACK.
       END FUNCTION N1418PF.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1418PM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION N1418PF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WX PIC X(4) VALUE "0013".
       01 WR PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE WR = FUNCTION N1418PF(WX)
           DISPLAY "X=" WR
           STOP RUN.
       END PROGRAM N1418PM.
*>--- test
*> id: pb1115-function-arg-only-mismatch
*> rules: [SR-8.4.3.2.3-13, SR-13.7.3-3, GR-14.8.2.3.2-3]
*> portable: unverified
*>---
      *> kb/Work PB1115 - ISO 14.8.2.3.2 rule 3: "If either the argument or
      *> the formal parameter is described with an object-class-name, the
      *> corresponding formal parameter or argument shall be described
      *> with the same object-class-name, and the FACTORY and ONLY phrases
      *> shall be the same." 8.4.3.2.3 SR13 imports it into a function
      *> activation. W-O is OBJECT REFERENCE N1115OC ONLY and the formal
      *> is OBJECT REFERENCE N1115OC -> COBOL2470. (Before the fix this
      *> compiled and ran silently: both sides share one .NET carrier.)
      *> cite.py --check 14.8.2.3.2 "and the FACTORY and ONLY phrases
      *>   shall be the same" -> OK  14.8.2.3.2 3)
       IDENTIFICATION DIVISION.
       FUNCTION-ID. N1115OF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS N1115OC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-O USAGE OBJECT REFERENCE N1115OC.
       01 L-R PIC X(4).
       PROCEDURE DIVISION USING L-O RETURNING L-R.
           IF L-O = NULL MOVE "NULL" TO L-R ELSE MOVE "OBJ " TO L-R
           END-IF
           GOBACK.
       END FUNCTION N1115OF.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1115OM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION N1115OF
           CLASS N1115OC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-O USAGE OBJECT REFERENCE N1115OC ONLY.
       01 WR PIC X(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION N1115OF(W-O) TO WR
           DISPLAY "R=" WR
           STOP RUN.
       END PROGRAM N1115OM.

       IDENTIFICATION DIVISION.
       CLASS-ID. N1115OC.
       IDENTIFICATION DIVISION.
       FACTORY.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS N1115OC.
*>--- test
*> id: pb1418-function-arg-bit-unaligned
*> rules: [SR-8.4.3.2.3-14]
*> portable: unverified
*>---
      *> kb/Work PB1418 - ISO 8.4.3.2.3 SR14: "If function-prototype-name-1
      *> or function-pointer-name-1 is specified and the formal parameter
      *> corresponding to argument-1 is specified with the BY REFERENCE
      *> phrase ... and argument-1 is a bit data item, argument-1 shall be
      *> described such that it is aligned on a byte boundary". B2 follows
      *> the one-bit B1 in a GROUP-USAGE BIT group, so it starts at bit 1
      *> of its record -> COBOL2471. The formal has B2's own description
      *> (PIC 1(3) USAGE BIT), so 14.8.2.3.2 rule 2 is met and the
      *> alignment rule is the only violation.
      *> cite.py --check 8.4.3.2.3 "argument-1 shall be described such
      *>   that it is aligned on a byte boundary" -> OK  8.4.3.2.3 14)
       IDENTIFICATION DIVISION.
       FUNCTION-ID. N1418BF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 1(3) USAGE BIT.
       01 L-R PIC X(3).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           MOVE L-X TO L-R
           GOBACK.
       END FUNCTION N1418BF.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1418BM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION N1418BF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GROUP-USAGE BIT.
          05 B1 PIC 1 VALUE B"0".
          05 B2 PIC 1(3) VALUE B"101".
       01 WR PIC X(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION N1418BF(B2) TO WR
           DISPLAY "R=" WR
           STOP RUN.
       END PROGRAM N1418BM.
*>--- test
*> id: kof-undeclared-intrinsic-args
*> rules: [SR-8.4.3.2.3-2]
*> portable: unverified
*>---
      *> kb/Work R22 - a bare catalogued-intrinsic name with an argument list and NO REPOSITORY
      *> declaration compiled with zero diagnostics and died at RUN time; ISO 8.4.3.2.3 SR2 allows the
      *> FUNCTION-keyword omission only for an intrinsic named in REPOSITORY. Only the reserved names
      *> (SIGN/SUM/RANDOM) drew COBOL1543 before; this pins the generic catalogued-name arm.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R22NEGA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC X(2).
       PROCEDURE DIVISION.
           MOVE UPPER-CASE("ab") TO WS-R.
           DISPLAY WS-R.
           STOP RUN.
*>--- test
*> id: kof-undeclared-intrinsic-bare
*> rules: [SR-8.4.3.2.3-2]
*> portable: unverified
*>---
      *> kb/Work R22 - the BARE-NAME shape of the same defect: a zero-argument catalogued intrinsic
      *> (CURRENT-DATE, 15.21.2's format is the name alone) written without FUNCTION and without a
      *> REPOSITORY declaration. ISO 8.4.3.2.3 SR2 requires the word FUNCTION here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R22NEGB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC X(21).
       PROCEDURE DIVISION.
           MOVE CURRENT-DATE TO WS-R.
           DISPLAY WS-R.
           STOP RUN.
*>--- test
*> id: pb969_empty_argument_list
*> rules: [SR-8.4.3.2.3-2, FMT-8.4.3.2.2]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> ISO 8.4.3.2.2 prints the function-identifier as
      *>     [ FUNCTION ] { function-pointer-name-1 | function-prototype-name-1 | intrinsic-function-name-1 }
      *>         [ ( [ { argument-1 | OMITTED } ] ... ) ]
      *> - the arguments are bracketed INSIDE the parentheses (PDF p157 / folio 127), so `F()` is the
      *> zero-argument spelling. 8.4.3.2.3 SR2: "If intrinsic-function-name-1 or the ALL phrase is specified
      *> in the REPOSITORY paragraph or if function-prototype-name-1 or function-pointer-name-1 is specified,
      *> the word FUNCTION may be omitted from the function-identifier". kb/Work PB969: with FUNCTION omitted,
      *> `W51P969Z()` died COBOL0001 "cannot parse construct near ')'" while `W51P969Z( )` compiled.
      *>
      *>   Z1  `W51P969Z()` - the user function returns 77 (its PROCEDURE DIVISION RETURNING item) -> Z1=77
      *>   Z2  `FUNCTION W51P969Z ()` - the keyword form, the same function                        -> Z2=77
      *>   Z3  `W51P969Z` - SR2's bare form, the parentheses being optional for a prototype      -> Z3=77
      *>   C   `CURRENT-DATE()(1:2)` - an intrinsic, keyword omitted under FUNCTION ALL INTRINSIC, with
      *>       empty arguments and then a reference modifier (8.4.3.1.4 GR1 f) before g)); 15.21.3 rule 1
      *>       makes positions 1-4 "Four numeric digits of the year in the Gregorian calendar", so the
      *>       first two are the century digits of a date in 2000-2099                          -> C=20
      *>   M   `MAX(RANDOM() 5 3)` - 8.4.3.2.3 SR6's NOTE writes exactly this nesting,
      *>       `FUNCTION MAX (FUNCTION RANDOM () A B)`: the empty group is RANDOM's argument list, so
      *>       MAX has three arguments; 15.75.4 rule 1: RANDOM's value "is greater than or equal to zero
      *>       and less than one", so the maximum is 5 -> M=5
       IDENTIFICATION DIVISION.
       FUNCTION-ID. W51P969Z.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-RES PIC S9(9).
       PROCEDURE DIVISION RETURNING L-RES.
           MOVE 77 TO L-RES
           GOBACK.
       END FUNCTION W51P969Z.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W51P969.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION W51P969Z
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(9).
       01 N PIC 9.
       01 C PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = W51P969Z()
           DISPLAY "Z1=" R
           COMPUTE R = FUNCTION W51P969Z ()
           DISPLAY "Z2=" R
           COMPUTE R = W51P969Z
           DISPLAY "Z3=" R
           MOVE CURRENT-DATE()(1:2) TO C
           DISPLAY "C=" C
           COMPUTE N = MAX(RANDOM() 5 3)
           DISPLAY "M=" N
           STOP RUN.
       END PROGRAM W51P969.
*>--- test
*> id: pb969_function_pointer_empty_arguments
*> rules: [SR-8.4.3.2.3-2, FMT-8.4.3.2.2]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO 8.4.3.2.3 SR5: "If function-pointer-name-1 is specified, the parentheses shall be specified" -
      *> and SR2 lets FUNCTION be omitted before a function-pointer-name. So for a function-pointer to a
      *> function that takes no arguments, `FZ()` is the ONLY keyword-omitted spelling there is: 8.4.3.2.2
      *> brackets the arguments INSIDE the parentheses (PDF p157 / folio 127). kb/Work PB969: it died
      *> COBOL0001 "cannot parse construct near ')'" while `FUNCTION FZ()` parsed.
      *>
      *> FZ is SET to the address of W51P969P (14.9.39 SET format 8, function-pointer-assignment), and
      *> W51P969P returns 77 in its RETURNING item, so both spellings evaluate it   -> P1=77, P2=77
       IDENTIFICATION DIVISION.
       FUNCTION-ID. W51P969P.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-RES PIC S9(9).
       PROCEDURE DIVISION RETURNING L-RES.
           MOVE 77 TO L-RES
           GOBACK.
       END FUNCTION W51P969P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W51P969F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION W51P969P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FZ USAGE FUNCTION-POINTER TO W51P969P.
       01 R PIC 9(9).
       PROCEDURE DIVISION.
       MAIN-P.
           SET FZ TO ADDRESS OF FUNCTION W51P969P
           COMPUTE R = FUNCTION FZ()
           DISPLAY "P1=" R
           COMPUTE R = FZ()
           DISPLAY "P2=" R
           GOBACK.
       END PROGRAM W51P969F.
*>--- test
*> id: pb847_function_pointer_call
*> rules: [SR-8.4.3.2.3-4, SR-8.4.3.2.3-5, GR-8.4.3.2.4-4]
*> accept: [2014]
*> portable: unverified
*> main: yes
*>---
      *> ISO/IEC 1989:2023 §2023:8.4.3.2 — a function-identifier written with FUNCTION-POINTER-NAME-1, the consumer
      *> SET Format 8 (kb/Work PB452) landed without. kb/Work PB847.
      *>
      *> §2023:8.4.3.2.2 — the function-identifier's name is function-pointer-name-1, function-prototype-name-1 or
      *>   intrinsic-function-name-1; §2023:8.4.3.2.3 SR4 — "Function-pointer-name-1 shall be defined as a
      *>   function-pointer data item"; SR2 — with function-pointer-name-1 "the word FUNCTION may be omitted";
      *>   SR5 — "If function-pointer-name-1 is specified, the parentheses shall be specified."
      *> §2023:8.4.3.2.4 GR1 — the result's description is that of the RETURNING item "of the function prototype
      *>   identified by the TO phrase of the USAGE clause in the definition of function-pointer-name-1".
      *> §2023:8.4.3.2.4 GR4 — that prototype determines "the characteristics of the activated element", and GR6c —
      *>   "the runtime system attempts to execute the function at the address pointed to by
      *>   function-pointer-name-1. If function-pointer-name-1 is NULL, the EC-FUNCTION-PTR-NULL exception
      *>   condition is set to exist, no function is activated".
      *> §2023:14.9.39.4 GR14 — SET Format 8 stores a same-signature function's address; PBTRP has PBDBP's signature.
      *>
      *> EXPECTED OUTPUT, derived line by line:
      *>   A=000000010  FP holds PBDBP's address; FUNCTION FP(5) activates it: 5 * 2.
      *>   B=000000015  FP re-SET to PBTRP (same signature, GR14); FP(5) — FUNCTION omitted (SR2) — activates
      *>                the function the pointer HOLDS (GR6c), not the prototype its TO phrase names: 5 * 3.
      *>   C=IF         FP(2) = 6 in an IF condition (the per-evaluation activation path): 2 * 3 = 6.
      *>   D=3          PERFORM VARYING IA FROM 1 UNTIL FP(IA) > 7 — the condition is evaluated before each pass
      *>                (§2023:14.9.28.4), activating PBTRP each time: 3, 6, 9 — so the loop stops with IA = 3 (moved to I).
      *>   Z=000000077  FUNCTION FZ() — a zero-argument function through a pointer; SR5's parentheses written.
      *>   H: EC-FUNCTION-PTR-NULL  FP is SET TO NULL; FP(5) raises GR6c's condition (checking is ON), and the
      *>                declarative associated with it runs (GR6f), reporting it through EXCEPTION-STATUS …
      *>   AFTER        … and RESUME AT NEXT STATEMENT continues after the statement that raised it (§2023:14.9.33.4
      *>                GR2 a) 2.).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PBDBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-ARG PIC S9(4).
       01 L-RES PIC S9(9).
       PROCEDURE DIVISION USING L-ARG RETURNING L-RES.
           COMPUTE L-RES = L-ARG * 2
           GOBACK.
       END FUNCTION PBDBP.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PBTRP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-ARG PIC S9(4).
       01 L-RES PIC S9(9).
       PROCEDURE DIVISION USING L-ARG RETURNING L-RES.
           COMPUTE L-RES = L-ARG * 3
           GOBACK.
       END FUNCTION PBTRP.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PBZRP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-RES PIC S9(9).
       PROCEDURE DIVISION RETURNING L-RES.
           MOVE 77 TO L-RES
           GOBACK.
       END FUNCTION PBZRP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB847FP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PBDBP
           FUNCTION PBTRP
           FUNCTION PBZRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP USAGE FUNCTION-POINTER TO PBDBP.
       01 FZ USAGE FUNCTION-POINTER TO PBZRP.
       01 R PIC 9(9).
       01 I PIC 9.
      *> IA is passed BY REFERENCE (8.4.3.2.4 GR5 a - a receivable
      *> identifier) to the formal L-ARG PIC S9(4), and 8.4.3.2.3 SR13
      *> imports 14.8.2.3.2 rule 2: the two shall have the same PICTURE and
      *> SIGN clauses. The loop varied I PIC 9 itself until kb/Work PB1418
      *> made the function arm enforce the rule (COBOL2470); I still
      *> receives the final value, so the output is unchanged.
       01 IA PIC S9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-NULL SECTION.
           USE AFTER EXCEPTION CONDITION EC-FUNCTION-PTR-NULL.
       D-NULL-P.
           DISPLAY "H: " FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           >>TURN EC-FUNCTION-PTR-NULL CHECKING ON
           SET FP TO ADDRESS OF FUNCTION PBDBP
           COMPUTE R = FUNCTION FP(5)
           DISPLAY "A=" R
           SET FP TO ADDRESS OF FUNCTION PBTRP
           COMPUTE R = FP(5)
           DISPLAY "B=" R
           IF FP(2) = 6
               DISPLAY "C=IF"
           ELSE
               DISPLAY "C=ELSE"
           END-IF
           PERFORM VARYING IA FROM 1 BY 1 UNTIL FP(IA) > 7
               CONTINUE
           END-PERFORM
           MOVE IA TO I
           DISPLAY "D=" I
           SET FZ TO ADDRESS OF FUNCTION PBZRP
           COMPUTE R = FUNCTION FZ()
           DISPLAY "Z=" R
           SET FP TO NULL
           COMPUTE R = FP(5)
           DISPLAY "AFTER"
           STOP RUN.
       END PROGRAM PB847FP.
*>--- test
*> id: pb847-function-pointer-no-parentheses
*> rules: [SR-8.4.3.2.3-5]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 §2023:8.4.3.2.3 SR5 - "If function-pointer-name-1 is specified, the parentheses shall be
      *> specified." A prototype or intrinsic function-identifier may omit an empty argument list; one naming a
      *> function-pointer may not, because the bare name is the reference to the POINTER itself. kb/Work PB847.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PBZ847N.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-RES PIC S9(9).
       PROCEDURE DIVISION RETURNING L-RES.
           MOVE 77 TO L-RES
           GOBACK.
       END FUNCTION PBZ847N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB847N1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PBZ847N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FZ USAGE FUNCTION-POINTER TO PBZ847N.
       01 R PIC 9(9).
       PROCEDURE DIVISION.
       MAIN.
           SET FZ TO ADDRESS OF FUNCTION PBZ847N
           COMPUTE R = FUNCTION FZ
           STOP RUN.
       END PROGRAM PB847N1.
*>--- test
*> id: pb8-refmod-arg-permitting-function
*> rules: [SR-8.4.3.2.3-6]
*> portable: unverified
*>---
      *> ISO 8.4.3.2.3 SR6: "If a function's definition permits arguments and a left parenthesis immediately
      *> follows ... the left parenthesis is ALWAYS treated as the left parenthesis of that function's
      *> arguments." RANDOM (15.75) permits an argument, so this '(' opened an ARGUMENT LIST and 1:4 is not a
      *> valid argument (SR8) - it is not a reference modification at all. The SR6 NOTE uses RANDOM for
      *> exactly this trap. Rejected as the argument-list error it is, not as a ref-mod class error.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8NEGSR6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION RANDOM (1:4) TO T
           STOP RUN.
