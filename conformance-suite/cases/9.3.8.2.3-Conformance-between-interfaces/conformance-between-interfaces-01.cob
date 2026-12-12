      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4442-implements-pointer-two-prototypes
      *> rules: [GR-9.3.8.2.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB4442 - the IMPLEMENTS twin of
      *> pb4442-override-pointer-two-prototypes: 9.3.11 (cite.py
      *> --check 9.3.11 -> OK 9.3.11) "the interface of the instance
      *> objects of the implementing class shall conform to the
      *> interfaces to be implemented", conformance being 9.3.8.2.3
      *> (OK 9.3.8.2.3 3)), whose rule 3 asks the same USAGE clauses.
      *> IVN's M2 takes a
      *> program-pointer TO Q1, the class's M2 one TO Q2; Q1 and Q2
      *> have ONE signature and two names, so the two USAGE clauses
      *> differ and the pair is refused (COBOL0841).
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
       INTERFACE-ID. IVN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM Q1.
       PROCEDURE DIVISION.
       METHOD-ID. M2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 T1 IS TYPEDEF USAGE PROGRAM-POINTER TO Q1.
       01 LP TYPE T1.
       PROCEDURE DIVISION USING LP.
       END METHOD M2.
       END INTERFACE IVN.

       IDENTIFICATION DIVISION.
       CLASS-ID. IMPLN INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM Q2
           CLASS BASE
           INTERFACE IVN.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IVN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T2 IS TYPEDEF USAGE PROGRAM-POINTER TO Q2.
       PROCEDURE DIVISION.
       METHOD-ID. M2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP TYPE T2.
       PROCEDURE DIVISION USING LP.
           IF LP = NULL DISPLAY "implements null" END-IF.
       END METHOD M2.
       END OBJECT.
       END CLASS IMPLN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4442N3.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM PB4442N3.
      *>--- test
      *> id: pb4442-override-pointer-two-prototypes
      *> rules: [GR-9.3.8.2.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB4442 - 9.3.8.2.3 rule 3 (cite.py --check 9.3.8.2.3
      *> -> OK 9.3.8.2.3 3)) asks the corresponding formal "the same
      *> ... USAGE clauses", and 11.7.3 SR9 (OK 11.7.3 9)) makes an
      *> override obey it. Q1 and Q2 both take one PIC 9(4): ONE
      *> signature, two names. OVSUB's M1 OVERRIDE formal is USAGE
      *> PROGRAM-POINTER TO Q2 over OVBASE's TO Q1: two USAGE clauses,
      *> so the override is refused (COBOL0829), as the same pair as
      *> strongly-typed group members is (rule 7, 8.5.3.1; the sibling
      *> pb4107-group-formal-pointer-two-names). The same-name pair
      *> conforms: the 9.3.8.2.3 case
      *> pb4442_override_pointer_same_prototype_two_type_names.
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
       CLASS-ID. OVBASEN INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM Q1
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 IS TYPEDEF USAGE PROGRAM-POINTER TO Q1.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP TYPE T1.
       PROCEDURE DIVISION USING LP.
           DISPLAY "base".
       END METHOD M1.
       END OBJECT.
       END CLASS OVBASEN.

       IDENTIFICATION DIVISION.
       CLASS-ID. OVSUBN INHERITS FROM OVBASEN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM Q2
           CLASS OVBASEN.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T2 IS TYPEDEF USAGE PROGRAM-POINTER TO Q2.
       PROCEDURE DIVISION.
       METHOD-ID. M1 OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP TYPE T2.
       PROCEDURE DIVISION USING LP.
           DISPLAY "override".
       END METHOD M1.
       END OBJECT.
       END CLASS OVSUBN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4442N1.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM PB4442N1.
      *>--- test
      *> id: pb1012_strong_type_override_factory
      *> rules: [GR-9.3.8.2.3-3, GR-9.3.8.2.3-4, GR-9.3.8.2.3-6, GR-9.3.8.2.3-7]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:9.3.8.2.3 GR7 over its two other askers — an OVERRIDE
      *>   (§2023:11.7.3 SR9) and a FACTORY IMPLEMENTS (§2023:11.4.3 SR2) — with
      *>   strongly-typed formal and returning items of the SAME type
      *> Rule: "If either of the corresponding formal parameters or
      *>   returning items in interface-1 or interface-2 is a
      *>   strongly-typed group item, both are of the same type."
      *> cite.py --check 9.3.8.2.3 "If either of the corresponding
      *>   formal parameters or returning items in interface-1 or
      *>   interface-2 is a strongly-typed group item, both are of the
      *>   same type" -> OK  §2023:9.3.8.2.3 GR7  (Conformance between
      *>   interfaces)
      *> cite.py --check 8.5.3.1 "Two type declarations are considered
      *>   equivalent when they have the same type-name, both have the
      *>   same presence or absence of the EXTERNAL clause and the
      *>   STRONG phrase" -> OK  §2023:8.5.3.1   (General)
      *> cite.py --check 11.7.3 "the parameter declarations, returning
      *>   item, and exceptions that may be raised on the procedure
      *>   division header shall obey the rules of conformance
      *>   according to 9.3.8.2.3" -> OK  §2023:11.7.3 SR9  (Syntax rules)
      *> cite.py --check 11.4.3 "Each method prototype in each
      *>   implemented interface shall be such that the factory
      *>   interface of this class conforms to all implemented
      *>   interfaces" -> OK  §2023:11.4.3 SR2  (Syntax rules)
      *> cite.py --check 10.6.2 "The data division may contain only a
      *>   linkage section" -> OK  §2023:10.6.2 SR4e  (Syntax rules)
      *> The IMPLEMENTS-on-OBJECT asker is
      *>   conformance:cases/9.3.8.2.3-Conformance-between-interfaces/l1c05_oo_strong_type_same_type. Here:
      *>   1) the FACTORY of PB1012A IMPLEMENTS PB1012I, whose FSWAP
      *>      prototype takes and returns the strong type TT (declared
      *>      in the prototype's linkage section, the only data section
      *>      §2023:10.6.2 SR4e allows); the factory method declares an
      *>      EQUIVALENT TT (§2023:8.5.3.1: same type-name, STRONG on both,
      *>      no EXTERNAL, one PIC X(4) at the same position), so the
      *>      factory interface conforms;
      *>   2) PB1012B's SHOW overrides PB1012A's with an equivalent TT
      *>      formal, an identical PIC 9(3)V99 formal and an identical
      *>      PIC X(6) RETURNING item (rules 3, 4 and 6 as well), so
      *>      the override conforms and dispatches to PB1012B.
      *> Derivation: FSWAP receives "ABCD" -> "FGOT=ABCD" and returns
      *>   "WXYZ" -> "FRET=WXYZ"; SHOW through a PB1012A reference to a
      *>   PB1012B object runs the override: TT-F "PQRS" and 123.45 in
      *>   PIC 9(3)V99 (DISPLAY shows its five digits, no point) ->
      *>   "BGOT=PQRS 12345", returning "OVERRD" -> "SRET=OVERRD".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1012P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1012A
           CLASS PB1012B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 TT-F PIC X(4).
       01 W-O USAGE OBJECT REFERENCE PB1012A.
       01 W-P TYPE TT.
       01 W-R TYPE TT.
       01 W-N PIC 9(3)V99.
       01 W-S PIC X(6).
       PROCEDURE DIVISION.
       MAIN.
           MOVE "ABCD" TO TT-F OF W-P.
           INVOKE PB1012A "FSWAP" USING W-P RETURNING W-R.
           DISPLAY "FRET=" TT-F OF W-R.
           INVOKE PB1012B "NEW" RETURNING W-O.
           MOVE "PQRS" TO TT-F OF W-P.
           MOVE 123.45 TO W-N.
           INVOKE W-O "SHOW" USING W-P W-N RETURNING W-S.
           DISPLAY "SRET=" W-S.
           GOBACK.
       END PROGRAM PB1012P.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB1012I.
       PROCEDURE DIVISION.
       METHOD-ID. FSWAP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 TT-F PIC X(4).
       01 LK-P TYPE TT.
       01 LK-R TYPE TT.
       PROCEDURE DIVISION USING LK-P RETURNING LK-R.
       END METHOD FSWAP.
       END INTERFACE PB1012I.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1012A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE PB1012I.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS PB1012I.
       PROCEDURE DIVISION.
       METHOD-ID. FSWAP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 TT-F PIC X(4).
       01 LK-P TYPE TT.
       01 LK-R TYPE TT.
       PROCEDURE DIVISION USING LK-P RETURNING LK-R.
       MAIN.
           DISPLAY "FGOT=" TT-F OF LK-P.
           MOVE "WXYZ" TO TT-F OF LK-R.
       END METHOD FSWAP.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 TT-F PIC X(4).
       01 LK-T TYPE TT.
       01 LK-N PIC 9(3)V99.
       01 LK-R PIC X(6).
       PROCEDURE DIVISION USING LK-T LK-N RETURNING LK-R.
       MAIN.
           DISPLAY "AGOT=" TT-F OF LK-T " " LK-N.
           MOVE "BASEA" TO LK-R.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB1012A.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1012B INHERITS FROM PB1012A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1012A.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 TT-F PIC X(4).
       01 LK-T TYPE TT.
       01 LK-N PIC 9(3)V99.
       01 LK-R PIC X(6).
       PROCEDURE DIVISION USING LK-T LK-N RETURNING LK-R.
       MAIN.
           DISPLAY "BGOT=" TT-F OF LK-T " " LK-N.
           MOVE "OVERRD" TO LK-R.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB1012B.
      *>--- test
      *> id: pb4442_override_pointer_same_prototype_two_type_names
      *> rules: [GR-9.3.8.2.3-3, GR-9.3.8.2.3-6]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB4442 - 9.3.8.2.3 rule 3 (cite.py --check 9.3.8.2.3
      *> -> OK 9.3.8.2.3 3)): the formal of the method in interface-1
      *> "has the same ALIGNED, ANY LENGTH, BLANK WHEN ZERO, DYNAMIC
      *> LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses", rule 6
      *> (OK 9.3.8.2.3 6)) the same of the returning item, and 11.7.3
      *> SR9 (OK 11.7.3 9)) makes an override obey them. A restricted
      *> program-pointer's USAGE clause is USAGE PROGRAM-POINTER TO
      *> prototype-name, so the pair conforms exactly when both name
      *> the same prototype. The two type-names (T1 in OVBASE, T3 in
      *> OVSUB) are no clause of rule 3: only a strongly-typed group
      *> is compared by its type (rule 7).
      *> OVSUB's M1 (USING T3, TO Q1) overrides OVBASE's M1 (USING T1,
      *> TO Q1), and its M2 (RETURNING T3, TO Q1) overrides OVBASE's
      *> M2 (RETURNING T1, TO Q1): both name Q1, so both conform and
      *> the subclass's bodies run. The pair written over two
      *> prototypes Q1 / Q2 of ONE signature is refused:
      *> wiseowl/diagnostics/pb4442-override-pointer-two-prototypes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q1 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM Q1.
       IDENTIFICATION DIVISION.
       CLASS-ID. OVBASE INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM Q1
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 IS TYPEDEF USAGE PROGRAM-POINTER TO Q1.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP TYPE T1.
       PROCEDURE DIVISION USING LP.
           DISPLAY "base WRONG".
       END METHOD M1.
       METHOD-ID. M2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR TYPE T1.
       PROCEDURE DIVISION RETURNING LR.
           DISPLAY "base WRONG".
       END METHOD M2.
       END OBJECT.
       END CLASS OVBASE.

       IDENTIFICATION DIVISION.
       CLASS-ID. OVSUB INHERITS FROM OVBASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM Q1
           CLASS OVBASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T3 IS TYPEDEF USAGE PROGRAM-POINTER TO Q1.
       PROCEDURE DIVISION.
       METHOD-ID. M1 OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP TYPE T3.
       PROCEDURE DIVISION USING LP.
           IF LP = NULL DISPLAY "override formal null" END-IF.
       END METHOD M1.
       METHOD-ID. M2 OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR TYPE T3.
       PROCEDURE DIVISION RETURNING LR.
           SET LR TO NULL
           DISPLAY "override returning".
       END METHOD M2.
       END OBJECT.
       END CLASS OVSUB.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4442OK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM Q1
           CLASS OVSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 IS TYPEDEF USAGE PROGRAM-POINTER TO Q1.
       01 A TYPE T1.
       01 R TYPE T1.
       01 O USAGE OBJECT REFERENCE OVSUB.
       PROCEDURE DIVISION.
       MAIN-P.
           SET A TO NULL
           INVOKE OVSUB "NEW" RETURNING O
           INVOKE O "M1" USING BY CONTENT A
           INVOKE O "M2" RETURNING R
           STOP RUN.
       END PROGRAM PB4442OK.
      *>--- test
      *> id: l1c05-oo-returning-absent-in-impl
      *> rules: [GR-9.3.8.2.3-4]
      *> portable: unverified
      *>---
      *> ISO §2023:9.3.8.2.3 GR4 — RETURNING presence differs: the
      *>   prototype has RETURNING and the implementation has none
      *> Rule: "The presence or absence of the procedure division
      *>   RETURNING phrase is the same."
      *> cite.py --check 9.3.8.2.3 "The presence or absence of the
      *>   procedure division RETURNING phrase is the same" -> OK
      *>   §2023:9.3.8.2.3 GR4  (Conformance between interfaces)
      *> cite.py --check 11.8.3 "Each method prototype in each
      *>   implemented interface shall be such that the object interface
      *>   of this class conforms to all implemented interfaces" -> OK
      *>   §2023:11.8.3 SR2  (Syntax rules)
      *> Interface-1 = the object interface of class L1C05PC,
      *>   interface-2 = L1C05PI (the class IMPLEMENTS it). Method ADDV
      *>   is identical on both sides (one BY REFERENCE PIC 9(4) formal)
      *>   EXCEPT that the prototype has RETURNING and the
      *>   implementation has none, so the object interface does not
      *>   conform and §2023:11.8.3 SR2 is violated: COBOL0841 (the
      *>   IMPLEMENTS conformance diagnostic). Control: with RETURNING
      *>   LK-R on both sides the same source compiles.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C05PI.
       PROCEDURE DIVISION.
       METHOD-ID. ADDV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9(4).
       01 LK-R PIC 9(4).
       PROCEDURE DIVISION USING LK-V RETURNING LK-R.
       END METHOD ADDV.
       END INTERFACE L1C05PI.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C05PC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1C05PI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS L1C05PI.
       PROCEDURE DIVISION.
       METHOD-ID. ADDV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9(4).
       01 LK-R PIC 9(4).
       PROCEDURE DIVISION USING LK-V.
       MAIN.
           CONTINUE.
       END METHOD ADDV.
       END OBJECT.
       END CLASS L1C05PC.
      *>--- test
      *> id: l1c05-oo-returning-extra-in-impl
      *> rules: [GR-9.3.8.2.3-4]
      *> portable: unverified
      *>---
      *> ISO §2023:9.3.8.2.3 GR4 — RETURNING presence differs: the
      *>   implementation has RETURNING and the prototype has none
      *> Rule: "The presence or absence of the procedure division
      *>   RETURNING phrase is the same."
      *> cite.py --check 9.3.8.2.3 "The presence or absence of the
      *>   procedure division RETURNING phrase is the same" -> OK
      *>   §2023:9.3.8.2.3 GR4  (Conformance between interfaces)
      *> cite.py --check 11.8.3 "Each method prototype in each
      *>   implemented interface shall be such that the object interface
      *>   of this class conforms to all implemented interfaces" -> OK
      *>   §2023:11.8.3 SR2  (Syntax rules)
      *> Interface-1 = the object interface of class L1C05QC,
      *>   interface-2 = L1C05QI (the class IMPLEMENTS it). Method ADDV
      *>   is identical on both sides (one BY REFERENCE PIC 9(4) formal)
      *>   EXCEPT that the implementation has RETURNING and the
      *>   prototype has none, so the object interface does not conform
      *>   and §2023:11.8.3 SR2 is violated: COBOL0841 (the IMPLEMENTS
      *>   conformance diagnostic). Control: with RETURNING LK-R on both
      *>   sides the same source compiles.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C05QI.
       PROCEDURE DIVISION.
       METHOD-ID. ADDV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9(4).
       01 LK-R PIC 9(4).
       PROCEDURE DIVISION USING LK-V.
       END METHOD ADDV.
       END INTERFACE L1C05QI.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C05QC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1C05QI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS L1C05QI.
       PROCEDURE DIVISION.
       METHOD-ID. ADDV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9(4).
       01 LK-R PIC 9(4).
       PROCEDURE DIVISION USING LK-V RETURNING LK-R.
       MAIN.
           CONTINUE.
       END METHOD ADDV.
       END OBJECT.
       END CLASS L1C05QC.
      *>--- test
      *> id: l1c05-oo-returning-only-dropped
      *> rules: [GR-9.3.8.2.3-5]
      *> portable: unverified
      *>---
      *> ISO §2023:9.3.8.2.3 GR5c.1 — prototype returns X ONLY,
      *>   implementation drops ONLY
      *> Rule: "If the returning item in interface-2 is described with
      *>   the ONLY phrase, the returning item in interface-1 shall be
      *>   described with the ONLY phrase and the same
      *>   object-class-name."
      *> cite.py --check 9.3.8.2.3 "If the returning item in interface-2
      *>   is described with the ONLY phrase, the returning item in
      *>   interface-1 shall be described with the ONLY phrase and the
      *>   same object-class-name" -> OK  §2023:9.3.8.2.3 GR5 2. c)
      *>   (Conformance between interfaces)
      *> cite.py --check 11.8.3 "Each method prototype in each
      *>   implemented interface shall be such that the object interface
      *>   of this class conforms to all implemented interfaces" -> OK
      *>   §2023:11.8.3 SR2  (Syntax rules)
      *> Interface-2 = L1C05SI (GETX RETURNING OBJECT REFERENCE L1C05SX
      *>   ONLY); interface-1 = the object interface of L1C05SC, whose
      *>   GETX returns OBJECT REFERENCE L1C05SX WITHOUT ONLY: the same
      *>   class, but not "described with the ONLY phrase", so it does
      *>   not conform and §2023:11.8.3 SR2 is violated: COBOL0841.
      *>   Everything else is identical to the admitted
      *>   conformance:cases/9.3.8.2.3-Conformance-between-interfaces/l1c05_oo_returning_only_same_class.
       IDENTIFICATION DIVISION.
       CLASS-ID. L1C05SX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "SPEAK-L1C05SX".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS L1C05SX.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C05SY INHERITS FROM L1C05SX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C05SX.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "SPEAK-L1C05SY".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS L1C05SY.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C05SI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C05SX.
       PROCEDURE DIVISION.
       METHOD-ID. GETX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R USAGE OBJECT REFERENCE L1C05SX ONLY.
       PROCEDURE DIVISION RETURNING LK-R.
       END METHOD GETX.
       END INTERFACE L1C05SI.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C05SC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C05SX
           CLASS L1C05SY
           INTERFACE L1C05SI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS L1C05SI.
       PROCEDURE DIVISION.
       METHOD-ID. GETX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R USAGE OBJECT REFERENCE L1C05SX.
       PROCEDURE DIVISION RETURNING LK-R.
       MAIN.
           INVOKE L1C05SX "NEW" RETURNING LK-R.
       END METHOD GETX.
       END OBJECT.
       END CLASS L1C05SC.
      *>--- test
      *> id: l1c05-oo-returning-only-subclass
      *> rules: [GR-9.3.8.2.3-5]
      *> portable: unverified
      *>---
      *> ISO §2023:9.3.8.2.3 GR5c.1 — prototype returns X ONLY,
      *>   implementation Y ONLY (a subclass)
      *> Rule: "If the returning item in interface-2 is described with
      *>   the ONLY phrase, the returning item in interface-1 shall be
      *>   described with the ONLY phrase and the same
      *>   object-class-name."
      *> cite.py --check 9.3.8.2.3 "If the returning item in interface-2
      *>   is described with the ONLY phrase, the returning item in
      *>   interface-1 shall be described with the ONLY phrase and the
      *>   same object-class-name" -> OK  §2023:9.3.8.2.3 GR5 2. c)
      *>   (Conformance between interfaces)
      *> cite.py --check 11.8.3 "Each method prototype in each
      *>   implemented interface shall be such that the object interface
      *>   of this class conforms to all implemented interfaces" -> OK
      *>   §2023:11.8.3 SR2  (Syntax rules)
      *> Interface-2 = L1C05TI (GETX RETURNING OBJECT REFERENCE L1C05TX
      *>   ONLY); interface-1 = the object interface of L1C05TC, whose
      *>   GETX returns OBJECT REFERENCE L1C05TY ONLY where L1C05TY
      *>   INHERITS FROM L1C05TX: ONLY is present but the
      *>   object-class-name is not "the same" (rule 5 c) 2., which
      *>   admits a subclass, applies only WITHOUT ONLY), so it does not
      *>   conform and §2023:11.8.3 SR2 is violated: COBOL0841.
       IDENTIFICATION DIVISION.
       CLASS-ID. L1C05TX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "SPEAK-L1C05TX".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS L1C05TX.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C05TY INHERITS FROM L1C05TX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C05TX.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "SPEAK-L1C05TY".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS L1C05TY.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C05TI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C05TX.
       PROCEDURE DIVISION.
       METHOD-ID. GETX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R USAGE OBJECT REFERENCE L1C05TX ONLY.
       PROCEDURE DIVISION RETURNING LK-R.
       END METHOD GETX.
       END INTERFACE L1C05TI.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C05TC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C05TX
           CLASS L1C05TY
           INTERFACE L1C05TI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS L1C05TI.
       PROCEDURE DIVISION.
       METHOD-ID. GETX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R USAGE OBJECT REFERENCE L1C05TY ONLY.
       PROCEDURE DIVISION RETURNING LK-R.
       MAIN.
           INVOKE L1C05TY "NEW" RETURNING LK-R.
       END METHOD GETX.
       END OBJECT.
       END CLASS L1C05TC.
      *>--- test
      *> id: l1c05_oo_returning_only_same_class
      *> rules: [GR-9.3.8.2.3-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:9.3.8.2.3 GR5c.1 — prototype returns X ONLY;
      *>   implementation X ONLY conforms
      *> Rule: "If the returning item in interface-2 is described with
      *>   the ONLY phrase, the returning item in interface-1 shall be
      *>   described with the ONLY phrase and the same
      *>   object-class-name."
      *> cite.py --check 9.3.8.2.3 "If the returning item in interface-2
      *>   is described with the ONLY phrase, the returning item in
      *>   interface-1 shall be described with the ONLY phrase and the
      *>   same object-class-name" -> OK  §2023:9.3.8.2.3 GR5 2. c)
      *>   (Conformance between interfaces)
      *> cite.py --check 11.8.3 "Each method prototype in each
      *>   implemented interface shall be such that the object interface
      *>   of this class conforms to all implemented interfaces" -> OK
      *>   §2023:11.8.3 SR2  (Syntax rules)
      *> The admitting arm: interface-2 = the interface L1C05RI, whose
      *>   GETX returns OBJECT REFERENCE L1C05RX ONLY; interface-1 = the
      *>   object interface of L1C05RC, which IMPLEMENTS L1C05RI and
      *>   whose GETX returns OBJECT REFERENCE L1C05RX ONLY: the ONLY
      *>   phrase and the same object-class-name, so interface-1
      *>   conforms and the program compiles. The rejecting arms are
      *>   negative/l1c05-oo-returning-only-dropped (no ONLY) and
      *>   negative/l1c05-oo-returning-only-subclass (a subclass ONLY).
      *> Derivation: GETX returns a new L1C05RX instance; SPEAK on it ->
      *>   "SPEAK-L1C05RX".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C05R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C05RC
           CLASS L1C05RX
           INTERFACE L1C05RI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-C USAGE OBJECT REFERENCE L1C05RI.
       01 W-X USAGE OBJECT REFERENCE L1C05RX ONLY.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE L1C05RC "NEW" RETURNING W-C.
           INVOKE W-C "GETX" RETURNING W-X.
           INVOKE W-X "SPEAK".
           GOBACK.
       END PROGRAM L1C05R.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C05RX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "SPEAK-L1C05RX".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS L1C05RX.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C05RY INHERITS FROM L1C05RX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C05RX.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "SPEAK-L1C05RY".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS L1C05RY.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C05RI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C05RX.
       PROCEDURE DIVISION.
       METHOD-ID. GETX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R USAGE OBJECT REFERENCE L1C05RX ONLY.
       PROCEDURE DIVISION RETURNING LK-R.
       END METHOD GETX.
       END INTERFACE L1C05RI.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C05RC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS L1C05RX
           CLASS L1C05RY
           INTERFACE L1C05RI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS L1C05RI.
       PROCEDURE DIVISION.
       METHOD-ID. GETX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R USAGE OBJECT REFERENCE L1C05RX ONLY.
       PROCEDURE DIVISION RETURNING LK-R.
       MAIN.
           INVOKE L1C05RX "NEW" RETURNING LK-R.
       END METHOD GETX.
       END OBJECT.
       END CLASS L1C05RC.
      *>--- test
      *> id: pb4442-override-returning-pointer-two-prototypes
      *> rules: [GR-9.3.8.2.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB4442 - 9.3.8.2.3 rule 6 (cite.py --check 9.3.8.2.3
      *> -> OK 9.3.8.2.3 6)): "the corresponding returning item has
      *> the same ALIGNED, ... and USAGE clauses", and 11.7.3 SR9 (OK
      *> 11.7.3 9)) makes an override obey it. Q1 and Q2 take one
      *> PIC 9(4): ONE signature, two names. OVSUBR's M1 OVERRIDE
      *> RETURNS a program-pointer TO Q2 where OVBASER's M1 returns
      *> TO Q1: two USAGE clauses, so the override is refused
      *> (COBOL0829), the returning twin of
      *> pb4442-override-pointer-two-prototypes.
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
       CLASS-ID. OVBASER INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM Q1
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 IS TYPEDEF USAGE PROGRAM-POINTER TO Q1.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR TYPE T1.
       PROCEDURE DIVISION RETURNING LR.
           SET LR TO NULL.
       END METHOD M1.
       END OBJECT.
       END CLASS OVBASER.

       IDENTIFICATION DIVISION.
       CLASS-ID. OVSUBR INHERITS FROM OVBASER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM Q2
           CLASS OVBASER.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T2 IS TYPEDEF USAGE PROGRAM-POINTER TO Q2.
       PROCEDURE DIVISION.
       METHOD-ID. M1 OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR TYPE T2.
       PROCEDURE DIVISION RETURNING LR.
           SET LR TO NULL.
       END METHOD M1.
       END OBJECT.
       END CLASS OVSUBR.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4442N2.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM PB4442N2.
      *>--- test
      *> id: l1c05-oo-strong-type-other-name
      *> rules: [GR-9.3.8.2.3-7]
      *> portable: unverified
      *>---
      *> ISO §2023:9.3.8.2.3 GR7 — the formal is strong type TU: identical
      *>   layout, other type-name
      *> Rule: "If either of the corresponding formal parameters or
      *>   returning items in interface-1 or interface-2 is a
      *>   strongly-typed group item, both are of the same type."
      *> cite.py --check 9.3.8.2.3 "If either of the corresponding
      *>   formal parameters or returning items in interface-1 or
      *>   interface-2 is a strongly-typed group item, both are of the
      *>   same type" -> OK  §2023:9.3.8.2.3 GR7  (Conformance between
      *>   interfaces)
      *> cite.py --check 8.5.3.1 "Two type declarations are considered
      *>   equivalent when they have the same type-name, both have the
      *>   same presence or absence of the EXTERNAL clause and the
      *>   STRONG phrase" -> OK  §2023:8.5.3.1   (General)
      *> cite.py --check 11.8.3 "Each method prototype in each
      *>   implemented interface shall be such that the object interface
      *>   of this class conforms to all implemented interfaces" -> OK
      *>   §2023:11.8.3 SR2  (Syntax rules)
      *> Interface-2 = L1C05VI (SWAPT USING LK-P RETURNING LK-R, both
      *>   TYPE TT, TT a STRONG group of one PIC X(4)); interface-1 =
      *>   the object interface of L1C05VC, which IMPLEMENTS L1C05VI.
      *>   Everything else matches
      *>   conformance:cases/9.3.8.2.3-Conformance-between-interfaces/l1c05_oo_strong_type_same_type; only the
      *>   item named above is not "of the same type" (§2023:8.5.3.1), so the
      *>   object interface does not conform and §2023:11.8.3 SR2 is
      *>   violated: COBOL0841.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C05VI.
       PROCEDURE DIVISION.
       METHOD-ID. SWAPT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 TT-F PIC X(4).
       01 LK-P TYPE TT.
       01 LK-R TYPE TT.
       PROCEDURE DIVISION USING LK-P RETURNING LK-R.
       END METHOD SWAPT.
       END INTERFACE L1C05VI.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C05VC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1C05VI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS L1C05VI.
       PROCEDURE DIVISION.
       METHOD-ID. SWAPT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 TT-F PIC X(4).
       01 TU TYPEDEF STRONG.
          05 TU-F PIC X(4).
       01 LK-P TYPE TU.
       01 LK-R TYPE TT.
       PROCEDURE DIVISION USING LK-P RETURNING LK-R.
       MAIN.
           CONTINUE.
       END METHOD SWAPT.
       END OBJECT.
       END CLASS L1C05VC.
      *>--- test
      *> id: l1c05-oo-strong-type-returning-other
      *> rules: [GR-9.3.8.2.3-7]
      *> portable: unverified
      *>---
      *> ISO §2023:9.3.8.2.3 GR7 — the RETURNING item is strong type TU:
      *>   identical layout, other type-name
      *> Rule: "If either of the corresponding formal parameters or
      *>   returning items in interface-1 or interface-2 is a
      *>   strongly-typed group item, both are of the same type."
      *> cite.py --check 9.3.8.2.3 "If either of the corresponding
      *>   formal parameters or returning items in interface-1 or
      *>   interface-2 is a strongly-typed group item, both are of the
      *>   same type" -> OK  §2023:9.3.8.2.3 GR7  (Conformance between
      *>   interfaces)
      *> cite.py --check 8.5.3.1 "Two type declarations are considered
      *>   equivalent when they have the same type-name, both have the
      *>   same presence or absence of the EXTERNAL clause and the
      *>   STRONG phrase" -> OK  §2023:8.5.3.1   (General)
      *> cite.py --check 11.8.3 "Each method prototype in each
      *>   implemented interface shall be such that the object interface
      *>   of this class conforms to all implemented interfaces" -> OK
      *>   §2023:11.8.3 SR2  (Syntax rules)
      *> Interface-2 = L1C05XI (SWAPT USING LK-P RETURNING LK-R, both
      *>   TYPE TT, TT a STRONG group of one PIC X(4)); interface-1 =
      *>   the object interface of L1C05XC, which IMPLEMENTS L1C05XI.
      *>   Everything else matches
      *>   conformance:cases/9.3.8.2.3-Conformance-between-interfaces/l1c05_oo_strong_type_same_type; only the
      *>   item named above is not "of the same type" (§2023:8.5.3.1), so the
      *>   object interface does not conform and §2023:11.8.3 SR2 is
      *>   violated: COBOL0841.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C05XI.
       PROCEDURE DIVISION.
       METHOD-ID. SWAPT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 TT-F PIC X(4).
       01 LK-P TYPE TT.
       01 LK-R TYPE TT.
       PROCEDURE DIVISION USING LK-P RETURNING LK-R.
       END METHOD SWAPT.
       END INTERFACE L1C05XI.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C05XC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1C05XI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS L1C05XI.
       PROCEDURE DIVISION.
       METHOD-ID. SWAPT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 TT-F PIC X(4).
       01 TU TYPEDEF STRONG.
          05 TU-F PIC X(4).
       01 LK-P TYPE TT.
       01 LK-R TYPE TU.
       PROCEDURE DIVISION USING LK-P RETURNING LK-R.
       MAIN.
           CONTINUE.
       END METHOD SWAPT.
       END OBJECT.
       END CLASS L1C05XC.
