      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c05-oo-strong-type-vs-plain-group
      *> rules: [GR-9.3.8.2.3-7]
      *> portable: unverified
      *>---
      *> ISO §2023:9.3.8.2.3 GR7 — the formal is a plain (not strongly
      *>   typed) group of the same width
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
      *> Interface-2 = L1C05WI (SWAPT USING LK-P RETURNING LK-R, both
      *>   TYPE TT, TT a STRONG group of one PIC X(4)); interface-1 =
      *>   the object interface of L1C05WC, which IMPLEMENTS L1C05WI.
      *>   Everything else matches
      *>   conformance:cases/9.3.8.2.3-Conformance-between-interfaces/l1c05_oo_strong_type_same_type; only the
      *>   item named above is not "of the same type" (§2023:8.5.3.1), so the
      *>   object interface does not conform and §2023:11.8.3 SR2 is
      *>   violated: COBOL0841.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C05WI.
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
       END INTERFACE L1C05WI.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C05WC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1C05WI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS L1C05WI.
       PROCEDURE DIVISION.
       METHOD-ID. SWAPT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 TT-F PIC X(4).
       01 LK-P.
          05 LK-P-F PIC X(4).
       01 LK-R TYPE TT.
       PROCEDURE DIVISION USING LK-P RETURNING LK-R.
       MAIN.
           CONTINUE.
       END METHOD SWAPT.
       END OBJECT.
       END CLASS L1C05WC.
      *>--- test
      *> id: l1c05_oo_strong_type_same_type
      *> rules: [GR-9.3.8.2.3-7]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:9.3.8.2.3 GR7 — strongly-typed formal and returning
      *>   items of the SAME type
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
      *> cite.py --check 10.6.2 "The data division may contain only a
      *>   linkage section" -> OK  §2023:10.6.2 SR4e  (Syntax rules)
      *> cite.py --check 11.8.3 "Each method prototype in each
      *>   implemented interface shall be such that the object interface
      *>   of this class conforms to all implemented interfaces" -> OK
      *>   §2023:11.8.3 SR2  (Syntax rules)
      *> The admitting arm: interface-2 = L1C05UI, whose SWAPT has a
      *>   USING formal and a RETURNING item of the strong type TT (a
      *>   TYPEDEF STRONG in the prototype's linkage section, the only
      *>   data section §2023:10.6.2 SR4e allows); interface-1 = the object
      *>   interface of L1C05UC (IMPLEMENTS L1C05UI), whose SWAPT
      *>   declares an EQUIVALENT TT (§2023:8.5.3.1: same type-name, same
      *>   STRONG, no EXTERNAL, same elementary layout) for both: the
      *>   same type, so it conforms, the program compiles and the call
      *>   runs. Rejecting arms:
      *>   negative/l1c05-oo-strong-type-other-name, -vs-plain-group,
      *>   -returning-other.
      *> Derivation: SWAPT receives "ABCD" -> "GOT=ABCD"; it returns
      *>   "WXYZ" -> "RET=WXYZ".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C05U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C05UC
           INTERFACE L1C05UI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 TT-F PIC X(4).
       01 W-C USAGE OBJECT REFERENCE L1C05UI.
       01 W-P TYPE TT.
       01 W-R TYPE TT.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE L1C05UC "NEW" RETURNING W-C.
           MOVE "ABCD" TO TT-F OF W-P.
           INVOKE W-C "SWAPT" USING W-P RETURNING W-R.
           DISPLAY "RET=" TT-F OF W-R.
           GOBACK.
       END PROGRAM L1C05U.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C05UI.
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
       END INTERFACE L1C05UI.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C05UC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE L1C05UI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS L1C05UI.
       PROCEDURE DIVISION.
       METHOD-ID. SWAPT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 TT-F PIC X(4).
       01 LK-P TYPE TT.
       01 LK-R TYPE TT.
       PROCEDURE DIVISION USING LK-P RETURNING LK-R.
       MAIN.
           DISPLAY "GOT=" TT-F OF LK-P.
           MOVE "WXYZ" TO TT-F OF LK-R.
       END METHOD SWAPT.
       END OBJECT.
       END CLASS L1C05UC.
      *>--- test
      *> id: pb1012-strong-type-factory-strong-one-side
      *> rules: [GR-9.3.8.2.3-7]
      *> portable: unverified
      *>---
      *> ISO §2023:9.3.8.2.3 GR7 through §2023:11.4.3 SR2 — a FACTORY that
      *>   IMPLEMENTS a prototype whose strong type it redeclares
      *>   WITHOUT the STRONG phrase
      *> Rule: "If either of the corresponding formal parameters or
      *>   returning items in interface-1 or interface-2 is a
      *>   strongly-typed group item, both are of the same type."
      *> cite.py --check 9.3.8.2.3 "If either of the corresponding
      *>   formal parameters or returning items in interface-1 or
      *>   interface-2 is a strongly-typed group item, both are of the
      *>   same type" -> OK  §2023:9.3.8.2.3 GR7  (Conformance between
      *>   interfaces)
      *> cite.py --check 8.5.3.1 "both have the same presence or
      *>   absence of the EXTERNAL clause and the STRONG phrase" -> OK
      *>   §2023:8.5.3.1   (General)
      *> cite.py --check 11.4.3 "Each method prototype in each
      *>   implemented interface shall be such that the factory
      *>   interface of this class conforms to all implemented
      *>   interfaces" -> OK  §2023:11.4.3 SR2  (Syntax rules)
      *> Interface-2 = PB1012NI (SWAPT USING LK-P, TYPE TT, TT a
      *>   TYPEDEF STRONG group of one PIC X(4)); interface-1 = the
      *>   factory interface of PB1012NC, which IMPLEMENTS PB1012NI.
      *>   The factory method's TT has the same type-name and layout
      *>   but no STRONG phrase, so the two declarations are not
      *>   equivalent (§2023:8.5.3.1): the prototype's formal is a
      *>   strongly-typed group item and the method's is not of its
      *>   type, so the factory interface does not conform and
      *>   §2023:11.4.3 SR2 is violated: COBOL0841.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB1012NI.
       PROCEDURE DIVISION.
       METHOD-ID. SWAPT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 TT-F PIC X(4).
       01 LK-P TYPE TT.
       PROCEDURE DIVISION USING LK-P.
       END METHOD SWAPT.
       END INTERFACE PB1012NI.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1012NC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE PB1012NI.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS PB1012NI.
       PROCEDURE DIVISION.
       METHOD-ID. SWAPT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TT TYPEDEF.
          05 TT-F PIC X(4).
       01 LK-P TYPE TT.
       PROCEDURE DIVISION USING LK-P.
       MAIN.
           CONTINUE.
       END METHOD SWAPT.
       END FACTORY.
       END CLASS PB1012NC.
      *>--- test
      *> id: pb1012-strong-type-override-layout-differs
      *> rules: [GR-9.3.8.2.3-7]
      *> portable: unverified
      *>---
      *> ISO §2023:9.3.8.2.3 GR7 through §2023:11.7.3 SR9 — an OVERRIDE whose
      *>   strong type has the SAME type-name but a different layout
      *> Rule: "If either of the corresponding formal parameters or
      *>   returning items in interface-1 or interface-2 is a
      *>   strongly-typed group item, both are of the same type."
      *> cite.py --check 9.3.8.2.3 "If either of the corresponding
      *>   formal parameters or returning items in interface-1 or
      *>   interface-2 is a strongly-typed group item, both are of the
      *>   same type" -> OK  §2023:9.3.8.2.3 GR7  (Conformance between
      *>   interfaces)
      *> cite.py --check 8.5.3.1 "starting at the same relative byte or
      *>   bit position and having the same length in bytes or bits"
      *>   -> OK  §2023:8.5.3.1   (General)
      *> cite.py --check 11.7.3 "the parameter declarations, returning
      *>   item, and exceptions that may be raised on the procedure
      *>   division header shall obey the rules of conformance
      *>   according to 9.3.8.2.3" -> OK  §2023:11.7.3 SR9  (Syntax rules)
      *> PB1012NB's SWAPT overrides PB1012NA's (interface-1 is the
      *>   override's object interface, interface-2 the overridden
      *>   one's). Both formals are TYPE TT, a TYPEDEF STRONG of the
      *>   same type-name, but TT-F is PIC X(4) in PB1012NA and PIC
      *>   X(5) in PB1012NB: the elementary items do not have the same
      *>   length, so the declarations are not equivalent (§2023:8.5.3.1),
      *>   the formals are not of the same type and §2023:11.7.3 SR9 is
      *>   violated: COBOL0829.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1012NA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SWAPT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 TT-F PIC X(4).
       01 LK-P TYPE TT.
       PROCEDURE DIVISION USING LK-P.
       MAIN.
           CONTINUE.
       END METHOD SWAPT.
       END OBJECT.
       END CLASS PB1012NA.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1012NB INHERITS FROM PB1012NA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1012NA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SWAPT OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 TT-F PIC X(5).
       01 LK-P TYPE TT.
       PROCEDURE DIVISION USING LK-P.
       MAIN.
           CONTINUE.
       END METHOD SWAPT.
       END OBJECT.
       END CLASS PB1012NB.
