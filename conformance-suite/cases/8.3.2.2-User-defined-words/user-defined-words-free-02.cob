*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb990-section-name-and-paragraph-name
*> rules: [SR-8.3.2.2-3]
*> portable: unverified
*>---
      *> kb/Work PB990 - ISO 8.3.2.2 (cite.py --check 8.3.2.2 "Within a source element, a given user-defined word may
      *> be used as only one type of user-defined word"): MAIN is a section-name AND the paragraph-name inside it -
      *> two types of user-defined word, so no reference to MAIN could say which (8.4.2.2.1). The shape is common in
      *> old source; the standard does not allow it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB990E.
       PROCEDURE DIVISION.
       MAIN SECTION.
       MAIN.
           STOP RUN.
*>--- test
*> id: pb974_repository_as_phrase
*> rules: [SR-8.3.2.2-L3.1, GR-8.4.3.2.4-3, GR-11.6.4-1, SR-12.3.8.3-1, GR-12.3.8.4-2, GR-12.3.8.4-6, GR-12.3.8.4-9, GR-12.3.8.4-11, GR-12.3.8.4-15, FMT-12.3.8.2, DOC-A.1-161, DOC-A.1-162, DOC-A.1-163]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 12.3.8.2 (rendered PDF p334-335 / folios 304-305) prints `[ AS literal-n ]`, AS underlined, on
      *> EVERY specifier that names an externalized entity:
      *>     CLASS object-class-name-1 [ AS literal-1 ] [ EXPANDS ... ]
      *>     INTERFACE interface-name-2 [ AS literal-2 ] [ EXPANDS ... ]
      *>     PROGRAM program-prototype-name-1 [ AS literal-3 ]
      *>     PROPERTY property-name-1 [ AS literal-4 ]
      *>     FUNCTION function-prototype-name-1 [ AS literal-5 ]
      *> and the intrinsic-function-specifier as `FUNCTION { intrinsic-function-name-1 } ... INTRINSIC`.
      *> 12.3.8.4 GR2: "If the AS phrase is specified, literal-1, literal-2, literal-3, or literal-5 is the
      *> externalized name by which the class, interface, function, or program, respectively, is known to the
      *> operating environment." So the WORD the program writes is a local name, and it names the definition
      *> whose externalized name is the literal - here each definition is declared with a DIFFERENT word and an
      *> AS literal of its own (11.3.2 CLASS-ID / 11.6.2 INTERFACE-ID / 11.5.2 FUNCTION-ID), so only the
      *> literal can connect the two. kb/Work PB974: every one of these specifiers except PROGRAM refused
      *> `AS` with COBOL0901, and `FUNCTION PI E INTRINSIC` died COBOL0307.
      *>
      *>   BOXY  -> the class W974BOX AS "W974-BOX"; its BAL property starts at 100 (13.18.63 VALUE)
      *>   AMOUNT (PROPERTY AMOUNT AS "BAL") -> 12.3.8.3 SR16 a): the property literal-4 of the declared class,
      *>         read then written through the class's BAL property (8.4.3.9)     -> 100, then 555
      *>   TALKY -> the interface W974SPK AS "W974-SPEAKER", which W974BOX's OBJECT IMPLEMENTS (under its own
      *>         local name TALKER AS "W974-SPEAKER"); SPEAK through the interface-typed reference -> SPOKEN
      *>   TWICE -> the function W974FN AS "W974-TWICE" (12.3.8.4 GR11 NOTE 2 - "Literal-5, if specified, is
      *>         the externalized name of the function prototype"), which returns 42  -> 042
      *>   PI E INTRINSIC -> both names usable without FUNCTION (8.4.3.2.3 SR2): 3.14159... + 2.71828... =
      *>         5.85987..., stored in PIC 9 with no ROUNDED phrase, so the fraction is dropped -> 5
       IDENTIFICATION DIVISION.
       FUNCTION-ID. W974FN AS "W974-TWICE".
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-RES PIC 9(3).
       PROCEDURE DIVISION RETURNING L-RES.
           MOVE 42 TO L-RES
           GOBACK.
       END FUNCTION W974FN.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. W974SPK AS "W974-SPEAKER".
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE W974SPK.

       IDENTIFICATION DIVISION.
       CLASS-ID. W974BOX AS "W974-BOX" INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE TALKER AS "W974-SPEAKER".
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS TALKER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BAL PIC 9(3) VALUE 100 PROPERTY.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "SPOKEN".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS W974BOX.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. W974MAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BOXY AS "W974-BOX"
           INTERFACE TALKY AS "W974-SPEAKER"
           PROPERTY AMOUNT AS "BAL"
           FUNCTION TWICE AS "W974-TWICE"
           FUNCTION PI E INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B USAGE OBJECT REFERENCE BOXY.
       01 T USAGE OBJECT REFERENCE TALKY.
       01 R PIC 9(3).
       01 N PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE BOXY "NEW" RETURNING B
           DISPLAY AMOUNT OF B
           MOVE 555 TO AMOUNT OF B
           DISPLAY AMOUNT OF B
           INVOKE BOXY "NEW" RETURNING T
           INVOKE T "SPEAK"
           COMPUTE R = FUNCTION TWICE
           DISPLAY R
           COMPUTE N = PI + E
           DISPLAY N
           GOBACK.
       END PROGRAM W974MAIN.
*>--- test
*> id: pb511_external_as_name
*> rules: [SR-8.3.2.2-L3.2, GR-13.18.22.4-4, GR-13.18.22.4-5, FMT-13.4.5.2, FMT-13.16.2, FMT-13.18.22.2]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB511AS.
      *> kb/Work PB511 at the INTRODUCING EDITION of the phrase: the EXTERNAL clause's `AS literal-1` is a
      *> COBOL-2002 addition (X3.23-1985 has no AS phrase anywhere and AS is a user-definable word there),
      *> and it had NO GRAMMAR AT ALL -- `externalClause : IS? EXTERNAL` was the whole rule, so a conforming
      *> program that names its external items was `error COBOL0901: 'AS' is a reserved word` at 2002,
      *> 2014 and 2023 alike.  The rules this golden pins:
      *>   13.18.22.2 general format (rendered, PDF p430/folio 400):
      *>                "IS EXTERNAL [ AS literal-1 ]"  -- IS bare, EXTERNAL and AS underlined.
      *>   13.4.5.2 Formats 1/2/3 and 13.16.2 Format 1 both print the slot as
      *>                "[ IS EXTERNAL [ AS literal-1 ] ]" -- so the phrase rides the FILE DESCRIPTION entry
      *>                and the DATA DESCRIPTION entry alike; both arms are exercised below.
      *>   13.18.22.4 GR5 "Literal-1, if specified, is the name of the file connector or record that is
      *>                externalized to the operating environment.  If literal-1 is not specified, the
      *>                externalized name of the file connector or record is the name specified in the file
      *>                description entry or the data-name format of the entry-name clause, respectively."
      *>   13.18.22.4 GR1/GR4b -- the data of an external record may be accessed by any runtime element of
      *>                the run unit that describes the same record as external.
      *> WHY TWO PROGRAMS WITH DIFFERENT DATA-NAMES: that is the only way GR5's FIRST sentence is
      *> OBSERVABLE.  MAIN-SHARED and SUB-SHARED are different data-names, and MAIN-FILE and SUB-FILE are
      *> different file-names; without the AS phrase each would key its own cell under GR5's SECOND sentence
      *> and neither pair would share anything.  They share because both name PB511XW / PB511XF.
      *> EXPECTED, derived from those rules and never measured:
      *>   1[HELLO]        the CALLed element reads the caller's value out of the shared WS cell
      *>   2[MAINWROTE1]   and out of the shared FD RECORD AREA (GR4b), though the two FDs are named
      *>                   differently and no OPEN has happened -- the record area is storage, not I/O
      *>   3[WORLD]        the store the CALLed element made is visible back in the caller
      *>   4[SUBWROTE12]   likewise through the record area
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MAIN-FILE ASSIGN TO "pb511-ext.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  MAIN-FILE IS EXTERNAL AS "PB511XF".
       01  MAIN-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  MAIN-SHARED IS EXTERNAL AS "PB511XW" PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           MOVE "HELLO" TO MAIN-SHARED
           MOVE "MAINWROTE1" TO MAIN-REC
           CALL "PB511SB"
           DISPLAY "3[" MAIN-SHARED "]"
           DISPLAY "4[" MAIN-REC "]"
           GOBACK.
       END PROGRAM PB511AS.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB511SB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SUB-FILE ASSIGN TO "pb511-ext.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SUB-FILE IS EXTERNAL AS "PB511XF".
       01  SUB-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  SUB-SHARED IS EXTERNAL AS "PB511XW" PIC X(5).
       PROCEDURE DIVISION.
       SUB-MAIN.
           DISPLAY "1[" SUB-SHARED "]"
           DISPLAY "2[" SUB-REC "]"
           MOVE "WORLD" TO SUB-SHARED
           MOVE "SUBWROTE12" TO SUB-REC
           GOBACK.
       END PROGRAM PB511SB.
*>--- test
*> id: pb303_as_externalized_name_2014
*> rules: [SR-8.3.2.2-L3.3, SR-8.3.2.2-L3.4, SR-8.3.2.2-L3.5, GR-11.5.4-1, GR-11.10.4-1]
*> accept: [2014]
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
       *>  1. CALL "PB34CBX" reaches PROGRAM-ID PB34CB - ISO 14.9.4.4 GR3 b)
       *>     makes literal-1 "the program-name of the program being called, as
       *>     described in 8.3.2.2", and 8.3.2.2 makes the AS literal that name.  The
       *>     DECLARED word PB34CB is NOT what CALL matches.
       *>  2. END PROGRAM PB34CB names the DECLARED word - ISO 10.7.3 SR2:
       *>     "Program-name-1 shall be identical to the program-name declared in a
       *>     preceding PROGRAM-ID paragraph."  The two names therefore stay distinct;
       *>     a compiler that folded literal-1 onto the program-name could not compile
       *>     this program at all.
       *>  3. FUNCTION PB34FN activates FUNCTION-ID PB34FN AS "PB34FNX" - a
       *>     user-function-name is referenced as a WORD (ISO 8.4.6.6 / 8.4.6.7), so
       *>     the AS literal does not intercept it, while 11.5.4 GR1 still externalizes
       *>     the function under "PB34FNX".

       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB34FN AS "PB34FNX".
       DATA DIVISION.
       LINKAGE SECTION.
       01  FN-RESULT PIC 9(4).
       PROCEDURE DIVISION RETURNING FN-RESULT.
       FN-P.
           MOVE 1989 TO FN-RESULT.
           GOBACK.
       END FUNCTION PB34FN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB34MN AS "PB34MNX".
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB34FN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB34CBX".
           MOVE FUNCTION PB34FN TO WS-N.
           DISPLAY "FN=" WS-N.
           GOBACK.
       END PROGRAM PB34MN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB34CB AS "PB34CBX".
       PROCEDURE DIVISION.
       CB-P.
           DISPLAY "CALLEE-VIA-AS-LITERAL".
           GOBACK.
       END PROGRAM PB34CB.
*>--- test
*> id: pb303_as_module_name_and_invoke
*> rules: [SR-8.3.2.2-L3.6, GR-8.3.2.2-L4.2, GR-11.7.4-1, GR-11.10.4-1, FMT-11.7.2]
*> accept: [2023]
*> portable: unverified
*>---
       *> kb/Work PB303 - the AS externalized-name phrase, the half only COBOL-2023 can
       *> observe: WHICH of the two names each surface reports.
       *>
       *> 1. FUNCTION MODULE-NAME(CURRENT) reports the DECLARED name PB303MO, not the AS
       *>    literal.  ISO 15.65.4 r4 leaves the FORM implementor-defined - "The
       *>    implementor may return the name as specified in the program-id, function-id,
       *>    or method-id paragraph.  They may also return the name as specified in the AS
       *>    clause of the Identification Division if used" - and docs/CONFORMANCE.md
       *>    DOC-A.1-135 documents the program-id form.  WS-NAME is PIC X(10) and
       *>    "PB303MO" is seven characters, so the MOVE space-fills three to the right
       *>    (ISO 14.9.24.4 GR3, alphanumeric receiving item) - the brackets make that
       *>    fill visible, and a compiler returning the eight-character "PB303MOX" would
       *>    show one fewer space.
       *> 2. INVOKE WS-OBJ "PB303MDX" reaches METHOD-ID PB303MD AS "PB303MDX".  ISO
       *>    14.9.23.2 gives INVOKE no WORD form for the method at all - only literal-1 or
       *>    identifier-2 - and 14.9.23.4 GR2 a) resolves that literal "as described in
       *>    8.3.2.2, User-defined words", i.e. against the externalized name.  The method
       *>    is therefore reachable ONLY under its AS literal, exactly as CALL is.
       *> 3. CLASS-ID PB303CL AS "PB303CLX" carries the phrase too (ISO 11.3.2), while the
       *>    object-class-name stays the word every reference uses (8.4.6.4) - the
       *>    REPOSITORY entry and the OBJECT REFERENCE clause below both name PB303CL.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB303CL AS "PB303CLX" INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. PB303MD AS "PB303MDX".
       PROCEDURE DIVISION.
       MD-P.
           DISPLAY "METHOD-VIA-AS-LITERAL".
           GOBACK.
       END METHOD PB303MD.
       END OBJECT.
       END CLASS PB303CL.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB303MO AS "PB303MOX".
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB303CL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-OBJ USAGE OBJECT REFERENCE PB303CL.
       01  WS-NAME PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION MODULE-NAME(CURRENT) TO WS-NAME.
           DISPLAY "CUR=[" WS-NAME "]".
           INVOKE PB303CL "NEW" RETURNING WS-OBJ.
           INVOKE WS-OBJ "PB303MDX".
           GOBACK.
       END PROGRAM PB303MO.
