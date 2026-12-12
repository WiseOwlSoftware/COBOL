*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: w61b-pb1166-override-picture-clause
*> rules: [GR-9.3.5.3-3, GR-9.3.5.3-4, GR-9.3.5.3-6, GR-9.3.8.2.3-3, GR-9.3.8.2.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1166 - the OVERRIDE lane (§2023:11.7.3 SR9 through §2023:9.3.8.2.3
      *> rules 3/6), the REJECT half.
      *>   cite.py --check 9.3.8.2.3 "has the same ALIGNED, ANY LENGTH,
      *>     BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and
      *>     USAGE clauses"                                         OK 3)
      *>   cite.py --check 9.3.8.2.3 "Period picture symbols match if and
      *>     only if the DECIMAL-POINT IS COMMA clause is in effect for
      *>     both or for neither of these interfaces"               OK 3) b)
      *>   cite.py --check 8.5.3.1 "Currency symbols match if and only if
      *>     the corresponding currency strings are the same"       OK 1)
      *> The base class says CURRENCY "E" under $ and DECIMAL-POINT IS
      *> COMMA; the subclass says neither. Each override repeats its base
      *> method's character-string exactly, so only the named axis differs:
      *>   MC  PIC $$9,99 - "E" vs "$" (and DPC for one only).
      *>   MA  PIC A(4) overridden by PIC X(4) - two PICTURE clauses.
      *>   MR  RETURNING ZZ9,99 - rule 6, DPC for one only.
      *> Each is COBOL0829 on the overriding method.
       IDENTIFICATION DIVISION.
       CLASS-ID. W61BNEGOVA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "E" WITH PICTURE SYMBOL "$"
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 PIC $$9,99.
       PROCEDURE DIVISION USING L1.
           CONTINUE.
       END METHOD MC.
       METHOD-ID. MA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L2 PIC A(4).
       PROCEDURE DIVISION USING L2.
           CONTINUE.
       END METHOD MA.
       METHOD-ID. MR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L3 PIC ZZ9,99.
       PROCEDURE DIVISION RETURNING L3.
           MOVE 1 TO L3.
       END METHOD MR.
       END OBJECT.
       END CLASS W61BNEGOVA.
       IDENTIFICATION DIVISION.
       CLASS-ID. W61BNEGOVB INHERITS FROM W61BNEGOVA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W61BNEGOVA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MC OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 PIC $$9,99.
       PROCEDURE DIVISION USING L1.
           CONTINUE.
       END METHOD MC.
       METHOD-ID. MA OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L2 PIC X(4).
       PROCEDURE DIVISION USING L2.
           CONTINUE.
       END METHOD MA.
       METHOD-ID. MR OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L3 PIC ZZ9,99.
       PROCEDURE DIVISION RETURNING L3.
           MOVE 1 TO L3.
       END METHOD MR.
       END OBJECT.
       END CLASS W61BNEGOVB.
*>--- test
*> id: w61b-pb1166-implements-picture-clause
*> rules: [GR-9.3.5.3-4, GR-9.3.8.2.3-3]
*> portable: unverified
*>---
      *> kb/Work PB1166 - the IMPLEMENTS lane (§2023:9.3.11 through §2023:9.3.8.2.3
      *> rule 3), the REJECT half.
      *>   cite.py --check 9.3.8.2.3 "Period picture symbols match if and
      *>     only if the DECIMAL-POINT IS COMMA clause is in effect for
      *>     both or for neither of these interfaces"               OK 3) b)
      *>   cite.py --check 8.5.3.1 "Currency symbols match if and only if
      *>     the corresponding currency strings are the same"       OK 1)
      *> The interface says CURRENCY "EUR" under F; the class says "GBP"
      *> under F. The prototype and the implementation write the same
      *> character-string F9.99 (equal length, so no width accident can
      *> refuse it), and M2 repeats PIC A(4) as PIC X(4). Each makes the
      *> class not conform to the interface it IMPLEMENTS: COBOL0841.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W61BNEGIMI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "F".
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC F9.99.
       PROCEDURE DIVISION USING A.
       END METHOD M1.
       METHOD-ID. M2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 B PIC A(4).
       PROCEDURE DIVISION USING B.
       END METHOD M2.
       END INTERFACE W61BNEGIMI.
       IDENTIFICATION DIVISION.
       CLASS-ID. W61BNEGIMC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "GBP" WITH PICTURE SYMBOL "F".
       REPOSITORY.
           CLASS BASE
           INTERFACE W61BNEGIMI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W61BNEGIMI.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC F9.99.
       PROCEDURE DIVISION USING A.
           CONTINUE.
       END METHOD M1.
       METHOD-ID. M2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 B PIC X(4).
       PROCEDURE DIVISION USING B.
           CONTINUE.
       END METHOD M2.
       END OBJECT.
       END CLASS W61BNEGIMC.
*>--- test
*> id: w61b-pb1166-locale-identification-as-written
*> rules: [GR-9.3.5.3-5, GR-14.8.3.3-L3.1]
*> portable: unverified
*>---
      *> kb/Work PB1166 - the LOCALE phrase of the PICTURE clause identity
      *> (§2023:14.8.3.3 "Additionally" 1)), the REJECT half.
      *>   cite.py --check 14.8.3.3 "Locale specifications in the PICTURE
      *>     clauses match if and only if"                          OK 1)
      *>   cite.py --check 8.5.3.1 "where the external identification is
      *>     the external-locale-name or literal value associated with a
      *>     locale-name"                                           OK 2)
      *> The external identification IS the literal value: "en-US" and
      *> "EN_us.UTF-8" select the same locale at run time (CONFORMANCE.md
      *> DOC-A.1-181 normalizes both to en-US) but they are two literal
      *> values, so the two LOCALE phrases do not match and the RETURNING
      *> pair does not conform (COBOL0828). Everything else - the SIZE
      *> phrase, the character-string - is the same on both sides.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W61BNEGLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US".
       REPOSITORY.
           CLASS W61BNEGLOCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W61BNEGLOCC.
       01 R PIC +$ZZZZZZ9.99 LOCALE IS US SIZE IS 20.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE W61BNEGLOCC "NEW" RETURNING O
           INVOKE O "GETL" RETURNING R
           STOP RUN.
       END PROGRAM W61BNEGLOC.
       IDENTIFICATION DIVISION.
       CLASS-ID. W61BNEGLOCC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE UU IS "EN_us.UTF-8".
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC +$ZZZZZZ9.99 LOCALE IS UU SIZE IS 20.
       PROCEDURE DIVISION RETURNING LR.
           MOVE 1234.5 TO LR.
       END METHOD GETL.
       END OBJECT.
       END CLASS W61BNEGLOCC.
*>--- test
*> id: w59h-vlg-override-fixed-group
*> rules: [GR-9.3.5.3-7]
*> portable: unverified
*>---
      *> kb/Work PB1519 - GR-9.3.5.3-7's variable-length-group component of
      *> the method resolution signature, the REJECT half.
      *>   cite.py --check 9.3.5.3 "If the parameter is a variable-length
      *>     group, sufficient information to determine if this group would
      *>     match the group is specified in the invoke statement." -> OK
      *>     9.3.5.3 7)
      *>   cite.py --check 11.7.3 "If the OVERRIDE phrase is specified,
      *>     there shall be a method with the same method resolution
      *>     signature" -> OK 11.7.3 3)
      *> The overridden TAKE's formal is a VARIABLE-LENGTH group (a
      *> dynamic-capacity table); the overriding TAKE's is a FIXED-length
      *> group whose OCCURS 1 table has the same element and the same
      *> collapsed width. 8.5.1.12.3 would call the two groups compatible,
      *> but a fixed-length group carries no variable-length-group signature
      *> information, so no superclass method has the SAME signature and
      *> 11.7.3 SR3 is violated: COBOL0829. Before wave 59 H this program
      *> passed the binder and died in Roslyn (CS0115, "no suitable method
      *> found to override"). The positive twin is
      *> 2014/w59h_vlg_override_signature.
       IDENTIFICATION DIVISION.
       CLASS-ID. W59HNB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-G.
          05 LK-P PIC X(2).
          05 LK-T PIC X(2) OCCURS DYNAMIC CAPACITY IN LK-C FROM 1.
       PROCEDURE DIVISION USING LK-G.
       MAIN.
           DISPLAY "BASE C=" LK-C.
       END METHOD TAKE.
       END OBJECT.
       END CLASS W59HNB.

       IDENTIFICATION DIVISION.
       CLASS-ID. W59HNS INHERITS FROM W59HNB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W59HNB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKE OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-G.
          05 LK-P PIC X(2).
          05 LK-T PIC X(2) OCCURS 1.
       PROCEDURE DIVISION USING LK-G.
       MAIN.
           DISPLAY "SUB P=" LK-P " T1=" LK-T(1) .
       END METHOD TAKE.
       END OBJECT.
       END CLASS W59HNS.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. W59HNM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W59HNB
           CLASS W59HNS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W59HNB.
       01 G.
          05 P PIC X(2).
          05 T PIC X(2) OCCURS DYNAMIC CAPACITY IN C FROM 1.
       PROCEDURE DIVISION.
           MOVE "PP" TO P
           MOVE "aa" TO T(1)
           MOVE "bb" TO T(2)
           INVOKE W59HNS "NEW" RETURNING O
           INVOKE O "TAKE" USING G
           STOP RUN.
       END PROGRAM W59HNM.
*>--- test
*> id: w59h_vlg_override_signature
*> rules: [GR-9.3.5.3-7]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1519 / R43 item 2 - the LIVE half of GR-9.3.5.3-7.
      *>   cite.py --check 9.3.5.3 "If the parameter is a variable-length
      *>     group, sufficient information to determine if this group would
      *>     match the group is specified in the invoke statement." -> OK
      *>     9.3.5.3 7)
      *> Parametric polymorphism (the half that SELECTS among same-named
      *> methods by that signature) is not claimed - A.4.10 item 3,
      *> COBOL0822 - but the signature is still consumed by a MANDATORY
      *> rule:
      *>   cite.py --check 11.7.3 "If the OVERRIDE phrase is specified,
      *>     there shall be a method with the same method resolution
      *>     signature" -> OK 11.7.3 3)
      *> THIS PROGRAM: the overriding TAKE declares the SAME variable-length
      *> group formal as the method it overrides (a dynamic-capacity table
      *> of 2-byte elements after a 2-byte prefix), so the signatures are
      *> the same and the override is accepted. The negative twin
      *> negative/w59h-vlg-override-fixed-group changes ONLY that table to a
      *> fixed OCCURS 1 table - compatible under 8.5.1.12, but not the same
      *> signature - and is refused with COBOL0829.
      *> DERIVATION of the .out line:
      *>   MOVE "bb" TO T(2) - T is a receiving item whose subscript exceeds
      *>   the capacity, so "the capacity of the table is increased to the
      *>   value given by the subscript" (cite.py --check 8.5.1.9.3 -> OK):
      *>   C = 2. O is a W59HDS object, so its overriding TAKE runs (the
      *>   base TAKE's "BASE" line never prints) and sees the caller's group
      *>   by reference: P = PP, T(1) = aa, T(2) = bb.
      *>   -> SUB P=PP T1=aa T2=bb
      *> 2014 dir: OCCURS DYNAMIC (13.18.38) is a COBOL-2014 construct.
       IDENTIFICATION DIVISION.
       CLASS-ID. W59HDB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-G.
          05 LK-P PIC X(2).
          05 LK-T PIC X(2) OCCURS DYNAMIC CAPACITY IN LK-C FROM 1.
       PROCEDURE DIVISION USING LK-G.
       MAIN.
           DISPLAY "BASE C=" LK-C.
       END METHOD TAKE.
       END OBJECT.
       END CLASS W59HDB.

       IDENTIFICATION DIVISION.
       CLASS-ID. W59HDS INHERITS FROM W59HDB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W59HDB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKE OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-G.
          05 LK-P PIC X(2).
          05 LK-T PIC X(2) OCCURS DYNAMIC CAPACITY IN LK-C FROM 1.
       PROCEDURE DIVISION USING LK-G.
       MAIN.
           DISPLAY "SUB P=" LK-P " T1=" LK-T(1) " T2=" LK-T(2).
       END METHOD TAKE.
       END OBJECT.
       END CLASS W59HDS.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. W59HDM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W59HDB
           CLASS W59HDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W59HDB.
       01 G.
          05 P PIC X(2).
          05 T PIC X(2) OCCURS DYNAMIC CAPACITY IN C FROM 1.
       PROCEDURE DIVISION.
           MOVE "PP" TO P
           MOVE "aa" TO T(1)
           MOVE "bb" TO T(2)
           INVOKE W59HDS "NEW" RETURNING O
           INVOKE O "TAKE" USING G
           GOBACK.
       END PROGRAM W59HDM.
*>--- test
*> id: oo-parametric-polymorphism
*> rules: [GR-9.3.5.3-7, GR-9.3.6-L4.1, GR-9.3.6-L4.2, GR-9.3.6-L4.3]
*> portable: unverified
*>---
*> ISO 9.3.5.3 "Parametric polymorphism, sometimes called method overloading, allows methods within a class
*> to have the same method name, differing in the number and type of parameters"; rule 7 makes it OPTIONAL
*> and Annex A.4.10 item 3 lists it. WiseOwl COBOL does not claim it: two METHOD-IDs of one name in one class
*> are refused by name with COBOL0822.
*> This is the FIRST fixture for 0822 - the diagnostic shipped with no negative at all, and its message
*> cited "ISO 12063", which is not a clause of ISO/IEC 1989:2023 (a stray line anchor;
*> DESIGN-SPEC-RECONCILIATION finding 44). The citation is repaired in the same change set.
       IDENTIFICATION DIVISION.
       CLASS-ID. OVLDCLS.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 PIC 9(4).
       PROCEDURE DIVISION USING L1.
       MAIN.
           DISPLAY "NUM=" L1.
       END METHOD SHOW.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L2 PIC X(4).
       PROCEDURE DIVISION USING L2.
       MAIN.
           DISPLAY "TXT=" L2.
       END METHOD SHOW.
       END OBJECT.
       END CLASS OVLDCLS.
