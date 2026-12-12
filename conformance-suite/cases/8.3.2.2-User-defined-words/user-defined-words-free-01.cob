*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb303_as_externalized_name
*> rules: [GR-8.3.2.2-L2.1, GR-8.3.2.2-L2.2, SR-8.3.2.2-L3.3, SR-8.3.2.2-L3.4, SR-8.3.2.2-L3.5, GR-8.3.2.2-L5.2, GR-11.5.4-1, GR-11.10.4-1, DOC-A.1-68]
*> accept: [2002]
*> portable: unverified
*>---
       *> kb/Work PB303 - the identification-division AS externalized-name phrase.
       *> ISO 8.3.2.2 2): "For any externalized user-defined words for which the AS
       *> phrase is specified, the content of the literal specified in that AS phrase
       *> is a name that is externalized to the operating environment."  The phrase is
       *> a COBOL-2002 introduction (the X3.23-1985 PROGRAM-ID paragraph has no AS
       *> phrase and AS is user-definable there); negative/pb303_as_phrase_below_2002
       *> pins that gate.
       *>
       *> Three facts, each derived from a rule, each observable here:
       *>  1. CALL "PB303CBX" reaches PROGRAM-ID PB303CB - ISO 14.9.4.4 GR3 b)
       *>     makes literal-1 "the program-name of the program being called, as
       *>     described in 8.3.2.2", and 8.3.2.2 makes the AS literal that name.  The
       *>     DECLARED word PB303CB is NOT what CALL matches.
       *>  2. END PROGRAM PB303CB names the DECLARED word - ISO 10.7.3 SR2:
       *>     "Program-name-1 shall be identical to the program-name declared in a
       *>     preceding PROGRAM-ID paragraph."  The two names therefore stay distinct;
       *>     a compiler that folded literal-1 onto the program-name could not compile
       *>     this program at all.
       *>  3. FUNCTION PB303FN activates FUNCTION-ID PB303FN AS "PB303FNX" - a
       *>     user-function-name is referenced as a WORD (ISO 8.4.6.6 / 8.4.6.7), so
       *>     the AS literal does not intercept it, while 11.5.4 GR1 still externalizes
       *>     the function under "PB303FNX".

       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB303FN AS "PB303FNX".
       DATA DIVISION.
       LINKAGE SECTION.
       01  FN-RESULT PIC 9(4).
       PROCEDURE DIVISION RETURNING FN-RESULT.
       FN-P.
           MOVE 1989 TO FN-RESULT.
           GOBACK.
       END FUNCTION PB303FN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB303MN AS "PB303MNX".
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB303FN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB303CBX".
           MOVE FUNCTION PB303FN TO WS-N.
           DISPLAY "FN=" WS-N.
           GOBACK.
       END PROGRAM PB303MN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB303CB AS "PB303CBX".
       PROCEDURE DIVISION.
       CB-P.
           DISPLAY "CALLEE-VIA-AS-LITERAL".
           GOBACK.
       END PROGRAM PB303CB.
*>--- test
*> id: pb1404-external-file-and-external-data-one-name
*> rules: [GR-8.3.2.2-L2.2]
*> portable: unverified
*>---
      *> kb/Work PB1404 - 8.3.2.2 list item 2 externalizes "data-names, file-names, and record-names of items described
      *>   with the EXTERNAL attribute", and "all instances of a given name that is externalized to the operating
      *>   environment shall identify the same kind of entity or item". KCF1404 is an EXTERNAL file in PB1404N2 and an
      *>   EXTERNAL data item in KC1404B: two kinds under one externalized name. COBOL2213.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1404N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT KCF1404 ASSIGN TO "pb1404n2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD KCF1404 IS EXTERNAL.
       01 KCF1404-REC PIC X(4).
       PROCEDURE DIVISION.
           CALL "KC1404B"
           STOP RUN.
       END PROGRAM PB1404N2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KC1404B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 KCF1404 PIC X(4) EXTERNAL.
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           GOBACK.
       END PROGRAM KC1404B.
*>--- test
*> id: pb1404-program-and-external-data-one-name
*> rules: [GR-8.3.2.2-L2.2]
*> portable: unverified
*>---
      *> kb/Work PB1404 - 8.3.2.2: "The following user-defined words shall be externalized to the operating
      *>   environment: 1) program-names of outermost programs, ... 2) data-names, file-names, and record-names of
      *>   items described with the EXTERNAL attribute." and "Within a run unit, all instances of a given name that
      *>   is externalized to the operating environment shall identify the same kind of entity or item."
      *>   KCSUB1404 is externalized as an outermost PROGRAM-ID and, by the EXTERNAL clause, as a data item.
      *>   COBOL2213 (duplicate-externalized-definition). The positive twin is
      *>   conformance/2002/pb1404_external_same_kind_is_one_instance.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1404N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 KCSUB1404 PIC X(5) EXTERNAL.
       PROCEDURE DIVISION.
           CALL "KCSUB1404"
           STOP RUN.
       END PROGRAM PB1404N1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KCSUB1404.
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           GOBACK.
       END PROGRAM KCSUB1404.
*>--- test
*> id: pb1404_external_same_kind_is_one_instance
*> rules: [GR-8.3.2.2-L2.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1404 - 8.3.2.2: "Except for method-names and property-names, when two or more source elements
      *>   identify something with the same externalized name, they refer to the same instance." Two programs that
      *>   describe the EXTERNAL data item SHR1404 (the same kind of item, one externalized name) are NOT a conflict:
      *>   they share ONE item, which is what the EXTERNAL clause is for (13.18.22). The data item named after the
      *>   AS literal "SHR1404-ALIAS" in the second program is a DIFFERENT externalized name from every program-name.
      *>   The negative twins (a program or a file under the same name as an EXTERNAL data item) are
      *>   conformance/negative/pb1404-*.
      *>   Derived output: the first program stores AB12 and the second, describing the same item, sees it; the
      *>   aliased item is its own item (Q9). Each leg can fail: the pair is refused as a duplicate externalized
      *>   name (COBOL2213), or the second program's item is a private copy (SEEN would be spaces).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1404OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHR1404 PIC X(4) EXTERNAL.
       PROCEDURE DIVISION.
           MOVE "AB12" TO SHR1404
           CALL "RD1404"
           GOBACK.
       END PROGRAM PB1404OK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RD1404.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHR1404 PIC X(4) EXTERNAL.
       01 OTHER1404 PIC XX EXTERNAL AS "SHR1404-ALIAS".
       PROCEDURE DIVISION.
           MOVE "Q9" TO OTHER1404
           DISPLAY "SEEN=" SHR1404 " OTHER=" OTHER1404
           GOBACK.
       END PROGRAM RD1404.
*>--- test
*> id: w67q_pb1405_universal_externalized_name
*> rules: [GR-8.3.2.2-L4.1, GR-8.3.2.2-L4.2]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB1405 - ISO §2023:8.3.2.2 1): when an INVOKE statement
      *> references a method-name using a universal object reference and
      *> the COBOL call convention is implied, "that method-name is
      *> treated as a COBOL word that maps to the externalized name of the
      *> method to be invoked" - the name METHOD-ID's AS phrase gives it
      *> (§2023:11.7.4 GR1b), and the same name the typed INVOKE resolves.
      *> So M2 AS "MixedExt" is found by "MixedExt" (as a COBOL word, in
      *> either case) through literal-1 and through identifier-2, exactly
      *> as the typed reference T finds it; its declared word "M2" names
      *> no externalized method, so that INVOKE resolves nothing and sets
      *> EC-OO-METHOD (§2023:9.3.6 6)), which the declarative selects.
      >>TURN EC-OO-METHOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W67QXN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W67QXNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U  USAGE OBJECT REFERENCE.
       01 T  USAGE OBJECT REFERENCE W67QXNC.
       01 NM PIC X(12).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-METHOD.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE W67QXNC "NEW" RETURNING T.
           SET U TO T.
           INVOKE T "MixedExt".
           INVOKE U "MixedExt".
           INVOKE U "MIXEDEXT".
           MOVE "mixedext" TO NM.
           INVOKE U NM.
           INVOKE U "M1".
           INVOKE U "M2".
           DISPLAY "AFTER-DECLARED-WORD".
           MOVE "M2" TO NM.
           INVOKE U NM.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM W67QXN.

       IDENTIFICATION DIVISION.
       CLASS-ID. W67QXNC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "M1 RAN".
       END METHOD M1.
       METHOD-ID. M2 AS "MixedExt".
       PROCEDURE DIVISION.
           DISPLAY "M2 RAN".
       END METHOD M2.
       END OBJECT.
       END CLASS W67QXNC.
*>--- test
*> id: w1095g_pb661_entry_convention_invoke_mapping
*> rules: [GR-8.3.2.2-L4.2, DOC-A.1-68]
*> accept: [2014]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB661 - ISO §2023:8.3.2.2, the INVOKE method-name mapping
      *> under a class whose entry convention is STATED, through both
      *> kinds of object reference.
      *>   cite.py --check 8.3.2.2 "the naming convention and mapping to
      *>     be used for the method-name is determined by the entry
      *>     convention of the class or interface that contains the
      *>     method"  -> OK §2023:8.3.2.2 2)
      *>   cite.py --check 8.3.2.2 "the ENTRY-CONVENTION, if any, in the
      *>     class or interface definition containing the method is
      *>     ignored"  -> OK §2023:8.3.2.2 2)
      *>   cite.py --check 11.9.7.4 "When COBOL is specified, the naming
      *>     convention and mapping of method-names and program-names
      *>     are as specified in 8.3.2.2"  -> OK §2023:11.9.7.4 GR2
      *> The mapping §2023:8.3.2.2 leaves to the implementor is documented in
      *> docs/CONFORMANCE.md DOC-A.1-68: two externalized names are the
      *> same name when they are equal ignoring case, and a method with
      *> an AS phrase is reached by its AS name, never by its declared
      *> word. Derivation of each expected line:
      *>   M2 RAN   T is typed W1095GC, whose OPTIONS paragraph states
      *>            ENTRY-CONVENTION IS COBOL, so the class's convention
      *>            decides the mapping (§2023:11.9.7.4 GR2 -> §2023:8.3.2.2):
      *>            "MIXEDEXT" equals the AS name "MixedExt" ignoring
      *>            case and reaches M2.
      *>   M2 RAN   U is universal, so the class's ENTRY-CONVENTION is
      *>            ignored and the implied COBOL call convention maps
      *>            "mixedext" as a COBOL word to the same AS name.
      *>   HANDLED=EC-OO-METHOD  "M2" is the declared word, which is no
      *>            externalized name; nothing is resolved and
      *>            EC-OO-METHOD is set (§2023:9.3.6 6)), which the declarative
      *>            selects; the status is 31 characters, left-justified
      *>            (§2023:15.33.3 RV1).
      *>   DONE     execution resumes at the next statement.
       >>TURN EC-OO-METHOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1095GM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W1095GC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U  USAGE OBJECT REFERENCE.
       01 T  USAGE OBJECT REFERENCE W1095GC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-METHOD.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE W1095GC "NEW" RETURNING T.
           SET U TO T.
           INVOKE T "MIXEDEXT".
           INVOKE U "mixedext".
           INVOKE U "M2".
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM W1095GM.

       IDENTIFICATION DIVISION.
       CLASS-ID. W1095GC INHERITS FROM BASE.
       OPTIONS.
           ENTRY-CONVENTION IS COBOL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M2 AS "MixedExt".
       PROCEDURE DIVISION.
           DISPLAY "M2 RAN".
       END METHOD M2.
       END OBJECT.
       END CLASS W1095GC.
*>--- test
*> id: pb237_program_prototype
*> rules: [GR-8.3.2.2-L5.1, SR-12.3.8.3-14, GR-12.3.8.4-2, GR-12.3.8.4-10, GR-14.2.3-6, SR-14.9.4.3-16, GR-14.9.4.4-7, GR-14.9.4.4-9, SR-14.9.5.3-3, GR-14.9.5.4-1, FMT-12.3.8.2, FMT-14.9.5.2]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> ISO/IEC 1989:2023 §2023:12.3.8.2 program-specifier + §2023:14.9.4 CALL Format 2 + §2023:14.9.5 CANCEL
      *> ------------------------------------------------------------------------------------
      *> §2023:12.3.8.2 declares a program-prototype-name with `PROGRAM program-prototype-name-1
      *> [AS literal-3]` (PDF page 334: PROGRAM and AS underlined, the AS phrase bracketed).
      *> §2023:12.3.8.4 GR10 NOTE 1: "Literal-3, if specified, is the externalized name of the
      *> program prototype; otherwise, the externalized name is program-prototype-name-1."
      *> Both spellings of §2023:14.9.4.2 Format 2 are exercised: the rendered general format is
      *>     CALL [ { identifier-1 | literal-1 } AS ] { NESTED | program-prototype-name-1 }
      *> so the target-plus-AS bracket may be omitted whole (GR3 b), third bullet).
      *> kb/Work PB989 - ISO 12.3.8.4 GR10 a): the details come from a program definition specified PREVIOUSLY in the
      *> compilation group; a definition that follows the REPOSITORY entry is not one. The callee below is therefore
      *> given a program prototype definition (11.10.2 Format 2) ahead of every other unit (10.6.2 SR1), which
      *> supplies the details under GR10 b) - the same signature as the definition (10.6.2 SR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB237ADD IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 9(4).
       PROCEDURE DIVISION USING LK-N.
       END PROGRAM PB237ADD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB237MUL IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9(4).
       01 LK-R PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE LK-V RETURNING LK-R.
       END PROGRAM PB237MUL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB237PT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB237ADD
           PROGRAM SCALE-IT AS "PB237MUL".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N   PIC 9(4) VALUE 0.
       01 WS-OUT PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
      *> §2023:14.9.4.4 GR3b third bullet - no identifier-1 and no literal-1, so the prototype
      *> determines the externalized program-name. §2023:14.6.2.3.2: first activation, initial state.
           CALL PB237ADD USING WS-N
           DISPLAY "CALL-1 =" WS-N
      *> literal-1 + AS phrase: GR3 b) FIRST bullet names the program, GR7 makes the prototype
      *> determine its characteristics. §2023:14.6.2: a non-INITIAL program keeps its last-used state.
           CALL "PB237ADD" AS PB237ADD USING WS-N
           DISPLAY "CALL-2 =" WS-N
      *> literal-3 is the externalized name, so SCALE-IT activates PB237MUL. Its formal is
      *> BY VALUE, so GR9 b) passes the keyword-less argument BY VALUE and §2023:14.2.3 GR10 leaves
      *> WS-N untouched; §2023:14.9.4.3 SR25 -> §2023:14.8.3 checks the RETURNING pair at bind.
           CALL SCALE-IT USING WS-N RETURNING WS-OUT
           DISPLAY "SCALED =" WS-OUT
           DISPLAY "UNCHG  =" WS-N
      *> §2023:14.9.5.2's operand list with TWO targets, the second reaching a program through its
      *> prototype (GR1 c)). §2023:14.9.5.4 GR3: a subsequently called canceled program is in its
      *> initial state.
           CANCEL PB237ADD SCALE-IT
           CALL PB237ADD USING WS-N
           DISPLAY "CALL-3 =" WS-N
           CALL "PB237IN" AS NESTED
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB237IN.
       PROCEDURE DIVISION.
       CMAIN.
      *> §2023:8.4.6.8: "Program-prototype-names referenced within a source element shall be
      *> either the program-name of a containing program definition or a program-prototype-name
      *> declared in the REPOSITORY paragraph" - PB237PT needs no specifier here at all.
      *> §2023:14.9.4.4 GR3 f): the containing program is in the ACTIVE state and does not have the
      *> recursive attribute, so EC-PROGRAM-RECURSIVE-CALL is set to exist, the call is not
      *> successful, and GR3 h)1 transfers control to imperative-statement-1.
           CALL PB237PT
               ON EXCEPTION DISPLAY "CONTAINER-BLOCKED"
           END-CALL
           GOBACK.
       END PROGRAM PB237IN.
       END PROGRAM PB237PT.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB237ADD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CALLS PIC 9 VALUE 0.
       LINKAGE SECTION.
       01 LK-N PIC 9(4).
       PROCEDURE DIVISION USING LK-N.
       MAIN.
           ADD 1 TO WS-CALLS
           MOVE WS-CALLS TO LK-N
           GOBACK.
       END PROGRAM PB237ADD.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB237MUL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9(4).
       01 LK-R PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE LK-V RETURNING LK-R.
       MAIN.
           COMPUTE LK-R = LK-V * 2
           GOBACK.
       END PROGRAM PB237MUL.
*>--- test
*> id: pb5978-two-types-cites-2002
*> rules: [SR-8.3.2.2-1]
*> portable: unverified
*>---
      *> kb/Work PB5978. A refusal at 2002. §2002:8.3.1.1.1: "Within a source element, a given user-defined
      *> word may be used as only one type of user-defined word with the following exceptions", and a
      *> condition-name is in none of them (the shared group is constant-name, data-name, property-name,
      *> record-key-name and record-name). X is a data-name and a condition-name, so the program is refused
      *> (COBOL2692), and at 2002 the message cites the 2002 clause, not §2023:8.3.2.2 as it did before.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5978T2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
       01 Y PIC 9.
          88 X VALUE 1.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED"
           STOP RUN.
*>--- test
*> id: pb5978-two-types-cites-2014
*> rules: [SR-8.3.2.2-1]
*> portable: unverified
*>---
      *> kb/Work PB5978. A refusal at 2014. §2014:8.3.1.1.1: "Within a source element, a given user-defined
      *> word may be used as only one type of user-defined word with the following exceptions", and a
      *> condition-name is in none of them. X is a data-name and a condition-name, so the program is refused
      *> (COBOL2692), and at 2014 the message cites the 2014 clause, not §2023:8.3.2.2 as it did before.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5978T4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
       01 Y PIC 9.
          88 X VALUE 1.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED"
           STOP RUN.
*>--- test
*> id: pb1403-letterless-data-name
*> rules: [SR-8.3.2.2-3]
*> portable: unverified
*>---
      *> kb/Work PB1403 - ISO 8.3.2.2: "With the exception of section-names, paragraph-names, and level-numbers, each
      *> user-defined word shall contain at least one basic letter or extended letter" (cite.py --check 8.3.2.2 "each
      *> user-defined word shall contain at least one basic letter or extended letter"). 1-2 is a legal PARAGRAPH-name
      *> (the lexer must admit the token, which is why nothing screened it), but as a DATA-name it has no letter. It
      *> compiled and ran.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB1403.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  1-2 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY 1-2
           STOP RUN.
*>--- test
*> id: pb5149-report-name-and-global-data-name
*> rules: [SR-8.3.2.2-3]
*> portable: unverified
*>---
      *> kb/Work PB5149 - one word as a report-name and as a GLOBAL data-name of one source element. ISO 8.3.2.2: "Within a
      *> source element, a given user-defined word may be used as only one type of user-defined word" (cite.py --check
      *> 8.3.2.2 "a given user-defined word may be used as only one type of user-defined word"); a report-name is not in
      *> the one group the rule lets share a name (constant-name, data-name, property-name, record-key-name,
      *> record-name). The note supposed the GLOBAL-name screen was the only guard of the pair; the user-word census is
      *> the guard of every type of name, so the pair is refused whether or not the data-name is GLOBAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB5149A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "pb5149.out".
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  RPT PIC X VALUE "A" GLOBAL.
       REPORT SECTION.
       RD  RPT PAGE LIMIT 10 LINES.
       01  DET TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
*>--- test
*> id: pb990-alphabet-name-and-data-name
*> rules: [SR-8.3.2.2-3]
*> portable: unverified
*>---
      *> kb/Work PB990 - ISO 8.3.2.2: "Within a source element, a given user-defined word may be used as only one type
      *> of user-defined word" (cite.py --check 8.3.2.2 "Within a source element, a given user-defined word may be
      *> used as only one type of user-defined word"). ZQ is an alphabet-name AND a data-name; neither is among the
      *> exceptions (a compilation-variable-name, a level-number beside a paragraph- or section-name, and the
      *> constant-name / data-name / property-name / record-key-name / record-name group). It compiled and ran.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB990A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ZQ IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ZQ PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY ZQ
           STOP RUN.
