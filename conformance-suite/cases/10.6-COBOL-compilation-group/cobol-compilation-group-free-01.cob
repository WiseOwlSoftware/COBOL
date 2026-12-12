*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1507-contained-program-without-procedure-division
*> rules: [FMT-10.6.1]
*> portable: unverified
*>---
      *> kb/Work PB1507 - 10.6.1: the contained program-definition slot is INSIDE the procedure-division bracket -
      *>   `[ procedure-division [ program-definition ] ... ]` - so a program that contains programs shall have a
      *>   procedure division. NPD1507 has none and contains NPD1507B. COBOL2274, from 2002: X3.23-1985 prints
      *>   `[ procedure-division ] [ source-program ] ...` (kb/Work PB5239, pb5239_contained_without_procedure_division).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NPD1507.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NPD1507B.
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           GOBACK.
       END PROGRAM NPD1507B.
       END PROGRAM NPD1507.
*>--- test
*> id: pb1507-function-in-program
*> rules: [FMT-10.6.1]
*> portable: unverified
*>---
      *> kb/Work PB1507 - 10.6.1: a program-definition contains only `[ program-definition ] ...` after its procedure
      *>   division, and a function-definition is a source unit of the compilation group itself. FIP1507F is written
      *>   INSIDE the program FIP1507 (before its END PROGRAM). COBOL2274. The legal shape is
      *>   conformance/2002/pb1507_source_unit_shapes_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIP1507.
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FIP1507F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 1 TO R
           GOBACK.
       END FUNCTION FIP1507F.
       END PROGRAM FIP1507.
*>--- test
*> id: pb1507-function-without-end-marker
*> rules: [FMT-10.6.1]
*> portable: unverified
*>---
      *> kb/Work PB1507 - 10.6.1: the function-definition format prints `END FUNCTION user-function-name-1.`
      *>   UNBRACKETED (a program-definition's END PROGRAM is the bracketed one). FNE1507 has none.
      *>   COBOL2274.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FNE1507.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 1 TO R
           GOBACK.
*>--- test
*> id: pb1507-program-in-function
*> rules: [FMT-10.6.1]
*> portable: unverified
*>---
      *> kb/Work PB1507 - 10.6.1: the function-definition format is `FUNCTION-ID. ... [ procedure-division ] END
      *>   FUNCTION name.` - it has no contained program-definition slot. PIF1507P is written inside the function
      *>   PIF1507F. COBOL2274.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PIF1507F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 1 TO R
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PIF1507P.
       PROCEDURE DIVISION.
           DISPLAY "INNER"
           GOBACK.
       END PROGRAM PIF1507P.
       END FUNCTION PIF1507F.
*>--- test
*> id: pb894-prototype-after-definition
*> rules: [SR-10.6.2-1]
*> portable: unverified
*>---
      *> ISO 10.6.2 SR1: "Within a compilation group, function-prototypes
      *> and program-prototypes shall precede all other types of source
      *> units." The prototype here follows a program definition.
      *> kb/Work PB894.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGNOM.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PGNOM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGNOP IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM PGNOP.
*>--- test
*> id: pb894_program_prototype_2002
*> rules: [SR-10.6.2-1, SR-10.6.2-2, GR-11.10.4-6, SR-12.3.8.3-14, GR-12.3.8.4-10, FMT-11.10.2]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB894 -- ISO 11.10.2 Format 2, the program prototype
      *> definition, at its introducing edition (2002, with the
      *> REPOSITORY PROGRAM specifier that consumes it):
      *>   PROGRAM-ID. program-prototype-name-1 [AS literal-1] IS PROTOTYPE.
      *> 10.6.1 prints the program-prototype source unit with its END
      *> PROGRAM marker unbracketed; 10.6.2 SR1 puts it before every other
      *> source unit; SR4 limits it to a LINKAGE SECTION and a procedure
      *> division HEADER; 11.10.4 GR6 makes literal-1 the externalized name.
      *> DERIVATION of the output. PGPA's REPOSITORY names prototype PGPQ
      *> AS "PGPQX" (12.3.8.4 GR10 NOTE 1: literal-3 is the externalized
      *> name). GR10 a): an in-group program DEFINITION whose externalized
      *> name is "PGPQX" (PGPQDEF AS "PGPQX") supplies the details and is
      *> the program called -- 10.6.2 SR2 requires its signature to equal
      *> the prototype's, and it does. CALL PGPQ USING 12, R therefore runs
      *> PGPQDEF, which stores 12 * 12 into R: R=00000144.
      *> The second CALL names prototype PGPR, whose ONLY in-group source
      *> is the prototype definition PGPR (GR10 b): the details come from it,
      *> and "the program that will be called is the one with the same
      *> externalized name" -- PGPRDEF AS "PGPR" is that program; it adds
      *> 1: N=00013. Both prototypes register no runtime module (10.6.3 GR1
      *> -- compilation generates repository information, not a program),
      *> so neither can be the run unit's main: PGPA is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGPQ AS "PGPQX" IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC 9(4).
       01 L-R PIC 9(8).
       PROCEDURE DIVISION USING L-N L-R.
       END PROGRAM PGPQ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGPR PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC 9(5).
       PROCEDURE DIVISION USING L-N.
       END PROGRAM PGPR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGPA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PGPQ AS "PGPQX"
           PROGRAM PGPR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC 9(4) VALUE 12.
       01 W-R PIC 9(8) VALUE 0.
       01 W-M PIC 9(5) VALUE 12.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL PGPQ USING W-N W-R
           DISPLAY "R=" W-R
           CALL PGPR USING W-M
           DISPLAY "N=" W-M
           STOP RUN.
       END PROGRAM PGPA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGPQDEF AS "PGPQX".
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC 9(4).
       01 L-R PIC 9(8).
       PROCEDURE DIVISION USING L-N L-R.
       P-MAIN.
           COMPUTE L-R = L-N * L-N
           GOBACK.
       END PROGRAM PGPQDEF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGPRDEF AS "PGPR".
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC 9(5).
       PROCEDURE DIVISION USING L-N.
       P-MAIN.
           ADD 1 TO L-N
           GOBACK.
       END PROGRAM PGPRDEF.
*>--- test
*> id: pb894-program-prototype-signature
*> rules: [SR-10.6.2-2, SR-13.7.3-2]
*> portable: unverified
*>---
      *> ISO 10.6.2 SR2: "If a compilation group contains both a program
      *> definition and a program prototype definition with the same
      *> externalized name, the signatures of these two compilation units
      *> shall be the same." The prototype's formal is PIC 9(4), the
      *> definition's PIC X(4). kb/Work PB894.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGNS IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC 9(4).
       PROCEDURE DIVISION USING L-N.
       END PROGRAM PGNS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGNS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC X(4).
       PROCEDURE DIVISION USING L-N.
       P-MAIN.
           GOBACK.
       END PROGRAM PGNS.
*>--- test
*> id: pb5706-prototype-special-names-alphabet-2023
*> rules: [SR-10.6.2-4]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB5706. A program prototype's SPECIAL-NAMES paragraph may
      *> hold "only" the clauses §2002:10.5.2 SR5c and §2014:10.6.2 SR4c
      *> list: LOCALE, CURRENCY and DECIMAL-POINT. §2023:10.6.2 SR4c adds
      *> the ALPHABET and SYMBOLIC-CHARACTERS clauses. So the ALPHABET clause
      *> below is refused at 2002 and 2014 and legal at 2023, where the
      *> run unit's main displays OK (the prototype itself runs nothing).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRAL IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS NATIVE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC X.
       PROCEDURE DIVISION USING P1.
       END PROGRAM PRAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRALM.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM PRALM.
*>--- test
*> id: pb894-program-prototype-body
*> rules: [SR-10.6.2-4]
*> portable: unverified
*>---
      *> ISO 10.6.2 SR4 e) "The data division may contain only a linkage
      *> section." and f) "The procedure division shall contain only a
      *> procedure division header." -- a program prototype (11.10.2
      *> Format 2) describes a signature; storage and statements have no
      *> meaning there. kb/Work PB894: the ONE prototype-body screen shared
      *> by program, function and method prototypes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGNB IS PROTOTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       LINKAGE SECTION.
       01 L PIC 9.
       PROCEDURE DIVISION USING L.
       P-MAIN.
           MOVE 1 TO L.
       END PROGRAM PGNB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGNBM.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PGNBM.
*>--- test
*> id: pb5706-prototype-special-names-alphabet
*> rules: [SR-10.6.2-4, 2002-SR-10.5.2-5]
*> portable: unverified
*>---
      *> kb/Work PB5706. A program prototype's SPECIAL-NAMES paragraph may
      *> hold "only" the clauses §2002:10.5.2 SR5c and §2014:10.6.2 SR4c
      *> list: LOCALE, CURRENCY and DECIMAL-POINT. §2023:10.6.2 SR4c adds
      *> the ALPHABET and SYMBOLIC-CHARACTERS clauses. So the ALPHABET clause
      *> below is refused at 2002 and 2014 and legal at 2023, where the
      *> run unit's main displays OK (the prototype itself runs nothing).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRAN IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS NATIVE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC X.
       PROCEDURE DIVISION USING P1.
       END PROGRAM PRAN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRANM.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM PRANM.
*>--- test
*> id: pb5706-prototype-special-names-symbolic
*> rules: [SR-10.6.2-4, 2002-SR-10.5.2-5]
*> portable: unverified
*>---
      *> kb/Work PB5706. A program prototype's SPECIAL-NAMES paragraph may
      *> hold "only" the clauses §2002:10.5.2 SR5c and §2014:10.6.2 SR4c
      *> list: LOCALE, CURRENCY and DECIMAL-POINT. §2023:10.6.2 SR4c adds
      *> the ALPHABET and SYMBOLIC-CHARACTERS clauses. So the SYMBOLIC CHARACTERS clause
      *> below is refused at 2002 and 2014 and legal at 2023, where the
      *> run unit's main displays OK (the prototype itself runs nothing).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRSY IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM IS 8.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC X.
       PROCEDURE DIVISION USING P1.
       END PROGRAM PRSY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRSYM.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM PRSYM.
*>--- test
*> id: pb246_sqrt_absolute_value_and_domain
*> rules: [SR-10.6.2-5, AR-15.84.3-2, RV-15.84.4-4]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB246 - FUNCTION SQRT on the NATIVE carrier: ISO 15.84.4 r4 and 15.84.3 r2, the two rules that
      *> meet on the one body and neither of which was implemented there.
      *>
      *> 15.84.4 r4: "When native arithmetic is in effect, the returned value is the ABSOLUTE VALUE of the
      *> approximation of the square root of argument-1." The phrase is not decoration. IEC 60559 mandates
      *> sqrt(-0) = -0 EXACTLY so that sqrt is not the absolute value there, while |-0.0| is +0.0 - so negative
      *> zero is the unique argument on which r4's "absolute value" does any work, and it is a LEGAL argument-1
      *> because 15.84.3 r2 admits zero. A COMP-2 item reaches -0.0 by ordinary native underflow: the product of
      *> a negative tiny and a positive tiny is a negative zero, which NZ below DISPLAYs with its sign (the
      *> unquantized float channel is IEEE-faithful), so the input is observable BEFORE the function sees it.
      *>   NZ  = -0      the argument, proving the probe really is negative zero and not plain zero
      *>   SQL = 0       15.84.4 r4 over the receiver-less/float arm: |sqrt(-0.0)| = |-0.0| = +0.0, DISPLAYed
      *>                 without a sign. A bare Math.Sqrt answers -0 here; that was the defect.
      *>   SQR = 0       the same value stored into a COMP-2 receiver, which keeps the signed zero bit for bit
      *>   SQ4 = 00200   15.84.4 r4 over a fixed-point receiver: sqrt(4) = 2 exactly (9(3)V99, implied point)
      *>
      *> 15.84.3 r2: "The value of argument-1 shall be zero or positive." This is a VALUE constraint, so 15.3
      *> rule 14 makes it EC-ARGUMENT-FUNCTION at run time rather than a compile-time reject - with checking off
      *> the implementor defines the result (docs/CONFORMANCE.md DOC-A.1-90: the numeric zero), and with checking
      *> on the condition is raised and a declarative sees it. The guard is now EXPLICIT at the body beside
      *> LOG's and LOG10's; before, the only detector was the NaN artifact of Math.Sqrt, which is not total -
      *> a standard-decimal operand whose exponent is at or below -324 converts to double as -0.0, on which
      *> Math.Sqrt answers -0.0 and not NaN, so a genuinely negative argument-1 was accepted in silence.
      *>   SQN = 00000   checking OFF: the 15.3 rule 14 default result, zero
      *>   "  RAISED" then SQC = 00000: checking ON, the declarative fires and RESUMEs - the branch
      *>                 nothing anywhere exercised for SQRT
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB246SQRTABS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-Y  COMP-2 VALUE -1.0E-200.
       01 W-T  COMP-2 VALUE 1.0E-200.
       01 W-Z  COMP-2.
       01 W-R  COMP-2.
       01 W-F  PIC 9(3)V99.
       01 W-N  PIC S9(4) VALUE -4.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE W-Z = W-Y * W-T
           DISPLAY "NZ=" W-Z
           DISPLAY "SQL=" FUNCTION SQRT(W-Z)
           COMPUTE W-R = FUNCTION SQRT(W-Z)
           DISPLAY "SQR=" W-R
           COMPUTE W-F = FUNCTION SQRT(4)
           DISPLAY "SQ4=" W-F
           COMPUTE W-F = FUNCTION SQRT(W-N)
           DISPLAY "SQN=" W-F
           CALL "PB246SQRTON"
           STOP RUN.
       END PROGRAM PB246SQRTABS.

       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB246SQRTON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-F  PIC 9(3)V99 VALUE 0.
       01 W-N  PIC S9(4) VALUE -4.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "  RAISED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           COMPUTE W-F = FUNCTION SQRT(W-N)
           DISPLAY "SQC=" W-F
           GOBACK.
       END PROGRAM PB246SQRTON.
