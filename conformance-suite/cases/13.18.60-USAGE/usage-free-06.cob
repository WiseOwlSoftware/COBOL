*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb819-usage-message-tag-elementary
*> rules: [SR-13.18.60.3-14]
*> portable: unverified
*>---
      *> kb/Work PB819 - 13.18.60.3 SR14's ELEMENTARY arm for a usage the compiler REFUSES BY NAME. SR14: "A USAGE
      *> clause with the MESSAGE-TAG, OBJECT REFERENCE, POINTER, FUNCTION-POINTER, or PROGRAM-POINTER phrase may be
      *> specified only for an elementary data item at level 1 or an elementary data item subordinate to a type
      *> declaration that includes the STRONG phrase." `05 A USAGE MESSAGE-TAG.` inside the ordinary group G is an
      *> elementary item at level 05 under no strong type declaration, so the rule is broken - exactly as it is
      *> for its group twin `01 G USAGE MESSAGE-TAG. 05 M PIC X(3).` (pb544-usage-message-tag-group). MESSAGE-TAG
      *> binds the message-tag category (kb/Work PB4740), and before it a recovery profile with no
      *> class, and the elementary arm - which asked the resolved CLASS - never saw it while the group arm, which
      *> reads the written clause, did. Both arms now read the one phrase, so the two spellings of ONE rule agree:
      *> each is COBOL1724 (SR14).
      *> Pinned at 2023: MESSAGE-TAG is an Annex E.2 item-25 COBOL-2023 addition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB819S14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  M USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: pb183-usage-objref-file-section
*> rules: [SR-13.18.60.3-15]
*> portable: unverified
*>---
*> ISO 13.18.60.3 SR15: "The USAGE OBJECT REFERENCE clause shall not be specified in the file
*> section." THE DIRECT DECLARATION ARM - a textbook two-arm dispatch with only the indirect arm
*> enforced: its SAME AS twin (13.18.49.3 SR6, "a SAME AS clause in the file section shall not
*> reference an item whose description contains a USAGE OBJECT REFERENCE data item") has been
*> screened as COBOL1556 since the SAME AS landing, while writing the clause directly on an FD
*> record was accepted. R is at level 1, so SR14 admits it and SR15 alone rejects it - which is what
*> makes this fixture attributable to its own arm.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB183G.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "pb183g.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F.
01 R USAGE OBJECT REFERENCE.
WORKING-STORAGE SECTION.
01 W PIC X.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: pb389-active-class-method-working-storage
*> rules: [SR-13.18.60.3-16]
*> portable: unverified
*>---
      *> ISO §2023:13.18.60.3 syntax rule 16, the SECOND arm: within a METHOD definition the
      *> ACTIVE-CLASS phrase is admitted only in "the linkage or local-storage section".  A
      *> method's WORKING-STORAGE is per-class storage shared across every activation and
      *> every instance (§2023:11.7), so it cannot hold a reference bound to the class of the
      *> object that invoked THIS activation.  The same clause's positive shapes ship in
      *> conformance-suite/cases/9.3.6-Method-invocation/pb389_object_reference_descriptor.cob (LOCAL-STORAGE).
      *> kb/Work PB1308 (decision R62): a method's WORKING-STORAGE SECTION is itself refused (COBOL1519, §2023:13.5.3
      *> SR1) at every edition; the entry is still bound in its own section, so this SR16 arm keeps answering too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB389N2.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
       END PROGRAM PB389N2.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB389N2C.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION.
       MAIN.
           SET A TO SELF.
       END METHOD MK.
       END OBJECT.
       END CLASS PB389N2C.
*>--- test
*> id: pb389-active-class-outside-class
*> rules: [SR-13.18.60.3-16]
*> portable: unverified
*>---
      *> ISO §2023:13.18.60.3 syntax rule 16: "The ACTIVE-CLASS phrase may be specified only in a
      *> factory definition, an instance definition, or the linkage or local-storage section
      *> of a method definition."  A PROGRAM is none of those, and §2023:13.18.60.4 GR22e shows
      *> why the rule exists: the phrase names "the same class as the object that was used to
      *> invoke the method in which this data description entry is specified", and a program
      *> has no such method.  Before kb/Work PB389 ACTIVE-CLASS had no grammar alternative at
      *> all, so this drew COBOL0813 ("names the unknown class or interface 'ACTIVE-CLASS'")
      *> plus COBOL0901 ("is a reserved word") — a required word of the general format
      *> reported twice over as a botched user-defined name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB389N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: pb496_active_class_positions
*> rules: [SR-13.18.60.3-16, GR-13.18.60.4-22, SR-14.9.39.3-14]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:13.18.60.3 SR16 — "The ACTIVE-CLASS phrase may be specified only in a factory
      *> definition, an instance definition, or the linkage or local-storage section of a
      *> method definition."  FOUR permitted positions; conformance:2002/
      *> pb389_object_reference_descriptor writes the fourth (a method's LOCAL-STORAGE), and
      *> conformance:cases/13.18.60-USAGE/pb389-active-class-outside-class and
      *> …-active-class-method-working-storage pin two of the forbidden ones.  This program
      *> writes THE OTHER THREE and makes each one OBSERVABLE, so SR16's permission is proved
      *> by a running program rather than by the absence of a diagnostic.  kb/Work PB496.
      *>
      *> Each declaration is also a §2023:13.18.60.4 GR22e witness: "If ACTIVE-CLASS is
      *> specified, the object referenced by this data item shall be of the same class as the
      *> object that was used to invoke the method in which this data description entry is
      *> specified" — e)1. the factory object of that class when FACTORY is written, e)2. an
      *> instance object of it when it is not.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE RULES — NOT FROM A RUN:
      *>
      *> 1-2. FAW is declared in the FACTORY definition's WORKING-STORAGE (SR16 position 1)
      *>    as FACTORY OF ACTIVE-CLASS.  FMK is a factory method; SET FAW TO SELF is
      *>    §2023:14.9.39.3 SR14b.2. (the receiver carries the FACTORY phrase and the method IS
      *>    defined in the factory definition).  GR22 e)1. then binds FAW to the factory
      *>    object of the class that invoked the method, so INVOKE FAW "TAG" prints  FTAG-C
      *>    when invoked on PB496C and                                               FTAG-D
      *>    when the SAME inherited method is invoked on PB496D.
      *>    DISCRIMINATOR: an ACTIVE-CLASS item bound statically to its CONTAINING class
      *>    prints FTAG-C both times.
      *>
      *> 3-4. AW is declared in the INSTANCE definition's WORKING-STORAGE (SR16 position 2)
      *>    as a plain ACTIVE-CLASS reference.  MK is an instance method; SET AW TO SELF is
      *>    SR14 b)1., and GR22 e)2. binds AW to an instance object of the invoking object's
      *>    class.  INVOKE AW "WHO" prints                                            WHO-C
      *>    then, on a PB496D object,                                                 WHO-D.
      *>
      *> 5-6. P is declared in a method's LINKAGE SECTION (SR16 position 3) as ACTIVE-CLASS
      *>    and received BY REFERENCE through PROCEDURE DIVISION USING.  MK passes AW to it,
      *>    an ACTIVE-CLASS argument into an ACTIVE-CLASS formal, and TAKE invokes WHO on it,
      *>    so each MK prints its class's WHO twice — WHO-C WHO-C, then WHO-D WHO-D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB496M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB496C
           CLASS PB496D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB496C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB496C "FMK".
           INVOKE PB496D "FMK".
           INVOKE PB496C "NEW" RETURNING O.
           INVOKE O "MK".
           INVOKE PB496D "NEW" RETURNING O.
           INVOKE O "MK".
           GOBACK.
       END PROGRAM PB496M.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB496C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FAW USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION.
       METHOD-ID. TAG.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FTAG-C".
       END METHOD TAG.
       METHOD-ID. FMK.
       PROCEDURE DIVISION.
       MAIN.
           SET FAW TO SELF.
           INVOKE FAW "TAG".
       END METHOD FMK.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AW USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "WHO-C".
       END METHOD WHO.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING P.
       MAIN.
           INVOKE P "WHO".
       END METHOD TAKE.
       METHOD-ID. MK.
       PROCEDURE DIVISION.
       MAIN.
           SET AW TO SELF.
           INVOKE AW "WHO".
           INVOKE SELF "TAKE" USING AW.
       END METHOD MK.
       END OBJECT.
       END CLASS PB496C.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB496D INHERITS FROM PB496C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB496C.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TAG OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FTAG-D".
       END METHOD TAG.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WHO OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "WHO-D".
       END METHOD WHO.
       END OBJECT.
       END CLASS PB496D.
*>--- test
*> id: pb153_restricted_pointer
*> rules: [SR-13.18.60.3-18, GR-13.18.60.4-23, SR-14.9.3.3-4, SR-14.9.3.3-5]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB153RP.
      *> THE EDITION IS 2002 (kb/Work PB4612): ISO/IEC 1989:2002 has USAGE POINTER [ TO type-name-1 ]
      *> (t2002.txt:19354), the SR "If type-name-1 is specified, the TYPEDEF clause shall be
      *> specified for the subject of the entry" (19422) and the GR "this data item is a restricted data-pointer"
      *> (19574), and its TYPEDEF STRONG, BASED, ALLOCATE and SET ADDRESS OF are the other statements below.
      *> Below 2002 the program draws COBOL0900 through the TYPEDEF and BASED gates, so no row of its own gates it.
      *> kb/Work PB153 - RESTRICTED DATA-POINTERS, END TO END.
      *> ANNEX D.9.2.2: "A RESTRICTED DATA-POINTER MAY CONTAIN ONLY
      *> THE PREDEFINED ADDRESS NULL OR THE ADDRESS OF A DATA ITEM OF
      *> A SPECIFIC TYPE", AND IT "PROVIDES TYPE SAFETY BY PRECLUDING
      *> THE TREATMENT OF DATA OF ONE TYPE AS DATA OF ANOTHER TYPE".
      *>
      *> THE DECLARATION SHAPE BELOW IS THE ONLY ONE THE STANDARD
      *> ADMITS, AND IT IS NOT THE OBVIOUS ONE. 13.18.60.3 SR18: "IF
      *> TYPE-NAME-1 IS SPECIFIED, THE TYPEDEF CLAUSE SHALL BE
      *> SPECIFIED FOR THE SUBJECT OF THE ENTRY" - SO THE RESTRICTED
      *> POINTER IS ITSELF A TYPE DECLARATION (PTR-T), REFERENCED BY
      *> A TYPE CLAUSE; '01 P USAGE POINTER TO TPT.' IS NONCONFORMING.
      *> 8.5.3.1 FORBIDS AN ELEMENTARY STRONG TYPEDEF, SO THE TARGET
      *> TYPE TPT MUST BE A GROUP.
      *>
      *> EXPECTED VALUES ARE DERIVED FROM 14.9.3.4 GR4a/b (ALLOCATE
      *> SETS THE RETURNING POINTER TO THE ADDRESS OF THE ALLOCATED
      *> STORAGE AND THE BASED ITEM'S IMPLICIT POINTER WITH IT) AND
      *> 14.9.3.4 GR6 (THE INITIALIZED PHRASE INITIALIZES AS IF BY
      *> INITIALIZE ... TO VALUE THEN TO DEFAULT - SO F IS 0), NOT
      *> FROM A RUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TPT TYPEDEF STRONG.
          05 F PIC 9(4).
       01 PTR-T TYPEDEF USAGE POINTER TO TPT.
       01 V TYPE TPT BASED.
       01 P TYPE PTR-T.
      *> 14.9.3.3 SR4's ANTECEDENT IS NARROWER THAN SR5's AND THE
      *> DIFFERENCE MATTERS: SR5 SPEAKS OF A "STRONGLY-TYPED GROUP
      *> ITEM", BUT SR4 REQUIRES ONLY THAT DATA-NAME-1 "REFERENCE A
      *> TYPED DATA ITEM" - WHICH A WEAK TYPEDEF SATISFIES. THIS LEG
      *> IS THE OVER-REJECTION GUARD FOR THAT DISTINCTION.
       01 WKT TYPEDEF.
          05 G PIC 9(4).
       01 PTR-W TYPEDEF USAGE POINTER TO WKT.
       01 VW TYPE WKT BASED.
       01 PW TYPE PTR-W.
       PROCEDURE DIVISION.
       MAIN.
      *> 14.9.3.3 SR5 IS SATISFIED: THE RETURNING ITEM IS RESTRICTED
      *> TO TPT, THE TYPE OF THE STRONGLY-TYPED GROUP V.
           ALLOCATE V INITIALIZED RETURNING P
           DISPLAY "ALLOC=" F OF V
      *> 14.9.39.3 SR19: THE RECEIVER V IS STRONGLY TYPED, SO THE
      *> SENDER MUST BE A POINTER RESTRICTED TO TPT. P IS.
           SET ADDRESS OF V TO P
           MOVE 4242 TO F OF V
           DISPLAY "STORE=" F OF V
      *> 14.9.39.3 SR19 3RD SENTENCE: ADDRESS OF V IS A RESTRICTED DATA-POINTER OF
      *> TYPE TPT (8.4.3.11.4 GR2), SO THE RECEIVER MUST BE RESTRICTED
      *> TO TPT. P IS.
           SET P TO ADDRESS OF V
           DISPLAY "ROUND=" F OF V
      *> SR19's NULL LEG - "IDENTIFIER-6 SHALL BE THE PREDEFINED
      *> ADDRESS NULL OR ..." - IS PERMITTED WHATEVER THE RESTRICTION.
           SET ADDRESS OF V TO NULL
           DISPLAY "NULLED"
           ALLOCATE VW INITIALIZED RETURNING PW
           MOVE 77 TO G OF VW
           DISPLAY "WEAK=" G OF VW
           GOBACK.
END PROGRAM PB153RP.
*>--- test
*> id: pb452-program-pointer-to-without-typedef
*> rules: [SR-13.18.60.3-19, GR-13.18.60.4-25, SR-14.9.39.3-22]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.60.3 SR19 - "If program-prototype-name-1 is specified, the TYPEDEF clause shall be
*> specified for the subject of the entry." SR18 says the identical sentence about POINTER TO type-name-1
*> (pb153-pointer-to-type-without-typedef) and the two are enforced by ONE screen. A restricted
*> program-pointer is declared as a TYPE DECLARATION and reached by a TYPE clause - the conforming spelling
*> is the 2002 golden pb817_restricted_program_pointer. COBOL0881. kb/Work PB817 (and PB609's fix shape).
*> (This file replaced `program-pointer-restricted`, which pinned the COBOL0899 staged-loud non-support
*> the PB452/PB817 landing removed - feedback_green_test_can_hold_a_gap_open.)
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPP05.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    PROGRAM SOMEPROTO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PP USAGE PROGRAM-POINTER TO SOMEPROTO.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: pb817_restricted_program_pointer
*> rules: [SR-13.18.60.3-19, GR-13.18.60.4-25, SR-14.9.39.3-22]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> ISO/IEC 1989:2023 §2023:13.18.60.4 GR25 + §2023:13.18.60.3 SR19 + §2023:14.9.39.3 SR22 — the RESTRICTED
      *> program-pointer, declared the one way the standard allows and assigned the one way SR22 allows.
      *> kb/Work PB817 (SR-14.9.39.3-22); the declaration half of kb/Work PB609.
      *>
      *> §2023:13.18.60.3 SR19 — "If program-prototype-name-1 is specified, the TYPEDEF clause shall be specified
      *>   for the subject of the entry."  So the restriction is declared as a TYPE DECLARATION (PPT) and
      *>   reached by a TYPE clause; `01 PP USAGE PROGRAM-POINTER TO PBT817.` is itself nonconforming and is
      *>   the negative fixture pb452-program-pointer-to-without-typedef.
      *> §2023:13.18.60.4 GR25 — "If program-prototype-name-1 is specified, this data item is a restricted
      *>   program-pointer. A restricted program-pointer shall contain only the predefined address NULL or the
      *>   address of a program with the same signature as that identified by the specified
      *>   program-prototype-name."
      *> §2023:14.9.39.3 SR22 — "If identifier-7 references a restricted program-pointer, identifier-8 shall be the
      *>   predefined address NULL or shall reference a program-pointer and the program-prototypes associated
      *>   with identifier-7 and identifier-8 shall have the same signature."
      *> §2023:8.4.3.13.4 GR2/GR3 — ADDRESS OF PROGRAM program-prototype-name-1 is the address of the outermost program the
      *>   prototype names, and has the characteristics of a program-pointer restricted to that prototype, so SR22
      *>   admits it into PP1. (The vendor SET … TO ENTRY spelling names a program by value, is unrestricted and is
      *>   refused for a restricted receiver, GR25 - kb/Work PB935; negative pb935-set-entry-restricted-program-pointer.)
      *>
      *> EXPECTED OUTPUT, derived line by line:
      *>   PP-SET     PP1 holds PBT817's address after SET … TO ADDRESS OF PROGRAM PBT817, so it is not the predefined NULL.
      *>   PP-SAME    PP2 and PP1 are both restricted to PBT817 — the SAME prototype, hence trivially the same
      *>              signature — so SR22 admits the copy and §2023:8.8.4.2.16 then makes them equal.
      *>   PP-NULL    SR22's first alternative: the predefined address NULL is admissible in a RESTRICTED
      *>              program-pointer whatever its prototype (GR25 says so outright).
      *>   CALLED 0042  The restriction is not decoration: PP2 still addresses PBT817, and a CALL through it
      *>              activates that program, which displays its argument.
      *> kb/Work PB989 - ISO 12.3.8.4 GR10 a): the details come from a program definition specified PREVIOUSLY in the
      *> compilation group; a definition that follows the REPOSITORY entry is not one. The callee below is therefore
      *> given a program prototype definition (11.10.2 Format 2) ahead of every other unit (10.6.2 SR1), which
      *> supplies the details under GR10 b) - the same signature as the definition (10.6.2 SR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT817 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PBT817.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB817PP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PBT817.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PPT IS TYPEDEF USAGE PROGRAM-POINTER TO PBT817.
       01 PP1 TYPE PPT.
       01 PP2 TYPE PPT.
       01 WS-N PIC 9(4) VALUE 0042.
       PROCEDURE DIVISION.
       MAIN.
           SET PP1 TO ADDRESS OF PROGRAM PBT817
           IF PP1 NOT = NULL
               DISPLAY "PP-SET"
           ELSE
               DISPLAY "PP-UNSET"
           END-IF
           SET PP2 TO PP1
           IF PP2 = PP1
               DISPLAY "PP-SAME"
           ELSE
               DISPLAY "PP-DIFF"
           END-IF
           SET PP1 TO NULL
           IF PP1 = NULL
               DISPLAY "PP-NULL"
           ELSE
               DISPLAY "PP-NOTNULL"
           END-IF
           CALL PP2 USING WS-N
           STOP RUN.
       END PROGRAM PB817PP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT817.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
           DISPLAY "CALLED " L-X
           GOBACK.
       END PROGRAM PBT817.
*>--- test
*> id: pb3682-typedef-usage-group-contradiction
*> rules: [SR-13.18.60.3-2]
*> portable: unverified
*>---
      *> kb/Work PB3682 - ISO 13.18.60.3 SR2: a USAGE clause written for a group item "may also be written in the data description entry
      *> for any subordinate elementary item or group item, but the same usage shall be specified in both entries" (cite.py: OK
      *> 13.18.60.3 2)). Asked of a TYPEDEF group whose member writes the OTHER usage; storage draws COBOL1927.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3682C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TG TYPEDEF USAGE BINARY.
          05 S USAGE PACKED-DECIMAL PIC 9.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pic-n-usage-display
*> rules: [SR-13.18.60.3-20]
*> portable: unverified
*>---
*> ISO 13.18.60.4 SR20: PIC N admits only USAGE NATIONAL (SR13a implies it when no USAGE clause).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGNB03.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N PIC N(4) USAGE DISPLAY.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: pb3682-typedef-usage-binary-over-alphanumeric
*> rules: [SR-13.18.60.3-3]
*> portable: unverified
*>---
      *> kb/Work PB3682 - ISO 13.18.60.3 SR3: an elementary data item "subordinate to a group item whose declaration contains, a USAGE
      *> clause specifying BINARY, COMPUTATIONAL, or PACKED-DECIMAL shall be specified only with a picture character-string
      *> that describes a numeric item" (cite.py: OK  13.18.60.3 3)). The usage reaches the member of a TYPEDEF group by
      *> 13.18.60.4 GR1 (cite.py: OK  13.18.60.4 1)), so the PICTURE X member is refused in the declaration.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3682D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TG TYPEDEF USAGE BINARY.
          05 A PIC X.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb183-usage-index-constant-record
*> rules: [SR-13.18.60.3-4]
*> portable: unverified
*>---
*> ISO 13.18.60.3 SR4: "The INDEX, MESSAGE-TAG, OBJECT REFERENCE, POINTER, FUNCTION-POINTER, and
*> PROGRAM-POINTER phrases shall not be specified in a data item described with the CONSTANT RECORD
*> clause, or in any item subordinate to a data item described with the CONSTANT RECORD clause."
*>
*> The subject is USAGE INDEX deliberately: SR4's list has SIX phrases where SR14's has FIVE, and
*> INDEX is the difference. `05 CFG-IX USAGE INDEX.` inside an ordinary group is LEGAL COBOL and a
*> positive golden pins that; inside a CONSTANT RECORD it is not. Two rules, two lists, two
*> predicates - this fixture is what proves the SR4 predicate is not just SR14's re-used.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB183H.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CFG CONSTANT RECORD.
   05 CFG-TAG PIC X(4) VALUE "COBL".
   05 CFG-IX  USAGE INDEX.
PROCEDURE DIVISION.
MAIN.
    DISPLAY "TAG=" CFG-TAG.
    STOP RUN.
