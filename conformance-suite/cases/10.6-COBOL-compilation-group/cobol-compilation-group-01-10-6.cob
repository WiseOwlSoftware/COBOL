      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1507-end-function-closes-program
      *> rules: [FMT-10.6.1]
      *> portable: unverified
      *>---
      *> kb/Work PB1507 - 10.6.1: the program-definition format ends with `END PROGRAM program-name-1.`; END FUNCTION
      *>   closes only a function-definition or a function-prototype. COBOL2274.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EFP1507.
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
       END FUNCTION EFP1507.
      *>--- test
      *> id: pb4107-group-formal-pointer-two-names
      *> rules: [SR-10.6.2-2]
      *> portable: unverified
      *>---
      *> kb/Work PB4107 (branch review R1-1) - a strongly-typed group
      *> formal's program-pointer member is compared by the prototype
      *> its TO phrase NAMES, as the elementary pointer's USAGE clause
      *> is (docs/CONFORMANCE.md D-RP1), never by that prototype's
      *> signature. 8.5.3.1 (cite.py --check 8.5.3.1 -> OK 8.5.3.1):
      *> "Two type declarations are considered equivalent when they
      *> have the same type-name", and each pair of corresponding
      *> elementary items has the same USAGE clauses.
      *> QA and QB both take one PIC 9(4): ONE signature, two names.
      *> PX's prototype holds TG with a pointer TO QA, its definition
      *> TG with one TO QB: two USAGE clauses, so the two TG are not
      *> equivalent and 10.6.2 SR2 (OK 10.6.2 2)) "the signatures of
      *> these two compilation units shall be the same" refuses the
      *> pair (COBOL1513). The same-name pair compiles:
      *> _unassigned/pb3120_group_formal_pointer_type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QA IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM QA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QB IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-Y PIC 9(4).
       PROCEDURE DIVISION USING L-Y.
       END PROGRAM QB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PX IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM QA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 T1 IS TYPEDEF USAGE PROGRAM-POINTER TO QA.
       01 TG IS TYPEDEF STRONG.
          05 L-P TYPE T1.
       01 L-G TYPE TG.
       PROCEDURE DIVISION USING L-G.
       END PROGRAM PX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4107N.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM PB4107N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM QB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 T2 IS TYPEDEF USAGE PROGRAM-POINTER TO QB.
       01 TG IS TYPEDEF STRONG.
          05 L-P TYPE T2.
       01 L-G TYPE TG.
       PROCEDURE DIVISION USING L-G.
       MAIN-P.
           GOBACK.
       END PROGRAM PX.
      *>--- test
      *> id: pb4107-group-formal-template-pointer-two-names
      *> rules: [SR-10.6.2-2]
      *> portable: unverified
      *>---
      *> kb/Work PB4107 (branch review R1-1) - a data-pointer
      *> restricted to a strongly-typed record is compared through that
      *> type's TYPEDEF TEMPLATE, whose program-pointer member is
      *> compared by the prototype its TO phrase NAMES
      *> (docs/CONFORMANCE.md D-RP1). 8.5.3.1 (cite.py --check 8.5.3.1
      *> -> OK 8.5.3.1): "Two type declarations are considered
      *> equivalent when they have the same type-name", and each pair
      *> of corresponding elementary items has the same USAGE clauses.
      *> QA and QB both take one PIC 9(4): ONE signature, two names.
      *> PX's prototype: T-REC holds a program-pointer TO QA; its
      *> definition: TO QB. The two T-REC are not equivalent, so
      *> neither are the TG whose pointer each restricts to its T-REC,
      *> and 10.6.2 SR2 (OK 10.6.2 2)) "the signatures of these two
      *> compilation units shall be the same" refuses the pair
      *> (COBOL1513). The same-name pair compiles and runs:
      *> _unassigned/pb3120_group_formal_template_pointer_signature.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QA IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM QA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QB IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-Y PIC 9(4).
       PROCEDURE DIVISION USING L-Y.
       END PROGRAM QB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PX IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM QA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 T1 IS TYPEDEF USAGE PROGRAM-POINTER TO QA.
       01 T-REC IS TYPEDEF STRONG.
          05 R-P TYPE T1.
       01 PT IS TYPEDEF USAGE POINTER TO T-REC.
       01 TG IS TYPEDEF STRONG.
          05 L-P TYPE PT.
       01 L-G TYPE TG.
       PROCEDURE DIVISION USING L-G.
       END PROGRAM PX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4107T.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM PB4107T.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM QB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 T2 IS TYPEDEF USAGE PROGRAM-POINTER TO QB.
       01 T-REC IS TYPEDEF STRONG.
          05 R-P TYPE T2.
       01 PT IS TYPEDEF USAGE POINTER TO T-REC.
       01 TG IS TYPEDEF STRONG.
          05 L-P TYPE PT.
       01 L-G TYPE TG.
       PROCEDURE DIVISION USING L-G.
       MAIN-P.
           GOBACK.
       END PROGRAM PX.
      *>--- test
      *> id: pb4491-prototype-pointer-formal-two-names
      *> rules: [SR-10.6.2-2]
      *> portable: unverified
      *>---
      *> kb/Work PB4491 - a program prototype whose formal is a pointer
      *> TO Q1 and its definition whose formal is a pointer TO Q2 do
      *> not have the same signature, though Q1 and Q2 do (USING one
      *> PIC 9(4) each). 8.13 (cite.py --check 8.13 -> OK): the
      *> signature is "the description of the parameters"; 13.7.3 SR2
      *> (OK 13.7.3 2)): the prototype's formals "shall match the
      *> description of the formal parameters" of the definition; a
      *> pointer formal's description is its USAGE clause, and USAGE
      *> PROGRAM-POINTER TO Q1 and TO Q2 are two USAGE clauses, the TO
      *> phrase compared by the prototype it names (docs/CONFORMANCE.md
      *> D-RP1), as the same pair as strong-group members is
      *> (pb4107-group-formal-pointer-two-names). Were they admitted,
      *> a caller checked against the prototype would pass a pointer
      *> TO Q1 BY REFERENCE to a formal TO Q2, which 14.8.2.3.2 (OK
      *> 14.8.2.3.2 4)) refuses: "both shall be restricted and of the
      *> same type". So 10.6.2 SR2 (OK 10.6.2 2)) "the signatures of
      *> these two compilation units shall be the same" refuses the
      *> pair (COBOL1513).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q1 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM Q1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q2 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-Y PIC 9(4).
       PROCEDURE DIVISION USING L-Y.
       END PROGRAM Q2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PX IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM Q1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 T1 IS TYPEDEF USAGE PROGRAM-POINTER TO Q1.
       01 L-P TYPE T1.
       PROCEDURE DIVISION USING L-P.
       END PROGRAM PX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM Q2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 T2 IS TYPEDEF USAGE PROGRAM-POINTER TO Q2.
       01 L-P TYPE T2.
       PROCEDURE DIVISION USING L-P.
       PX-P.
           GOBACK.
       END PROGRAM PX.
      *>--- test
      *> id: pb4491-prototype-pointer-formal-two-type-names
      *> rules: [SR-10.6.2-2]
      *> portable: unverified
      *>---
      *> kb/Work PB4491 (branch review R1-1) - a program prototype
      *> whose formal is a pointer TO Q1 of type T1 and its definition
      *> whose formal is a pointer TO Q1 of type T9 do not have the
      *> same signature: 8.13 (cite.py --check 8.13 -> OK) puts the
      *> "type declarations required for the description of
      *> parameters and returning items" in the signature, and two
      *> type declarations are equivalent only "when they have the
      *> same type-name" (8.5.3.1, OK 8.5.3.1). Were they admitted, a
      *> caller checked against the prototype would pass a pointer of
      *> type T1 BY REFERENCE to a formal of type T9, which 14.8.2.3.2
      *> (OK 14.8.2.3.2 4)) refuses: "both shall be restricted and of
      *> the same type" (COBOL1688 for the direct CALL). So 10.6.2 SR2
      *> (OK 10.6.2 2)) "the signatures of these two compilation units
      *> shall be the same" refuses the pair (COBOL1513). The accepted
      *> twin is pb4491_prototype_pointer_formal_one_prototype.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q1 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM Q1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PX IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM Q1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 T1 IS TYPEDEF USAGE PROGRAM-POINTER TO Q1.
       01 L-P TYPE T1.
       PROCEDURE DIVISION USING L-P.
       END PROGRAM PX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM Q1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 T9 IS TYPEDEF USAGE PROGRAM-POINTER TO Q1.
       01 L-P TYPE T9.
       PROCEDURE DIVISION USING L-P.
       PX-P.
           GOBACK.
       END PROGRAM PX.
      *>--- test
      *> id: pb4491_prototype_pointer_formal_one_prototype
      *> rules: [SR-10.6.2-2]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB4491 - a prototype and its definition whose pointer
      *> formals name ONE prototype have the same signature, however
      *> each spells it. 10.6.2 SR2 (cite.py --check 10.6.2 -> OK
      *> 10.6.2 2)): "the signatures of these two compilation units
      *> shall be the same"; 8.13 (OK 8.13): the signature is "the
      *> description of the parameters" and the "type declarations
      *> required for the description of parameters"; a pointer
      *> formal's description is its USAGE clause, whose TO phrase
      *> names a prototype by its externalized name
      *> (docs/CONFORMANCE.md D-RP1), and the type declaration its
      *> TYPE clause references, by type-name (8.5.3.1, OK 8.5.3.1:
      *> "when they have the same type-name"; the refusal
      *> pb4491-prototype-pointer-formal-two-type-names).
      *> DERIVATION:
      *>   PX's prototype: USING a pointer TO Q1 through type T1.
      *>     PX's definition: USING a pointer TO QQ through type T1,
      *>     where its REPOSITORY entry PROGRAM QQ AS "Q1" (12.3.8.4
      *>     GR2, OK 12.3.8.4 2)) names the prototype known as Q1: one
      *>     USAGE clause, one type-name, one signature - legal.
      *>   CALL PX USING A (A TO Q1, BY REFERENCE) - 14.8.2.3.2 (OK
      *>     14.8.2.3.2 4)) "both shall be restricted and of the same
      *>     type": A and the prototype's formal are of type T1 - legal;
      *>     PX sees NULL: px null.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q1 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM Q1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PX IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM Q1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 T1 IS TYPEDEF USAGE PROGRAM-POINTER TO Q1.
       01 L-P TYPE T1.
       PROCEDURE DIVISION USING L-P.
       END PROGRAM PX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4491M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM Q1
           PROGRAM PX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 IS TYPEDEF USAGE PROGRAM-POINTER TO Q1.
       01 A TYPE T1.
       PROCEDURE DIVISION.
       MAIN-P.
           SET A TO NULL
           CALL PX USING A
           STOP RUN.
       END PROGRAM PB4491M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM QQ AS "Q1".
       DATA DIVISION.
       LINKAGE SECTION.
       01 T1 IS TYPEDEF USAGE PROGRAM-POINTER TO QQ.
       01 L-P TYPE T1.
       PROCEDURE DIVISION USING L-P.
       PX-P.
           IF L-P = NULL DISPLAY "px null" END-IF
           GOBACK.
       END PROGRAM PX.
      *>--- test
      *> id: pb4491-function-prototype-pointer-formal-two-names
      *> rules: [SR-10.6.2-3]
      *> portable: unverified
      *>---
      *> kb/Work PB4491 - the function twin of pb4491-prototype-
      *> pointer-formal-two-names: a function prototype whose formal
      *> is a FUNCTION-POINTER TO F1 and its definition whose formal is
      *> one TO F2 do not have the same signature, though F1 and F2 do
      *> (USING 9(4) RETURNING 9(6) each). 8.13 (cite.py --check 8.13
      *> -> OK): the signature is "the description of the parameters";
      *> a pointer formal's description is its USAGE clause, the TO
      *> phrase compared by the prototype it names (docs/CONFORMANCE.md
      *> D-RP1). So 10.6.2 SR3 (OK 10.6.2 3)) "the signatures of these
      *> two compilation units shall be the same" refuses the pair
      *> (COBOL1513).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. F1 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(6).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       END FUNCTION F1.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. F2 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-Y PIC 9(4).
       01 L-S PIC 9(6).
       PROCEDURE DIVISION USING L-Y RETURNING L-S.
       END FUNCTION F2.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FX IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION F1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-P USAGE FUNCTION-POINTER TO F1.
       01 L-R PIC 9.
       PROCEDURE DIVISION USING L-P RETURNING L-R.
       END FUNCTION FX.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION F2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-P USAGE FUNCTION-POINTER TO F2.
       01 L-R PIC 9.
       PROCEDURE DIVISION USING L-P RETURNING L-R.
       FX-P.
           MOVE 1 TO L-R
           GOBACK.
       END FUNCTION FX.
      *>--- test
      *> id: pb4491-function-prototype-pointer-formal-typed-untyped
      *> rules: [SR-10.6.2-3]
      *> portable: unverified
      *>---
      *> kb/Work PB4491 (branch review R1-1) - the function twin of
      *> pb4491-prototype-pointer-formal-two-type-names, on the arm
      *> where one side is untyped: a function prototype whose formal
      *> is an untyped FUNCTION-POINTER TO F1 and its definition whose
      *> formal is TO F1 through type TF do not have the same
      *> signature. 8.13 (cite.py --check 8.13 -> OK) puts the "type
      *> declarations required for the description of parameters and
      *> returning items" in the signature, and only one side has one.
      *> Were they admitted, a caller checked against the untyped
      *> prototype formal could pass a pointer of any type-name, which
      *> the definition's typed formal refuses BY REFERENCE
      *> (14.8.2.3.2, OK 14.8.2.3.2 4): "both shall be restricted and
      *> of the same type"). So 10.6.2 SR3 (OK 10.6.2 3)) "the
      *> signatures of these two compilation units shall be the same"
      *> refuses the pair (COBOL1513).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. F1 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(6).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       END FUNCTION F1.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FX IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION F1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-P USAGE FUNCTION-POINTER TO F1.
       01 L-R PIC 9.
       PROCEDURE DIVISION USING L-P RETURNING L-R.
       END FUNCTION FX.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION F1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TF IS TYPEDEF USAGE FUNCTION-POINTER TO F1.
       01 L-P TYPE TF.
       01 L-R PIC 9.
       PROCEDURE DIVISION USING L-P RETURNING L-R.
       FX-P.
           MOVE 1 TO L-R
           GOBACK.
       END FUNCTION FX.
