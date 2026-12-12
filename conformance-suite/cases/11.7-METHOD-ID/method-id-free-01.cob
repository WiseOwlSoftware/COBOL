*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1449-set-property-prototype-two-using
*> rules: [FMT-11.7.2]
*> portable: unverified
*>---
      *> kb/Work PB1449 / PB1503 - ISO/IEC 1989:2023 section 11.7.3 SR7: "If the SET phrase is specified, then the method
      *> shall have a single USING parameter specified in the procedure division header and no RETURNING phrase."  The
      *> rule is a syntax rule of the METHOD-ID paragraph, whose format a method prototype shares (11.7.2), so it holds
      *> for an interface's SET PROPERTY prototype too.
      *>   cite.py: OK  11.7.3 7)
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB1449K.
       PROCEDURE DIVISION.
       METHOD-ID. SET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-A PIC 9(5).
       01 LK-B PIC 9(5).
       PROCEDURE DIVISION USING LK-A LK-B.
       END METHOD.
       END INTERFACE PB1449K.
*>--- test
*> id: oo_property_methods
*> rules: [GR-11.7.4-1, FMT-11.7.2, DOC-A.1-121]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OOPR3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CACC3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE CACC3.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CACC3 "NEW" RETURNING A.
           INVOKE A "PING".
           GOBACK.
       END PROGRAM OOPR3.

       IDENTIFICATION DIVISION.
       CLASS-ID. CACC3 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-BAL PIC 9(5) VALUE 7.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9(5).
       PROCEDURE DIVISION RETURNING LK-R.
       MAIN.
           MOVE W-BAL TO LK-R.
       END METHOD.
       METHOD-ID. SET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9(5).
       PROCEDURE DIVISION USING LK-V.
       MAIN.
           MOVE LK-V TO W-BAL.
       END METHOD.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "ACCESSORS-OK " W-BAL.
       END METHOD PING.
       END OBJECT.
       END CLASS CACC3.
*>--- test
*> id: oo_override_final
*> rules: [GR-11.7.4-2, FMT-11.7.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:11.7.3 SR3/SR4a/GR3 + §2023:11.3 (OVERRIDE / IS FINAL — the attribute wave, DEVLOG 605):
      *> DOG overrides SPEAK with OVERRIDE IS FINAL (emits C# `sealed override`; virtual dispatch through an
      *> ANIMAL-typed reference still reaches it); KEEPER IS FINAL holds a fresh method GREET (a sealed C#
      *> class with a NON-virtual member — the CS0549 emitted-code regression trap).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OOVRFIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OFANI
           CLASS OFDOG
           CLASS OFKEEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE OFANI.
       01 K USAGE OBJECT REFERENCE OFKEEP.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE OFDOG "NEW" RETURNING A.
           INVOKE A "SPEAK".
           INVOKE OFKEEP "NEW" RETURNING K.
           INVOKE K "GREET".
           GOBACK.
       END PROGRAM OOVRFIN.

       IDENTIFICATION DIVISION.
       CLASS-ID. OFANI INHERITS FROM BASE.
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
           DISPLAY "GENERIC".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS OFANI.

       IDENTIFICATION DIVISION.
       CLASS-ID. OFDOG INHERITS FROM OFANI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OFANI.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK OVERRIDE IS FINAL.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "WOOF".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS OFDOG.

       IDENTIFICATION DIVISION.
       CLASS-ID. OFKEEP IS FINAL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "HELLO-KEEPER".
       END METHOD GREET.
       END OBJECT.
       END CLASS OFKEEP.
*>--- test
*> id: oo_hello
*> rules: [GR-11.7.4-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:11.2/§2023:11.7/§2023:14.9.23 (OO COBOL, COBOL-2002) — the minimal object-oriented program:
      *> a driver PROGRAM creates an instance of a CLASS with the built-in NEW factory (§2023:16.2.1), stores it in
      *> a USAGE OBJECT REFERENCE item, and INVOKEs an instance method that DISPLAYs the object's OBJECT data.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OODEMO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G USAGE OBJECT REFERENCE GREETER.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE GREETER "NEW" RETURNING G.
           INVOKE G "SAYHELLO".
           GOBACK.
       END PROGRAM OODEMO.

       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG PIC X(13) VALUE "HELLO, WORLD!".
       PROCEDURE DIVISION.
       METHOD-ID. SAYHELLO.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY MSG.
       END METHOD SAYHELLO.
       END OBJECT.
       END CLASS GREETER.
*>--- test
*> id: pb3192-method-type-copy-member-in-sibling
*> rules: [GR-11.7.4-5]
*> portable: unverified
*>---
      *> kb/Work PB3192 - the members a TYPE clause copies under a
      *> method's item are that method's local names (8.4.6.2.2 -> OK
      *> 8.4.6.2.2: a name not global "is a local name"), and "A local
      *> name may be referenced only in the source element in which it
      *> is declared" (8.4.6.2.1 -> OK 8.4.6.2.1). SHOWB declares no M
      *> and its object has none (the object's TT declares M only as a
      *> member of a type, 13.18.58.4 GR1 -> OK 13.18.58.4 1)), so
      *> SHOWB's DISPLAY M references nothing: refused COBOL1639. The
      *> copy's names were registered class-wide, so SHOWB resolved
      *> SHOWA's local X's M silently and the C# backend failed CS0103.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3192E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB3192F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PB3192F.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PB3192F "NEW" RETURNING OBJ
           INVOKE OBJ "SHOWA"
           INVOKE OBJ "SHOWB"
           STOP RUN.
       END PROGRAM PB3192E.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB3192F INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT TYPEDEF.
          05 M PIC X(3).
       PROCEDURE DIVISION.
       METHOD-ID. SHOWA.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 X TYPE TT.
       PROCEDURE DIVISION.
           MOVE "ABC" TO M
           DISPLAY "A " M.
       END METHOD SHOWA.
       METHOD-ID. SHOWB.
       PROCEDURE DIVISION.
           DISPLAY "B " M.
       END METHOD SHOWB.
       END OBJECT.
       END CLASS PB3192F.
*>--- test
*> id: pb3192-method-type-name-in-sibling
*> rules: [GR-11.7.4-5]
*> portable: unverified
*>---
      *> kb/Work PB3192 - a type-name declared in a method definition
      *> is a local name: 8.4.6.2.2 makes global only a type-name
      *> "described with a GLOBAL clause" or "declared in a source
      *> element for an object definition" (-> OK 8.4.6.2.2), and
      *> 13.18.27.3 SR4 bars GLOBAL in a method definition (-> OK
      *> 13.18.27.3 4)). "A local name may be referenced only in the
      *> source element in which it is declared" (8.4.6.2.1 -> OK
      *> 8.4.6.2.1), so SHOWB's TYPE TU names no type declaration it
      *> can see: refused COBOL1530. The type-name sat in one
      *> class-wide table, so SHOWB used SHOWA's TU silently.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3192G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB3192H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PB3192H.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PB3192H "NEW" RETURNING OBJ
           INVOKE OBJ "SHOWA"
           INVOKE OBJ "SHOWB"
           STOP RUN.
       END PROGRAM PB3192G.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB3192H INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOWA.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 TU TYPEDEF PIC X(4).
       01 X TYPE TU VALUE "ABCD".
       PROCEDURE DIVISION.
           DISPLAY "A " X.
       END METHOD SHOWA.
       METHOD-ID. SHOWB.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 Y TYPE TU.
       PROCEDURE DIVISION.
           DISPLAY "B " Y.
       END METHOD SHOWB.
       END OBJECT.
       END CLASS PB3192H.
*>--- test
*> id: pb3192_method_constant_length_scope
*> rules: [GR-11.7.4-5]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB3192 - a method constant's LENGTH OF operand names
      *> the method's own data item when the method declares one, before
      *> or after the constant entry, and its object's otherwise.
      *> ISO 11.7.4 GR5: "If a given user-defined word is defined in the
      *>   data division of this method definition and in the data
      *>   division of the containing object definition, the use of that
      *>   word in this method refers to the declaration in this method"
      *>   -> OK 11.7.4 5); 13.10.4 GR6: the value "is determined as
      *>   specified in the LENGTH intrinsic function" -> OK 13.10.4 6).
      *>   No rule of 13.10 orders a constant entry after the item it
      *>   measures (13.10.3 SR4 forbids only a circular length).
      *> Expected values:
      *>   A 5 - SHOWA's W (X(5)) follows the constant; the constant
      *>         measured the object's W (X(3)) and showed 3;
      *>   B 6 - SHOWB's W (X(6)) precedes it; the constant drew "the
      *>         data-name is not defined" (two W's in one table);
      *>   C 3 - SHOWC declares no W: the object's W, X(3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3192B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB3192D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PB3192D.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PB3192D "NEW" RETURNING OBJ
           INVOKE OBJ "SHOWA"
           INVOKE OBJ "SHOWB"
           INVOKE OBJ "SHOWC"
           GOBACK.
       END PROGRAM PB3192B.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB3192D INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(3).
       PROCEDURE DIVISION.
       METHOD-ID. SHOWA.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 C CONSTANT AS LENGTH OF W.
       01 W PIC X(5).
       PROCEDURE DIVISION.
           DISPLAY "A " C.
       END METHOD SHOWA.
       METHOD-ID. SHOWB.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 W PIC X(6).
       01 C CONSTANT AS LENGTH OF W.
       PROCEDURE DIVISION.
           DISPLAY "B " C.
       END METHOD SHOWB.
       METHOD-ID. SHOWC.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 C CONSTANT AS LENGTH OF W.
       PROCEDURE DIVISION.
           DISPLAY "C " C.
       END METHOD SHOWC.
       END OBJECT.
       END CLASS PB3192D.
*>--- test
*> id: pb3192_method_typedef_scope
*> rules: [GR-11.7.4-5]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB3192 - a method's type declarations and data
      *> description entries are the method's own: a TYPEDEF, a TYPE
      *> copy's members and a SAME AS operand are answered from the
      *> method first, and never from (or for) a sibling method.
      *> ISO 8.4.6.2.2: "A constant-name, data-name, record-name,
      *>   file-name, or type-name declared in a source element for an
      *>   object definition, whether factory or instance, is a global
      *>   name" and "When a condition-name, constant-name, data-name,
      *>   file-name, record-name, report-name, screen-name, or
      *>   type-name is not a global name, it is a local name"
      *>   -> OK 8.4.6.2.2; 13.18.27.3 SR4 bars GLOBAL in a method, so
      *>   a method's type-name is local; 8.4.6.2.1: "A local name may
      *>   be referenced only in the source element in which it is
      *>   declared" -> OK 8.4.6.2.1; 11.7.4 GR5: "If a given
      *>   user-defined word is defined in the data division of this
      *>   method definition and in the data division of the containing
      *>   object definition, the use of that word in this method refers
      *>   to the declaration in this method" -> OK 11.7.4 5).
      *> 13.18.58.4 GR1: the data-names of a type declaration's
      *>   subordinate entries "may be referenced only as subordinate
      *>   items of groups defined using the type-name" -> OK
      *>   13.18.58.4 1); 13.18.49.4 GR1: SAME AS is "as though the data
      *>   description identified by data-name-1 had been coded in
      *>   place" -> OK 13.18.49.4 1).
      *> Expected values (each leg fails if the class-wide tables
      *> answer instead of the method's):
      *>   A1 - SHOWA's TT is X(4), not the object's X(2): ABCD (the
      *>        object's TT made X two positions and the VALUE too
      *>        long, and the method's TT drew "duplicate type-name");
      *>   A2 - SHOWA's TU is referenced by no TYPE clause, so its
      *>        member M names nothing and M is the object's: OBJ;
      *>   A3 - E, F, F-ON and IX of V (a copy of SHOWA's TV) are
      *>        SHOWA's: QQ;
      *>   A4 - B SAME AS A copies SHOWA's A, X(5): ABCDE (it copied
      *>        the object's A, X(2), and showed AB);
      *>   B1 - SHOWB's TT is the object's X(2): AB;
      *>   B2 - SHOWB sees the object's M, IX and A, never SHOWA's
      *>        (V's members were registered class-wide): OBJ 7 OB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3192A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB3192C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PB3192C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PB3192C "NEW" RETURNING OBJ
           INVOKE OBJ "SHOWA"
           INVOKE OBJ "SHOWB"
           GOBACK.
       END PROGRAM PB3192A.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB3192C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT TYPEDEF PIC X(2).
       01 M PIC X(3) VALUE "OBJ".
       01 IX PIC 9 VALUE 7.
       01 A PIC X(2) VALUE "OB".
       PROCEDURE DIVISION.
       METHOD-ID. SHOWA.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 TT TYPEDEF PIC X(4).
       01 X TYPE TT VALUE "ABCD".
       01 TU TYPEDEF.
          05 M PIC X(5).
       01 TV TYPEDEF.
          05 E PIC X(2) OCCURS 3 INDEXED BY IX.
          05 F PIC 9.
             88 F-ON VALUE 1.
       01 V TYPE TV.
       01 A PIC X(5).
       01 B SAME AS A.
       PROCEDURE DIVISION.
           DISPLAY "A1 " X
           DISPLAY "A2 " M
           SET IX TO 2
           MOVE "QQ" TO E (IX)
           MOVE 1 TO F
           IF F-ON
               DISPLAY "A3 " E (2)
           END-IF
           MOVE "ABCDE" TO B
           DISPLAY "A4 " B.
       END METHOD SHOWA.
       METHOD-ID. SHOWB.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 Y TYPE TT VALUE "AB".
       PROCEDURE DIVISION.
           DISPLAY "B1 " Y
           DISPLAY "B2 " M " " IX " " A.
       END METHOD SHOWB.
       END OBJECT.
       END CLASS PB3192C.
*>--- test
*> id: pb1449-implements-without-property-accessor
*> rules: [GR-11.7.4-6]
*> portable: unverified
*>---
      *> kb/Work PB1449 - an interface's GET PROPERTY prototype is a get property method (ISO/IEC 1989:2023 section
      *> 11.7.4 GR6: "If the GET phrase is specified, this method is a get property method for property-name-1."), so a
      *> class that implements the interface shall define one.  Section 9.3.11 / 11.8.3 SR2: the class shall conform to
      *> the interface it implements.
      *>   cite.py: OK  11.7.4 6)
      *> PB1449N's object describes BAL without the PROPERTY clause and defines no GET PROPERTY BAL method.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB1449J.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9(5).
       PROCEDURE DIVISION RETURNING LK-R.
       END METHOD.
       END INTERFACE PB1449J.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1449N INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE PB1449J.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB1449J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BAL PIC 9(5) VALUE 100.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB1449N.
*>--- test
*> id: pb1449_interface_property
*> rules: [GR-11.7.4-6, GR-11.7.4-7, FMT-8.4.3.9.2, FMT-11.7.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1449 -- a property reached through an INTERFACE-typed
      *> object reference.  ISO 11.7.2: the METHOD-ID format, with its
      *> {GET|SET} PROPERTY property-name-1 arm, is shared by method
      *> definitions and prototypes; 11.7.4 GR6/GR7: "If the GET phrase is
      *> specified, this method is a get property method for
      *> property-name-1" (SET likewise).  8.4.3.9.3 SR3: "a get property
      *> method shall exist for property-name-1 in the object referenced
      *> by identifier-1" -- here an object whose class implements the
      *> interface, PB1449A through a PROPERTY clause (13.18.42.4 GR1/GR2)
      *> and PB1449B through explicit GET/SET PROPERTY methods.
      *> Expected values (8.4.3.9.4 GR1 sending: the GET runs; GR2
      *> receiving: the SET runs):
      *>   A=00100  BAL OF I, I holding a PB1449A: the implicit GET, VALUE 100
      *>   A=00042  after MOVE 42 TO BAL OF I: the implicit SET stored 42
      *>   B=00007  BAL OF I, I holding a PB1449B: the explicit GET, W-BAL+1
      *>            with W-BAL VALUE 6
      *>   B=00021  after MOVE 10 TO BAL OF I: the explicit SET stores
      *>            2*10 = 20, and the explicit GET returns 20+1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1449P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1449A
           CLASS PB1449B
           INTERFACE PB1449I
           PROPERTY BAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE PB1449A.
       01 B USAGE OBJECT REFERENCE PB1449B.
       01 I USAGE OBJECT REFERENCE PB1449I.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1449A "NEW" RETURNING A.
           INVOKE PB1449B "NEW" RETURNING B.
           SET I TO A.
           DISPLAY "A=" BAL OF I.
           MOVE 42 TO BAL OF I.
           DISPLAY "A=" BAL OF I.
           SET I TO B.
           DISPLAY "B=" BAL OF I.
           MOVE 10 TO BAL OF I.
           DISPLAY "B=" BAL OF I.
           GOBACK.
       END PROGRAM PB1449P.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB1449I.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9(5).
       PROCEDURE DIVISION RETURNING LK-R.
       END METHOD.
       METHOD-ID. SET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9(5).
       PROCEDURE DIVISION USING LK-V.
       END METHOD.
       END INTERFACE PB1449I.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1449A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE PB1449I.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB1449I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BAL PIC 9(5) VALUE 100 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB1449A.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1449B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE PB1449I.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB1449I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-BAL PIC 9(5) VALUE 6.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9(5).
       PROCEDURE DIVISION RETURNING LK-R.
       MAIN.
           ADD 1 TO W-BAL GIVING LK-R.
       END METHOD.
       METHOD-ID. SET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9(5).
       PROCEDURE DIVISION USING LK-V.
       MAIN.
           MULTIPLY 2 BY LK-V GIVING W-BAL.
       END METHOD.
       END OBJECT.
       END CLASS PB1449B.
*>--- test
*> id: pb303_as_method_id_literal
*> rules: [SR-11.7.3-1]
*> portable: unverified
*>---
       *> kb/Work PB303 - the AS-phrase literal screen is ONE screen serving five
       *> clauses that state one rule.  Each paragraph gets its own negative so a
       *> regression that unwires ONE call site cannot hide behind the other four.
       *> ISO 11.7.3 syntax rule 1, on the METHOD-ID paragraph (ISO 11.7.2 prints
       *> [AS literal-1] on the method-name-1 arm only).  The zero-length half is used
       *> here because METHOD-ID, unlike CLASS-ID, states it.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB303MQ.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. PB303MQM AS "".
       PROCEDURE DIVISION.
       MQ-P.
           GOBACK.
       END METHOD PB303MQM.
       END OBJECT.
       END CLASS PB303MQ.
*>--- test
*> id: pb1502-interface-prototype-contradicts-inherited
*> rules: [SR-11.7.3-4]
*> portable: unverified
*>---
      *> ISO 11.7.3 SR4 b) and 9.3.10 ("The inheriting interface shall always conform to each of the inherited
      *> interfaces"): N5OC declares its OWN SPEAK with no formal and inherits SPEAK USING X from N5OA.  The own
      *> prototype shares the inherited one's method resolution signature in this implementation (the method-name,
      *> kb/Work PB1519), so SR4 b) refuses it -- and a contradicting SPEAK could not conform to N5OA in any case
      *> (9.3.8.2.3 rule 1).  The interface twin of the class-side redefinition without OVERRIDE.  COBOL2761.
      *> kb/Work PB1502.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1502N3.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
       END PROGRAM PB1502N3.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. N5OA.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9.
       PROCEDURE DIVISION USING X.
       END METHOD SPEAK.
       END INTERFACE N5OA.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. N5OC INHERITS FROM N5OA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE N5OA.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE N5OC.
