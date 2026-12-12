      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4933-repository-paragraph-with-an-item-named-repository
      *> rules: [FMT-12.3.8.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4933 - at COBOL-85, where 8.9 leaves REPOSITORY free, a data item named
      *> REPOSITORY is a user-defined word, and the REPOSITORY paragraph (§2023:12.3.8.2), a
      *> COBOL-2002 paragraph, draws the same edition refusal COBOL0900 as without the item.
      *> The reservation gate retypes the declared free word to a user-defined word, but gives
      *> the header back its keyword where its user-word reading fails (kb/Work PB4933, PB4958).
      *> Fails if the paragraph draws COBOL1971 (not a paragraph of the CONFIGURATION SECTION).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4933R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REPOSITORY PIC X.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: pb1100-class-repository-function-undefined
      *> rules: [GR-12.3.8.4-12, SR-12.3.8.3-10]
      *> portable: unverified
      *>---
      *> ISO §2023:12.3.8.3 SR10 / §2023:12.3.8.4 GR11 - a CLASS definition's
      *> REPOSITORY names a user-defined function that the compilation
      *> group neither defines nor prototypes (kb/Work PB1100). The
      *> class REPOSITORY now reaches the method (§2023:12.3.4 GR1), so the
      *> method's reference is resolved - and there is nothing to
      *> resolve it to: REPO-1 (COBOL5962) at the specifier (kb/Work PB2103).
      *> RULE §2023:12.3.8.3 SR10: literal-5 or function-prototype-name-1
      *>   "shall be one of the following" - a function prototype of
      *>   this group, a function definition specified previously in
      *>   it, or a function for which information exists in the
      *>   external repository (this implementation holds none).
      *>   cite.py --check 12.3.8.3 "or function-prototype-name-1, if
      *>   literal-5 is not specified, shall be one of the following"
      *>   -> OK §2023:12.3.8.3 SR10 (positive twin:
      *>   2002/pb1100_class_repository_function_program).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1100NP.
       PROCEDURE DIVISION.
       P-MAIN.
           STOP RUN.
       END PROGRAM PB1100NP.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1100NC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           FUNCTION PB1100NU.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. FUSE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION RETURNING R.
       P-MAIN.
           MOVE FUNCTION PB1100NU(1) TO R.
       END METHOD FUSE.
       END FACTORY.
       END CLASS PB1100NC.
      *>--- test
      *> id: pb1017-repository-specification-not-identical
      *> rules: [SR-12.3.8.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB1017 - ISO 12.3.8.3 SR1: "If any object-class-name-1,
      *> interface-name-2, program-prototype-name-1,
      *> function-prototype-name-1, intrinsic-function-name-1 or
      *> property-name-1 is specified more than once in the REPOSITORY
      *> paragraph, all the specifications for that name shall be
      *> identical." Three repeated names below, each specified twice
      *> in two DIFFERENT ways that the old per-kind externalized-name
      *> comparison could not see:
      *>   PB1017HB - the same class-specifier with a different EXPANDS
      *>              USING list (two different classes, 12.3.8.4 GR5);
      *>   PB1017IF - once as a CLASS, once as an INTERFACE;
      *>   MAX      - once as an intrinsic-function-name-1, once as a
      *>              user-defined function-prototype-name-1.
      *> Each draws COBOL1761. The identical repeat of PB1017BOX is
      *> conforming and draws nothing.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1017BOX.
       END CLASS PB1017BOX.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1017BAG.
       END CLASS PB1017BAG.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1017HOLD USING ELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ELEM.
       END CLASS PB1017HOLD.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1017NG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1017BOX
           CLASS PB1017BOX
           CLASS PB1017BAG
           CLASS PB1017HOLD
           CLASS PB1017HB EXPANDS PB1017HOLD USING PB1017BOX
           CLASS PB1017HB EXPANDS PB1017HOLD USING PB1017BAG
           CLASS PB1017IF
           INTERFACE PB1017IF
           FUNCTION MAX INTRINSIC
           FUNCTION MAX.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB1017NG.
      *>--- test
      *> id: pb1017_repository_identical_repeats
      *> rules: [SR-12.3.8.3-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB1017 - ISO 12.3.8.3 SR1: "If any object-class-name-1,
      *> interface-name-2, program-prototype-name-1,
      *> function-prototype-name-1, intrinsic-function-name-1 or
      *> property-name-1 is specified more than once in the REPOSITORY
      *> paragraph, all the specifications for that name shall be
      *> identical." The rule forbids only a DIFFERENT repeat; an
      *> IDENTICAL one is conforming, whatever the specifier kind and
      *> whatever phrases it carries. Every name below is specified
      *> twice, identically (a spelling in another case is the same
      *> user-defined word, 8.3.2), and the program must compile and
      *> run: the expansion is one class instance (12.3.8.4 GR5), and
      *> the keyword-omitted intrinsic reference MAX(3 5) is 5
      *> (FUNCTION ... INTRINSIC, 12.3.8.4 GR14; MAX).
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1017PBOX.
       END CLASS PB1017PBOX.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1017PHOLD USING ELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ELEM.
       END CLASS PB1017PHOLD.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1017OK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1017PBOX
           CLASS pb1017pbox
           CLASS PB1017PHOLD
           CLASS PB1017PHB EXPANDS PB1017PHOLD USING PB1017PBOX
           CLASS PB1017PHB EXPANDS PB1017PHOLD USING pb1017pbox
           FUNCTION MAX INTRINSIC
           FUNCTION MAX INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       PROCEDURE DIVISION.
           COMPUTE N = MAX(3 5).
           DISPLAY "MAX " N.
           GOBACK.
       END PROGRAM PB1017OK.
      *>--- test
      *> id: pb1084_repository_self_function_specifier
      *> rules: [SR-12.3.8.3-11]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:12.3.8.3 SR11 - a function-specifier naming the function
      *> definition it is written in is ignored (kb/Work PB1084)
      *> RULE §2023:12.3.8.3 SR11: "If the specified function-prototype-
      *>   name-1 is the name of the function definition in which this
      *>   REPOSITORY paragraph is specified, references to
      *>   function-prototype-name-1 are to that function definition
      *>   and this function-specifier is ignored."
      *>   cite.py --check 12.3.8.3 "If the specified function-
      *>   prototype-name-1 is the name of the function definition in
      *>   which this REPOSITORY paragraph is specified" -> OK
      *>   §2023:12.3.8.3 SR11
      *> RULE §2023:12.3.8.4 GR11 NOTE 2: "Literal-5, if specified, is the
      *>   externalized name of the function prototype; otherwise, the
      *>   externalized name is function-prototype-name-1."
      *>   cite.py --check 12.3.8.4 "Literal-5, if specified, is the
      *>   externalized name of the function prototype" -> OK
      *>   §2023:12.3.8.4 GR11a
      *> SET-UP: PB1084O takes TWO arguments and returns 1000.
      *>   PB1084F (one argument, factorial) writes FUNCTION PB1084F AS
      *>   "PB1084O" in its own REPOSITORY and calls itself.
      *>   PB1084P names PB1084F plainly and, as a control, names
      *>   PB1084A AS "PB1084O".
      *> EXPECTED OUTPUT, DERIVED:
      *>   FACT5=0120  SR11: inside PB1084F the self-named specifier is
      *>               ignored, so PB1084F(L-N - 1) is the recursive
      *>               self-call: 5*4*3*2*1 = 120. Applying the AS
      *>               literal would bind the one-argument self-call
      *>               to PB1084O's two formals (a compile error) or,
      *>               if accepted, yield 5*1000.
      *>   ALIAS=1000  control: PB1084A is not the name of the element
      *>               the specifier is written in, so GR11 NOTE 2
      *>               applies and PB1084A(1, 2) activates PB1084O.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB1084O.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       01 L-B PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-A L-B RETURNING L-R.
       P-MAIN.
           MOVE 1000 TO L-R
           GOBACK.
       END FUNCTION PB1084O.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB1084F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB1084F AS "PB1084O".
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-N RETURNING L-R.
       P-MAIN.
           IF L-N <= 1
               MOVE 1 TO L-R
           ELSE
               COMPUTE L-R = L-N * FUNCTION PB1084F(L-N - 1)
           END-IF
           GOBACK.
       END FUNCTION PB1084F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1084P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB1084F
           FUNCTION PB1084A AS "PB1084O".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9(4).
       PROCEDURE DIVISION.
       P-MAIN.
           COMPUTE WS-R = FUNCTION PB1084F(5)
           DISPLAY "FACT5=" WS-R
           COMPUTE WS-R = FUNCTION PB1084A(1, 2)
           DISPLAY "ALIAS=" WS-R
           GOBACK.
       END PROGRAM PB1084P.
      *>--- test
      *> id: pb1083_all_intrinsic_edition_names
      *> rules: [SR-12.3.8.3-13, GR-12.3.8.4-14]
      *> accept: [2014]
      *> portable: unverified
      *>---
      *> FUNCTION ALL INTRINSIC NAMES THE TARGETED EDITION'S FUNCTIONS
      *> (kb/Work PB1083). ISO/IEC 1989:2023 Annex E.2 item 13: "If
      *> FUNCTION ALL INTRINSIC is specified in the REPOSITORY
      *> paragraph, the following new intrinsic function names are
      *> prohibited within the scope of that REPOSITORY paragraph as
      *> user-defined words" - BASECONVERT, CONCAT, CONVERT,
      *> FIND-STRING, MODULE-NAME, SMALLEST-ALGEBRAIC, SUBSTITUTE. They
      *> are COBOL-2023 functions, so under COBOL-2014 §2023:12.3.8.3 SR13
      *> does not reach them and they are ordinary data-names. It used
      *> to refuse all three (COBOL1649) at --std 2014; at 2023 they
      *> are refused (negative/pb1083-all-intrinsic-2023-names).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1083ED.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CONCAT PIC 9 VALUE 1.
       01 FIND-STRING PIC 9 VALUE 2.
       01 BASECONVERT PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           DISPLAY CONCAT FIND-STRING BASECONVERT
           GOBACK.
       END PROGRAM PB1083ED.
      *>--- test
      *> id: pb1086-program-specifier-no-information
      *> rules: [SR-12.3.8.3-14]
      *> portable: unverified
      *>---
      *> kb/Work PB1086. ISO 1989:2023 12.3.8.3 syntax rule 14: "Literal-
      *> 3, if specified, or program-prototype-name-1, if literal-3 is
      *> not specified, shall be one of the following: the name of a
      *> program prototype specified in this compilation group; the name
      *> of a program definition specified previously in this
      *> compilation group; the name of a program for which information
      *> exists in the external repository" (cite.py --check 12.3.8.3 ->
      *> OK 14)). PB1086NOSUCH is none of them: the group defines
      *> neither a prototype nor a definition of it, and an external
      *> repository that holds no information for it (this compilation
      *> reads no other build of that name) cannot supply any. The
      *> specifier is therefore nonconforming wherever it is written,
      *> used by a CALL or not: refused with COBOL5962
      *> (wiseowl/diagnostics/pb1086-program-specifier-no-information.json).
      *> The positive twins are the program prototype of
      *> 8.3.2.2-User-defined-words/pb237_program_prototype (a prototype
      *> of this group) and wiseowl/cases/12.3.8-REPOSITORY/
      *> pb2103_prototype_group_split_across_units (information in the
      *> external repository).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1086SP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB1086NOSUCH.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RAN".
           STOP RUN.
       END PROGRAM PB1086SP.
      *>--- test
      *> id: pb3121_containing_definition_scope
      *> rules: [SR-12.3.8.3-15]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB3121 - a program-prototype-name in scope with no
      *> REPOSITORY entry: 8.4.6.8 (cite.py --check 8.4.6.8 -> OK)
      *> "Program-prototype-names referenced within a source element
      *> shall be either the program-name of a containing program
      *> definition or a program-prototype-name declared in the
      *> REPOSITORY paragraph". 8.4.6.6 is the same sentence over
      *> functions, and its "the containing function definition" is
      *> the function's own (10.2: only an outermost program
      *> definition includes nested programs), so "containing" names
      *> the element's OWN definition and each one enclosing it.
      *> DERIVATION:
      *>   PS1 / PS2 - each a PROTOTYPE whose formal is a restricted
      *>     program-pointer TO ITSELF, no REPOSITORY entry: legal by
      *>     8.4.6.8. Each formal's USAGE clause names its own
      *>     prototype, so the two signatures differ (kb/Work PB4491)
      *>     and 14.9.39.3 SR22 admits no SET between A and B; each is
      *>     SET to NULL, which SR22 admits: MAIN-OK.
      *>   RSELF (RECURSIVE) - CALL RSELF names its own program
      *>     definition as program-prototype-name-1; 11.10.4 GR4 "may
      *>     call itself". N is working storage, shared by the three
      *>     activations: N=3 three times.
      *>   RINNER (contained in RSELF) - TO RSELF names a containing
      *>     program definition: legal; INNER-NULL.
      *>   NRSELF (not recursive) - CALL NRSELF while NRSELF is active:
      *>     14.9.4.4 GR3 f) EC-PROGRAM-RECURSIVE-CALL, the call is
      *>     not successful, ON EXCEPTION runs: NR-EXC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PS1 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PTS IS TYPEDEF USAGE PROGRAM-POINTER TO PS1.
       01 L-P TYPE PTS.
       PROCEDURE DIVISION USING L-P.
       END PROGRAM PS1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PS2 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PTT IS TYPEDEF USAGE PROGRAM-POINTER TO PS2.
       01 L-Q TYPE PTT.
       PROCEDURE DIVISION USING L-Q.
       END PROGRAM PS2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3121M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PS1
           PROGRAM PS2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PTS IS TYPEDEF USAGE PROGRAM-POINTER TO PS1.
       01 A TYPE PTS.
       01 PTT IS TYPEDEF USAGE PROGRAM-POINTER TO PS2.
       01 B TYPE PTT.
       PROCEDURE DIVISION.
       MAIN-P.
           SET A TO NULL
           SET B TO NULL
           IF A = NULL AND B = NULL
               DISPLAY "MAIN-OK"
           END-IF
           CALL "RSELF"
           CALL "NRSELF"
           STOP RUN.
       END PROGRAM PB3121M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSELF RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       RSELF-P.
           ADD 1 TO N
           IF N < 3
               CALL RSELF
           ELSE
               CALL "RINNER"
           END-IF
           DISPLAY "N=" N
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RINNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TO1 IS TYPEDEF USAGE PROGRAM-POINTER TO RSELF.
       01 Q TYPE TO1.
       PROCEDURE DIVISION.
       RINNER-P.
           SET Q TO NULL
           IF Q = NULL
               DISPLAY "INNER-NULL"
           END-IF
           GOBACK.
       END PROGRAM RINNER.
       END PROGRAM RSELF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NRSELF.
       PROCEDURE DIVISION.
       NRSELF-P.
           CALL NRSELF
               ON EXCEPTION DISPLAY "NR-EXC"
               NOT ON EXCEPTION DISPLAY "NR-CALLED"
           END-CALL
           GOBACK.
       END PROGRAM NRSELF.
      *>--- test
      *> id: l1c24_repository_self_class_specifier
      *> rules: [SR-12.3.8.3-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:12.3.8.3 SR5 — a class-specifier naming its own class
      *> definition is ignored
      *> RULE §2023:12.3.8.3 SR5: "If the specified object-class-name-1 is
      *>   the name of the class definition in which this REPOSITORY
      *>   paragraph is specified, references to object-class-name-1
      *>   are to that class definition and this class-specifier is
      *>   ignored."
      *>   cite.py --check 12.3.8.3 "If the specified object-class-
      *>   name-1 is the name of the class definition in which this
      *>   REPOSITORY paragraph is specified" -> OK §2023:12.3.8.3 SR5
      *>   cite.py --check 12.3.8.4 "literal-1, literal-2, literal-3,
      *>   or literal-5 is the externalized name by which the class,
      *>   interface, function, or program, respectively, is known to
      *>   the operating environment" -> OK §2023:12.3.8.4 GR2
      *> SET-UP: class L1C24K's own REPOSITORY writes CLASS L1C24K AS
      *>   "L1C24L"; L1C24L is a real class in this compilation group
      *>   whose factory WHO prints a different line. Only factory
      *>   methods are used (no object creation).
      *> EXPECTED OUTPUT, DERIVED:
      *>   OTHER-CLASS-WHO  control: in the main program the specifier
      *>     CLASS L1C24X AS "L1C24L" is NOT self-named, so by GR2
      *>     L1C24X denotes the class known as L1C24L.
      *>   SELF-CLASS-WHO   inside L1C24K, INVOKE L1C24K "WHO" refers to
      *>     L1C24K itself (SR5): the AS "L1C24L" is ignored. A wrong
      *>     implementation would print OTHER-CLASS-WHO again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C24M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C24K
           CLASS L1C24X AS "L1C24L".
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE L1C24X "WHO".
           INVOKE L1C24K "CALLWHO".
           GOBACK.
       END PROGRAM L1C24M.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C24K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C24K AS "L1C24L".
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
       WHO-P.
           DISPLAY "SELF-CLASS-WHO".
       END METHOD WHO.
       METHOD-ID. CALLWHO.
       PROCEDURE DIVISION.
       CALLWHO-P.
           INVOKE L1C24K "WHO".
       END METHOD CALLWHO.
       END FACTORY.
       END CLASS L1C24K.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C24L.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
       WHO-P.
           DISPLAY "OTHER-CLASS-WHO".
       END METHOD WHO.
       METHOD-ID. CALLWHO.
       PROCEDURE DIVISION.
       CALLWHO-P.
           DISPLAY "OTHER-CLASS-CALLWHO".
       END METHOD CALLWHO.
       END FACTORY.
       END CLASS L1C24L.
      *>--- test
      *> id: l1c24_repository_self_interface_specifier
      *> rules: [SR-12.3.8.3-8]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:12.3.8.3 SR8 — an interface-specifier naming its own
      *> interface definition is ignored
      *> RULE §2023:12.3.8.3 SR8: "If the specified interface-name-2 is the
      *>   name of the interface definition in which this REPOSITORY
      *>   paragraph is specified, references to interface-name-2 are
      *>   to that interface definition and this interface-specifier is
      *>   ignored."
      *>   cite.py --check 12.3.8.3 "If the specified interface-name-2
      *>   is the name of the interface definition in which this
      *>   REPOSITORY paragraph is specified" -> OK §2023:12.3.8.3 SR8
      *>   cite.py --check 12.3.8.4 "literal-1, literal-2, literal-3,
      *>   or literal-5 is the externalized name by which the class,
      *>   interface, function, or program, respectively, is known to
      *>   the operating environment" -> OK §2023:12.3.8.4 GR2
      *> SET-UP: interface L1C24N's own REPOSITORY writes INTERFACE
      *>   L1C24N AS "L1C24O"; L1C24O is a real interface with a
      *>   DIFFERENT method set (ONLYO only), so L1C24N does not conform
      *>   to it. L1C24N's prototype PEER takes an OBJECT REFERENCE
      *>   L1C24N. By SR8 that type is L1C24N itself, so: the factory of
      *>   L1C24P implements PEER with a parameter of type L1C24N (a
      *>   matching signature), and main may pass its L1C24N reference.
      *>   Had the specifier been honoured, the prototype's parameter
      *>   would be L1C24O: the implementation would not match and the
      *>   argument would not conform - the program would not compile.
      *> EXPECTED OUTPUT, DERIVED:
      *>   PEER-CALLED         the factory method PEER runs;
      *>   HELLO-FROM-FACTORY  INVOKE LP "HELLO" inside it reaches the
      *>                       factory object main passed (R = F).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C24Q.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C24P
           INTERFACE L1C24N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE OBJECT REFERENCE FACTORY OF L1C24P.
       01 R USAGE OBJECT REFERENCE L1C24N.
       PROCEDURE DIVISION.
       MAIN-P.
           SET F TO L1C24P.
           SET R TO F.
           INVOKE R "PEER" USING R.
           GOBACK.
       END PROGRAM L1C24Q.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C24O.
       PROCEDURE DIVISION.
       METHOD-ID. ONLYO.
       PROCEDURE DIVISION.
       END METHOD ONLYO.
       END INTERFACE L1C24O.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C24N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1C24N AS "L1C24O".
       PROCEDURE DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
       END METHOD HELLO.
       METHOD-ID. PEER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP USAGE OBJECT REFERENCE L1C24N.
       PROCEDURE DIVISION USING LP.
       END METHOD PEER.
       END INTERFACE L1C24N.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C24P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1C24N.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS L1C24N.
       PROCEDURE DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
       HELLO-P.
           DISPLAY "HELLO-FROM-FACTORY".
       END METHOD HELLO.
       METHOD-ID. PEER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP USAGE OBJECT REFERENCE L1C24N.
       PROCEDURE DIVISION USING LP.
       PEER-P.
           DISPLAY "PEER-CALLED".
           INVOKE LP "HELLO".
       END METHOD PEER.
       END FACTORY.
       END CLASS L1C24P.
