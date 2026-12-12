*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb451-classname-sender-receiver-without-factory
*> rules: [SR-14.9.39.3-13]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.3 syntax rule 13, the LEADING requirement: "If object-class-name-1 is
      *> specified and the data item referenced by identifier-3 is described with an
      *> object-class-name, the data item shall be described with the FACTORY phrase."
      *> §2023:14.9.39.4 GR10 sends the class's FACTORY object, and §2023:13.18.60.4 GR22d.1.b. makes a
      *> receiver WITHOUT the FACTORY phrase a holder of INSTANCE objects — two different
      *> objects with two different method interfaces (§2023:9.3.6), so the axis is invariant.
      *> Before kb/Work PB389 this program was refused because FACTORY OF could not be
      *> DECLARED at all; the rejection is now the rule's, and the conforming spelling
      *> (`01 F … FACTORY OF …C ONLY.` + `SET F TO …C.`) runs — see
      *> conformance:cases/13.18.60-USAGE/pb451_set_format5_class_name_sender.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB451N3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451N3C
           CLASS PB451N3D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB451N3C.
       PROCEDURE DIVISION.
       MAIN.
           SET O TO PB451N3C.
           STOP RUN.
       END PROGRAM PB451N3.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451N3C.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TAG.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FTAG-C".
       END METHOD TAG.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB451N3C.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451N3D INHERITS FROM PB451N3C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451N3C.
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
       END OBJECT.
       END CLASS PB451N3D.
*>--- test
*> id: pb451-classname-sender-superclass-name
*> rules: [SR-14.9.39.3-13]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.3 syntax rule 13 b): with object-class-name-1 as the sender and
      *> identifier-3 described with an object-class-name but WITHOUT the ONLY phrase,
      *> "otherwise, object-class-name-1 shall reference the same class or a subclass of the
      *> class specified in the description of the data item referenced by identifier-3."
      *> The receiver here is described FACTORY OF …D and the sender names …C, its SUPERCLASS
      *> — the direction §2023:13.18.60.4 GR22d.1.a. forbids ("the factory object of the specified
      *> class OR OF A SUBCLASS" widens downward only).  The legal direction, the same
      *> statement with the names swapped, is the `SET F1 F2 TO PB451D` line of
      *> conformance:cases/13.18.60-USAGE/pb451_set_format5_class_name_sender, which prints FTAG-D — so the
      *> INHERITANCE DIRECTION is what decides here, not the FACTORY or ONLY axes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB451NB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451NBC
           CLASS PB451NBD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE OBJECT REFERENCE FACTORY OF PB451NBD.
       PROCEDURE DIVISION.
       MAIN.
           SET F TO PB451NBC.
           STOP RUN.
       END PROGRAM PB451NB.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451NBC.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TAG.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FTAG-C".
       END METHOD TAG.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB451NBC.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451NBD INHERITS FROM PB451NBC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451NBC.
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
       END OBJECT.
       END CLASS PB451NBD.
*>--- test
*> id: pb4209-set-pointer-to-zero-expression
*> rules: [SR-14.9.39.3-17]
*> portable: unverified
*>---
      *> ISO 14.9.39.3 SR17: "Identifier-5 shall reference a data item of
      *> category data-pointer. Identifier-6 shall be of category data-pointer."
      *> (cite.py: OK  §2023:14.9.39.3 SR17). A ZERO + 1 sender is an arithmetic
      *> expression, not a data-pointer. kb/Work PB4209: the refusal quotes
      *> the sender AS THE PROGRAMMER WROTE IT, 'ZERO + 1'; it used to print
      *> TO 0+1 (the rewritten ZERO token glued to its neighbours).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4209C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET WS-P TO ZERO + 1
           STOP RUN.
*>--- test
*> id: pb456-set-pointer-sender-not-a-pointer
*> rules: [SR-14.9.39.3-17]
*> portable: unverified
*>---
      *> ISO 14.9.39.3 SR17, SECOND SENTENCE - "Identifier-6 shall be of category data-pointer." The twin of
      *> pb456-set-pointer-sender-numeric-receiver, which witnesses the FIRST sentence ("Identifier-5 shall
      *> reference a data item of category data-pointer"): here the receiving operand is the legal one and the
      *> SENDER is not, so the two halves of one syntax rule are each measured by a case of their own rather
      *> than one case standing for both.
      *> A PIC 9(4) item is of category numeric (8.5.2.1 Table 2), so it is neither the predefined address NULL,
      *> nor another data-pointer item, nor an ADDRESS OF identifier - the three sending alternatives Format 7
      *> prints.
      *> Rejected from 2002: USAGE POINTER and Format 7 are COBOL-2002 introductions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB456N11.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1 USAGE POINTER.
       01 N4 PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P1 TO N4
           STOP RUN.
*>--- test
*> id: pb456-set-pointer-sender-numeric-receiver
*> rules: [SR-14.9.39.3-17]
*> portable: unverified
*>---
      *> ISO 14.9.39.3 SR17 - Format 7's receiving operand identifier-5 is of category data-pointer. The SIBLING
      *> of pb456-set-object-sender-numeric-receiver, and the reason the repair is a TABLE COLUMN rather than an
      *> arm for class object: a data-pointer sender is admissible in no Format-1 sending position either
      *> (8.8.1.1 numeric operands, SR2's class index), and exactly one printed format names it - Format 7's
      *> identifier-6. So SET N4 TO P1 is a Format 7 statement whose receiving operand SR17 refuses, and the
      *> diagnostic names that rule instead of reporting "'P1' ... is not a numeric operand" (COBOL0844)
      *> about an arithmetic expression the program never wrote. Formats 8 and 9 answer the same way for a
      *> function-pointer and a program-pointer sender.
      *> Rejected from 2002: USAGE POINTER and Format 7 are COBOL-2002 introductions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB456N9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1 USAGE POINTER.
       01 N4 PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET N4 TO P1
           STOP RUN.
*>--- test
*> id: pb450-set-format7-second-receiver-not-pointer
*> rules: [SR-14.9.39.3-17, GR-14.9.39.4-12, FMT-14.9.39.2]
*> portable: unverified
*>---
*> kb/Work PB450 - ISO 14.9.39.3 SR17, "Identifier-5 shall reference a data item of category data-pointer"
*> (python scripts/spec/cite.py --check 14.9.39.3 "Identifier-5 shall reference a data item of category
*> data-pointer. Identifier-6 shall be of category data-pointer" -> OK), asked about the SECOND receiving
*> operand of a Format-7 statement.
*> 14.9.39.2 Format 7 prints the receiving operand as a brace with the ellipsis OUTSIDE it, so a statement
*> may carry any number of them; the grammar held two fixed productions of arity one, so SR17 was
*> STRUCTURALLY unreachable on every operand after the first - the statement died in the parser
*> (`error COBOL0001: unexpected 'WS-N'`) and no syntax rule was ever asked. A rule that cannot be reached
*> is not a rule that passes.
*> The first operand here IS a conforming `ADDRESS OF data-name-1` (SR18 is satisfied), so the only thing
*> this case can be rejected for is the second one.
*> Rejected at every edition where Format 7 exists (2002+); below that the whole data-pointer family draws
*> the introduction gate instead - negative/pb450-set-address-second-operand-below-2002 pins that cell.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB450SR17.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 REC-A PIC X(4) VALUE "AAAA".
01 WS-N PIC 9(4) VALUE 7.
01 P1 USAGE POINTER.
01 B1 BASED.
   05 B1A PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    SET P1 TO ADDRESS OF REC-A.
    SET ADDRESS OF B1 WS-N TO P1.
    DISPLAY B1A.
    STOP RUN.
*>--- test
*> id: pb4231_set_address_of_function_sender
*> rules: [SR-14.9.39.3-17, GR-14.9.39.4-12, GR-14.9.39.4-13, FMT-14.9.39.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB4231 — SET Format 7 with an `ADDRESS OF data-name-1` receiver takes ANY identifier as its sender
      *> identifier-6, a function-identifier included: §2023:14.9.39.2 Format 7 prints `SET { ADDRESS OF data-name-1 |
      *> identifier-5 } ... TO identifier-6`, §2023:8.4.3.1.3 SR1 makes identifier-6 "any of the formats for an identifier",
      *> §2023:8.4.3.2.1 "A function-identifier references the unique data item that results from the evaluation of a
      *> function", and §2023:14.9.39.3 SR17 asks only "Identifier-6 shall be of category data-pointer" (PB4231ID RETURNS a
      *> USAGE POINTER item). The grammar's former Format-7 rule spelled the sender as a bare data reference, so this
      *> was COBOL0001 "unexpected 'FUNCTION'" at every edition; the one setToStatement rule reads the sender through
      *> the expression tier, as the identifier-5 route already did (kb/Work PB1929).
      *> EXPECTED OUTPUT, derived line by line:
      *>   1  P1 holds ADDRESS OF R1 (§2023:8.4.3.11.4 GR1); PB4231ID returns it unchanged, and §2023:14.9.39.4 GR13 "the address
      *>      identified by identifier-6 is assigned to each based item referenced by data-name-1", so B1 is R1  1=ABCD
      *>   2  the receiving list mixes the two spellings: GR13 rebases B1 and GR12 ("stored in each data item referenced
      *>      by identifier-5 in the order specified") stores the same address in P2; P1 now addresses R2         2=WXYZ
      *>   3  SET ADDRESS OF B1 TO P2: P2 holds the address line 2 stored, R2's                                   3=WXYZ
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB4231ID.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-P USAGE POINTER.
       01 L-RES USAGE POINTER.
       PROCEDURE DIVISION USING L-P RETURNING L-RES.
           SET L-RES TO L-P
           GOBACK.
       END FUNCTION PB4231ID.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4231M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB4231ID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 PIC X(4) VALUE "ABCD".
       01 R2 PIC X(4) VALUE "WXYZ".
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       01 B1 PIC X(4) BASED.
       PROCEDURE DIVISION.
           SET P1 TO ADDRESS OF R1
           SET ADDRESS OF B1 TO FUNCTION PB4231ID(P1)
           DISPLAY "1=" B1
           SET P1 TO ADDRESS OF R2
           SET ADDRESS OF B1 P2 TO FUNCTION PB4231ID(P1)
           DISPLAY "2=" B1
           SET ADDRESS OF B1 TO P2
           DISPLAY "3=" B1
           GOBACK.
       END PROGRAM PB4231M.
*>--- test
*> id: pb450_set_format7_receiving_list
*> rules: [SR-14.9.39.3-17, SR-14.9.39.3-18, SR-14.9.39.3-19, GR-14.9.39.4-12, GR-14.9.39.4-13, FMT-14.9.39.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> !! SET FORMAT 7'S RECEIVING OPERAND IS A REPEATED BRACE, AND THE TWO SPELLINGS MIX. kb/Work PB450.
      *>
      *> ISO 14.9.39.2 Format 7, RENDERED from the printed page (PDF p760 / folio 730), is
      *>     SET { ADDRESS OF data-name-1 | identifier-5 } ... TO identifier-6
      *> The brace is a PLAIN required choice - exactly one of the two spellings - and the `...` sits OUTSIDE
      *> it, so a Format-7 statement carries one or more receiving operands, each independently either
      *> spelling and mixable in any order, over ONE sender. Its own figure note says so in words: "The braces
      *> are a plain required choice - exactly one of the two alternatives - and the following `...` repeats
      *> the braced receiving operand" (python scripts/spec/cite.py --check 14.9.39.2
      *> "repeats the braced receiving operand" -> OK).
      *>
      *> Before this the grammar held TWO fixed productions split on the SENDER's spelling, each hard-coding
      *> arity one, so every statement below was `error COBOL0001` at every edition and neither SR17 nor SR18
      *> was ever asked about a second operand.
      *>
      *> Expected values, COMPUTED FROM THE STANDARD (not measured):
      *>   14.9.39.4 GR12 - "If identifier-5 is specified, the address identified by identifier-6 is stored in
      *>     each data item referenced by identifier-5 in the order specified" (--check OK).
      *>   14.9.39.4 GR13 - "If data-name-1 is specified, the address identified by identifier-6 is assigned
      *>     to each based item referenced by data-name-1 in the order specified" (--check OK).
      *>   8.4.3.11.4 GR1 - "Data-address-identifier creates a unique data item of class pointer and category
      *>     data-pointer that contains the address of identifier-1" (--check OK), which is what lets
      *>     `ADDRESS OF x` stand as identifier-6, and 8.6.5 makes a based item's own value its implicit
      *>     data-address pointer, so a rebased B1 reads through whatever record its address names.
      *>   T1: P1 and P2 both take &REC-A (GR12); B1 and B2 are both then based at &REC-A (GR13) -> "AAAA AAAA"
      *>   T2: the MIXED statement `SET ADDRESS OF B1 P2 TO P3` gives B1 the address in P3 (&REC-B, GR13) and
      *>       stores that same address into P2 (GR12); B2 then rebases from P2          -> "BBBB BBBB"
      *>   T3: both operands are data-address-identifiers                                 -> "AAAA"
      *>   T4: a THREE-operand mixed list, proving the repetition is not two              -> "BBBB BBBB BBBB"
      *>
      *> !! WHAT THIS GOLDEN DELIBERATELY DOES NOT CLAIM: GR12's "in the order specified" is only OBSERVABLE
      *> through its second sentence ("Item identification of the data item referenced by identifier-5 is done
      *> immediately before the value of that data item is changed"), which needs a SUBSCRIPTED identifier-5.
      *> 13.18.60.3 SR14 makes that unwritable - a USAGE POINTER item may appear only at level 1 or under a
      *> STRONG type declaration, so there is no conforming pointer table to subscript - and one sender
      *> address reaches every receiver, so no ordering difference can show. The claim here is the LIST and the
      *> mixed brace; the ordering sentence has no conforming witness (feedback_verdict_evidence_invariant).
      *>
      *> Format 7 is a COBOL-2002 introduction (constructs.json usage-pointer-2002 / SetAddress2002), which is
      *> why this lives at 2002; negative/pb450-set-address-second-operand-below-2002 pins the edge BELOW it at
      *> the second operand, and negative/pb450-set-format7-second-receiver-not-pointer pins SR17 there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB450F7LIST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-A PIC X(4) VALUE "AAAA".
       01 REC-B PIC X(4) VALUE "BBBB".
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       01 P3 USAGE POINTER.
       01 B1 BASED.
          05 B1A PIC X(4).
       01 B2 BASED.
          05 B2A PIC X(4).
       01 B3 BASED.
          05 B3A PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           SET P1 P2 TO ADDRESS OF REC-A
           SET ADDRESS OF B1 ADDRESS OF B2 TO P1
           DISPLAY "T1 " B1A " " B2A
           SET P3 TO ADDRESS OF REC-B
           SET ADDRESS OF B1 P2 TO P3
           SET ADDRESS OF B2 TO P2
           DISPLAY "T2 " B1A " " B2A
           SET ADDRESS OF B1 TO ADDRESS OF REC-A
           DISPLAY "T3 " B1A
           SET ADDRESS OF B1 P1 ADDRESS OF B3 TO P3
           SET ADDRESS OF B2 TO P1
           DISPLAY "T4 " B1A " " B2A " " B3A
           DISPLAY "DONE"
           GOBACK.
END PROGRAM PB450F7LIST.
*>--- test
*> id: pb449-set-mixed-pointer-receivers
*> rules: [SR-14.9.39.3-17, SR-14.9.39.3-23]
*> portable: unverified
*>---
      *> ISO 14.9.39.3 SR23 - "Identifier-9 shall be of category data-pointer." Format 10's receiving brace is
      *> { identifier-9 } ..., one or more operands of that ONE category, so a data-pointer written beside an
      *> integer data item leaves WS-N in violation of SR23 whichever operand comes first.
      *> ⛔ THE RECEIVER ORDER IS THE POINT (kb/Work PB449). SET P1 WS-N UP BY 4 drew this diagnostic and
      *> SET WS-N P1 UP BY 4 - the SAME two operands - compiled clean and aborted at run time, because the format
      *> was sniffed from receivers[0] alone. Source order is a variable in no rule of 14.9.39, so this fixture
      *> writes the POINTER SECOND: the order that used to escape every screen.
      *> Rejected from 2002: USAGE POINTER and Format 10 are both COBOL-2002 introductions, so below 2002 the
      *> declaration itself is refused with the edition-band code instead and the SR23 verdict is not the subject.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB449N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1 USAGE POINTER.
       01 WS-N PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET WS-N P1 UP BY 4
           STOP RUN.
*>--- test
*> id: oo_based_class_data
*> rules: [SR-14.9.39.3-18]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB956 -- BASED data and ADDRESS OF targets in every data division a class definition has.
      *> ISO 13.16.3 SR16: the BASED clause "may be specified only in data description entries in the linkage
      *> section, in the working-storage section, and in the local-storage section" -- a factory and an instance
      *> definition have a working-storage section, a method definition only a local-storage and a linkage section
      *> (13.5.3 SR1: working-storage "only in a factory definition or an instance definition, but not in a method
      *> definition", kb/Work PB1308); 13.18.5.3 bars only a class-object subject and a
      *> dynamic-length / variable-length subject. 8.6.4: local-storage items are "allocated and set to initial
      *> state each time the runtime element containing them is activated", so each recursive REC activation
      *> owns its own LV and its own LB address; 13.18.5.4 GR2: every implicit data-address pointer starts NULL.
      *> Expected output, from those rules:
      *>   FACTORY  ALLOCATE FB INITIALIZED (14.9.3.4 GR7 -- as INITIALIZE ... TO DEFAULT: FB2 = zero) + 7  -> F:HI007
      *>   REC(0) -> REC(1) -> REC(2): each LB addresses ITS OWN activation's LV ("L0 ", "L1 ", "L2 "),
      *>     printed innermost first, then re-based onto an ALLOCATEd copy of the object's OW ("OBJ").
      *>   WSM twice: WB and WP are OBJECT data (working-storage of the instance definition), so WP keeps the
      *>     address ALLOCATE returned and the second activation adds to the same WB -> W:1, W:2.
      *>   M1 allocates the BASED object item PB and copies the property PV into it; property PV reads back.
      *> 8.4.3.11.3 SR1 ("Identifier-1 shall not be defined in the working-storage or file section of an object or
      *> a factory object") forbids ADDRESS OF an item of the object's own working-storage, so every address into
      *> instance data below is an ALLOCATE's (14.9.3), never an ADDRESS OF (kb/Work PB1062).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB956BAS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB956C
           PROPERTY PV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB956C.
       01 N PIC 9 VALUE 0.
       01 V PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB956C "FM".
           INVOKE PB956C "NEW" RETURNING O.
           INVOKE O "REC" USING N.
           INVOKE O "WSM".
           INVOKE O "WSM".
           INVOKE O "M1".
           MOVE PV OF O TO V.
           DISPLAY "P:" V.
           MOVE "ZZZZ" TO PV OF O.
           INVOKE O "M1".
           GOBACK.
       END PROGRAM PB956BAS.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB956C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FB BASED.
           05 FB1 PIC X(2).
           05 FB2 PIC 9(3).
       PROCEDURE DIVISION.
       METHOD-ID. FM.
       PROCEDURE DIVISION.
           ALLOCATE FB INITIALIZED.
           MOVE "HI" TO FB1.
           ADD 7 TO FB2.
           DISPLAY "F:" FB1 FB2.
       END METHOD FM.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OW PIC X(3) VALUE "OBJ".
       01  PV PIC X(4) VALUE "PROP" PROPERTY.
       01  PB PIC X(4) BASED.
       01  WB PIC 9 BASED.
       01  WP USAGE POINTER.
       PROCEDURE DIVISION.
       METHOD-ID. REC.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  LB PIC X(3) BASED.
       01  LV PIC X(3) VALUE "L0 ".
       01  P  USAGE POINTER.
       LINKAGE SECTION.
       01  D  PIC 9.
       PROCEDURE DIVISION USING D.
           MOVE D TO LV(2:1).
           SET P TO ADDRESS OF LV.
           SET ADDRESS OF LB TO P.
           IF D < 2
               ADD 1 TO D
               INVOKE SELF "REC" USING D
               SUBTRACT 1 FROM D
           END-IF.
           DISPLAY "R" D ":" LB.
           ALLOCATE LB.
           MOVE OW TO LB.
           DISPLAY "R" D ":" LB.
       END METHOD REC.
       METHOD-ID. WSM.
       PROCEDURE DIVISION.
           IF WP = NULL
               ALLOCATE WB INITIALIZED RETURNING WP
           END-IF.
           SET ADDRESS OF WB TO WP.
           ADD 1 TO WB.
           DISPLAY "W:" WB.
       END METHOD WSM.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           ALLOCATE PB.
           MOVE PV TO PB.
           DISPLAY "M1:" PB.
       END METHOD M1.
       END OBJECT.
       END CLASS PB956C.
*>--- test
*> id: set-address-non-based
*> rules: [SR-14.9.39.3-18, GR-14.9.39.4-13]
*> portable: unverified
*>---
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPT03.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X(5).
01 P USAGE POINTER.
PROCEDURE DIVISION.
MAIN.
    SET ADDRESS OF W TO P.
    STOP RUN.
*>--- test
*> id: pb450-set-format7-restricted-sender-second-receiver
*> rules: [SR-14.9.39.3-19]
*> portable: unverified
*>---
      *> kb/Work PB450 - ISO 14.9.39.3 SR19's THIRD sentence over the SECOND receiving operand of a Format-7
      *> statement whose identifier-6 is a PLAIN restricted data-pointer ITEM.
      *> "If identifier-6 references a restricted data-pointer, either identifier-5 shall reference a
      *> data-pointer restricted to the same type or data-name-1 shall be a typed item of the type to which
      *> identifier-6 is restricted."  (python scripts/spec/cite.py --check 14.9.39.3 "If identifier-6
      *> references a restricted data-pointer, either identifier-5 shall reference a data-pointer restricted to
      *> the same type or data-name-1 shall be a typed item of the type to which identifier-6 is restricted"
      *> -> OK 14.9.39.3 19))
      *> !! IT IS SR19, NOT SR20 - RENDERED, folio 736 / PDF p766. The sentence is an UNNUMBERED continuation
      *> paragraph of 19); 20) is FORMAT 8's "Identifier-12 shall reference a data item of category
      *> function-pointer ..." (cite.py --check 14.9.39.3 "identifier-12" -> OK 20)). Six code sites and two
      *> goldens carried the inherited SR20, including the user-visible COBOL0869 text.
      *> !! THE CELL THIS PINS COULD NOT BE WRITTEN BEFORE kb/Work PB450 half 2. identifier-6's restriction
      *> reached this screen only through an `ADDRESS OF x` sender (8.4.3.11.4 GR2, Annex D.9.2.2 source 2),
      *> because the two fixed productions split on the SENDER's spelling meant a plain pointer sender could
      *> never stand beside an ADDRESS OF receiver - MEASURED before the landing,
      *> `SET ADDRESS OF B1 P-PLAIN TO P-RESTRICTED` was `error COBOL0001: unexpected 'P-PLAIN'`.  Here the
      *> sender's restriction comes from D.9.2.2 source 1 instead - 13.18.60.4 GR23, "If type-name-1 is
      *> specified, this data item is a restricted data-pointer" (cite.py --check 13.18.60.4 -> OK 23)) - which
      *> is the arm the diagnostic's parenthetical now names.
      *> The FIRST receiving operand is a conforming `ADDRESS OF B1` over a TYPE TT based item, so the only
      *> thing this case can be rejected for is the SECOND one (feedback_green_gates_arent_evidence).
      *> Below 2002 the whole family draws the introduction gate instead (COBOL0900 on TYPEDEF), which is
      *> why reject-at names 2002 and up.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB450SR19C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 TT-A PIC X(4).
       01 PTR-T TYPEDEF USAGE POINTER TO TT.
       01 R-INST TYPE TT.
       01 P-RESTRICTED TYPE PTR-T.
       01 P-PLAIN USAGE POINTER.
       01 B1 BASED TYPE TT.
       PROCEDURE DIVISION.
       MAIN-P.
           SET P-RESTRICTED TO ADDRESS OF R-INST
           SET ADDRESS OF B1 P-PLAIN TO P-RESTRICTED
           STOP RUN.
