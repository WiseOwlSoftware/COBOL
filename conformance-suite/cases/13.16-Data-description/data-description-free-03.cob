*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb487-constant-record-excluded-clauses
*> rules: [SR-13.16.3-13]
*> portable: unverified
*>---
      *> kb/Work PB487 - ISO 13.16.3 syntax rule 13, paragraph 1: "The ANY LENGTH, BASED, BLANK WHEN ZERO,
      *> DYNAMIC LENGTH, select-when, SYNCHRONIZED, and TYPEDEF clauses and validation-clauses shall not be
      *> specified in the same data description entry with the CONSTANT RECORD clause, or in any data
      *> description entry subordinate to a data description entry with the CONSTANT RECORD clause."
      *> EIGHT excluded clauses.  The check was an `||` chain over five decode flags - ANY LENGTH, BASED,
      *> BLANK WHEN ZERO, SYNCHRONIZED, TYPEDEF - so DYNAMIC LENGTH, select-when and the validation clauses
      *> were invisible to it and this entry compiled clean.  The rule now reads the WRITTEN clause SET of the
      *> entry against ConstantRecordExcluded, a constant transcribed from the sentence above and pinned by
      *> DataClauseKindDriftTests, and the message NAMES which excluded clause was specified.
      *> COBOL1549 (the CONSTANT RECORD band).  COBOL1563 fires too and correctly: SR18 is the mirror
      *> rule, and CONSTANT RECORD is not among DYNAMIC LENGTH's five permitted co-clauses either.
      *> Rejected from 2014, not 85/2002: DYNAMIC LENGTH is a COBOL-2014 introduction, so below it this source
      *> is a different program and the introduction gate answers first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB487CR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A CONSTANT RECORD DYNAMIC LENGTH PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb4602-type-aligned-one-refusal
*> rules: [SR-13.16.3-14]
*> portable: unverified
*>---
      *> ISO 1989:2023 13.16.3 SR14: "The TYPE clause shall not be specified in the same data description
      *> entry with any clauses except BASED, CLASS, CONSTANT RECORD, DEFAULT, DESTINATION, entry-name,
      *> EXTERNAL, GLOBAL, INVALID, level-number, OCCURS, PRESENT WHEN, PROPERTY, TYPEDEF, VALIDATE-STATUS,
      *> VALUE, and VARYING."  ALIGNED is not among them, so entry X has exactly ONE defect: COBOL2150.
      *> The recovery drops the refused co-clause and keeps the TYPE reference, so X is described by T
      *> (13.18.57.4 GR1) like a legal entry and draws no second diagnostic (kb/Work PB4602): the former recovery
      *> cleared the TYPE clause, and X, a PICTURE-less leaf, drew a false COBOL1942 ("not an elementary or group
      *> data item") and a COBOL0881 as well. The one-diagnostic count is pinned by ReferenceCompositionRecoveryTests.
      *> reject-at omits 85 because the TYPE clause is itself a COBOL-2002 introduction there (COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4602TA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 A PIC X.
       01 X TYPE T ALIGNED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb513-type-entry-composition
*> rules: [SR-13.16.3-14]
*> portable: unverified
*>---
      *> ISO 1989:2023 13.16.3 SR14: "The TYPE clause shall not be specified in the same data description
      *> entry with any clauses except BASED, CLASS, CONSTANT RECORD, DEFAULT, DESTINATION, entry-name,
      *> EXTERNAL, GLOBAL, INVALID, level-number, OCCURS, PRESENT WHEN, PROPERTY, TYPEDEF, VALIDATE-STATUS,
      *> VALUE, and VARYING." PICTURE, USAGE, JUSTIFIED, SYNCHRONIZED, SIGN, BLANK WHEN ZERO, REDEFINES and
      *> GROUP-USAGE are every clause of the 13.16.2 format-1 clause list that is OUTSIDE that set and can be
      *> written on an entry that also carries TYPE, so each entry below is one violation: COBOL2150.
      *>
      *> THE HARM IS A WRONG ANSWER, NOT MERE ACCEPTANCE (kb/Work PB513). SR14 is the warrant for the one
      *> description copy, whose receiver-wins rule is safe only while the subject can own none of the clauses
      *> it carries; unenforced, A1's own PICTURE silently DISCARDED the type's declared description and
      *> 01 T IS TYPEDEF PIC X(3). 01 A TYPE T PIC 9(5). gave A a 5-digit numeric item that 13.18.57.4 GR1
      *> never described - defeating 8.5.3's whole purpose. Its SR12 twin for SAME AS is COBOL1555.
      *> The permitted co-clauses are the positive golden conformance:cases/13.16-Data-description/pb513_type_entry_composition.
      *> reject-at omits 85 because the TYPE clause is itself a COBOL-2002 introduction there (COBOL0900,
      *> a different rule and code).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB513XC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T IS TYPEDEF PIC S9(5).
       01  TG IS TYPEDEF.
           05  TGA PIC N(2) USAGE NATIONAL.
       01  Z PIC X(3).
       01  A1 TYPE T PIC 9(5).
       01  A2 TYPE T USAGE PACKED-DECIMAL.
       01  A3 TYPE T JUSTIFIED RIGHT.
       01  A4 TYPE T SYNCHRONIZED.
       01  A5 TYPE T SIGN IS LEADING SEPARATE.
       01  A6 TYPE T BLANK WHEN ZERO.
       01  A7 REDEFINES Z TYPE T.
       01  A8 TYPE TG GROUP-USAGE NATIONAL.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb513_type_entry_composition
*> rules: [SR-13.16.3-14]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB513 - the SR14-PERMITTED co-clauses of a TYPE entry, and the description that governs.
      *>
      *> ISO 1989:2023 13.16.3 SR14 lists the clauses that MAY share a data description entry with TYPE:
      *> "BASED, CLASS, CONSTANT RECORD, DEFAULT, DESTINATION, entry-name, EXTERNAL, GLOBAL, INVALID,
      *> level-number, OCCURS, PRESENT WHEN, PROPERTY, TYPEDEF, VALIDATE-STATUS, VALUE, and VARYING."
      *> Every entry below writes one of them, so every entry below is LEGAL and the whole program compiles.
      *> The complement - PICTURE, USAGE, JUSTIFIED, SYNCHRONIZED, SIGN, BLANK WHEN ZERO, REDEFINES and
      *> GROUP-USAGE - is conformance:cases/13.16-Data-description/pb513-type-entry-composition (COBOL2150).
      *>
      *> WHAT THE SUBJECT'S DESCRIPTION IS, computed from the rules and not read off a run:
      *>   13.18.57.4 GR1 - "the data description entry ... is treated as though it were described with the
      *>     data description clauses of the type declaration", so A, B, C and F are each PIC X(3) - the
      *>     description T declares - and FUNCTION LENGTH of each is 3 (13.18.40.4 GR: each 'X' represents one
      *>     character position, X(3) is three). This is the fact SR14 protects: with the rule unenforced an
      *>     own PICTURE on the subject won instead, and the type's description was silently discarded.
      *>   13.18.57.4 GR3 - the subject's OWN VALUE clause takes precedence over the type declaration's, so
      *>     A shows "abc" and not T's own value (T declares none here; the rule is what makes VALUE legal
      *>     on the subject at all).
      *>   13.18.38 OCCURS (below level 01, 13.18.38.3 SR1 a) - B is 3 occurrences of that same 3-character description; MOVE "xy" TO B(2)
      *>     space-fills to the right (14.9.25.4 GR5 / 14.6.8, an alphanumeric receiver), so B(2) is "xy ".
      *>   TYPEDEF with TYPE - TT is a type declaration whose own description is TYPE T, so F, which is
      *>     TYPE TT, is PIC X(3) through the two GR1 hops.
      *>   A group type - TG declares two elementary items of 2 and 2 character positions, so D is 4
      *>     (8.5.1.6.1 - the size of a group item is the sum of its subordinate items' character positions).
      *>
      *> The TYPE clause and the TYPEDEF clause are COBOL-2002 introductions (Annex E.2), which is why this
      *> golden's introducing edition is 2002; BASED (E is declared, never referenced) and GLOBAL are written
      *> here only to pin that SR14 admits them beside TYPE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB513TC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T IS TYPEDEF PIC X(3).
       01  TT IS TYPEDEF TYPE T.
       01  TG IS TYPEDEF.
           05  TGA PIC X(2).
           05  TGB PIC 9(2).
       01  A TYPE T VALUE "abc".
       01  BG.
           05  B TYPE T OCCURS 3.
       01  C TYPE T IS GLOBAL.
       01  D TYPE TG.
       01  E TYPE T BASED.
       01  F TYPE TT.
       PROCEDURE DIVISION.
           DISPLAY "A=[" A "] LEN=" FUNCTION LENGTH(A)
           MOVE "xy" TO B(2)
           DISPLAY "B2=[" B(2) "] LEN=" FUNCTION LENGTH(B(2))
           MOVE "pqr" TO C
           DISPLAY "C=[" C "] LEN=" FUNCTION LENGTH(C)
           MOVE "ab12" TO D
           DISPLAY "D=[" D "] LEN=" FUNCTION LENGTH(D)
           MOVE "uvw" TO F
           DISPLAY "F=[" F "] LEN=" FUNCTION LENGTH(F)
           GOBACK.
END PROGRAM PB513TC.
*>--- test
*> id: pb488-typedef-filler
*> rules: [SR-13.16.3-15]
*> portable: unverified
*>---
*> ISO 1989:2023 13.16.3 syntax rule 15's SECOND half - "and for which the data-name format of the
*> entry-name clause is specified". A FILLER entry-name is the other format of the entry-name clause
*> (13.18.20), so a FILLER TYPEDEF declares a type nothing can name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-TYPEDEF-FILLER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FILLER IS TYPEDEF PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY "X"
           STOP RUN.
*>--- test
*> id: pb488-typedef-level-77
*> rules: [SR-13.16.3-15]
*> portable: unverified
*>---
*> ISO 1989:2023 13.16.3 syntax rule 15 - "The TYPEDEF clause may be specified only in a data description
*> entry whose level-number is 1 and for which the data-name format of the entry-name clause is specified."
*>
*> The LEVEL-NUMBER half, level-77 spelling: 77 is a level-number the entry may otherwise carry, and it is
*> not 1. TYPEDEF is a COBOL-2002 addition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-TYPEDEF-LEVEL-77.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77 T IS TYPEDEF PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY "X"
           STOP RUN.
*>--- test
*> id: pb488-typedef-subordinate
*> rules: [SR-13.16.3-15]
*> portable: unverified
*>---
*> ISO 1989:2023 13.16.3 syntax rule 15's LEVEL-NUMBER half, subordinate spelling - a TYPEDEF clause on an
*> entry that lands under an open parent, whose level-number is by construction not 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-TYPEDEF-SUBORDINATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T IS TYPEDEF PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY "X"
           STOP RUN.
*>--- test
*> id: pb488_condition_name_associations_ok
*> rules: [SR-13.16.3-15, SR-13.16.3-24, SR-13.18.60.3-11]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB488 - THE OVER-REJECTION GUARD for the ISO 13.16.3 SR24 condition-name association screen.
      *> SR24 is an EXCLUSION list, so the hazard a screen for it creates is refusing legal COBOL, not
      *> admitting illegal COBOL. Every leg below is a shape SR24 does NOT exclude, chosen because the
      *> neighbouring letter would catch it if the predicate were written one word wider.
      *>
      *> 1) CONSECUTIVE 88s. SR24 a) excludes "another level 88 entry" from BEING a conditional variable,
      *>    which is precisely what makes a RUN of condition-names share one: the rule's own second sentence
      *>    is plural - "The condition-name entries for a particular conditional variable shall immediately
      *>    follow the entry describing the item". P-AB, P-CD and P-AB-OR-CD all associate with P.
      *>    P = "AB", so P-AB is true, P-CD is false, and P-AB-OR-CD (13.18.63.2 format 3's literal list) is
      *>    true on its first literal.
      *> 2) AN ALPHANUMERIC GROUP WHOSE MEMBERS ARE ALL USAGE DISPLAY. SR24 c) excludes only a group
      *>    "containing items with a usage other than display". 8.8.4.2.1 treats AG as an elementary
      *>    alphanumeric item, whose value is its members' concatenation "ABCD", so AG-COND is true.
      *> 3) AN 88 AFTER A LEVEL-66 ALIAS ELSEWHERE IN THE SECTION. SR24 b) excludes the alias itself; it says
      *>    nothing about later entries. Q follows R1 in source but is an ordinary entry, so Q-AB is a normal
      *>    association and is true.
      *> 4) AN ELEMENTARY MEMBER OF A STRONG TYPE DECLARATION. SR24 g)'s second arm excludes "a GROUP item
      *>    subordinate to such a type declaration" - an elementary member is not one. F1 of the TYPE
      *>    reference V is moved "AB", so F1-AB is true.
      *> 5) A GROUP CONTAINING AN OCCURS DEPENDING ON TABLE. SR24 h) excludes "a variable-length group", and
      *>    8.5.1.12.1 defines that as "a group item whose data description has at least one dynamic-length
      *>    elementary item or dynamic-capacity table as a subordinate item". An occurs-depending-on group is
      *>    a DIFFERENT shape - the standard lists the two separately (13.18.12.3 SR2 names "an
      *>    occurs-depending-on group item, a variable-length group, or a dynamic-length elementary item") -
      *>    so ODO-COND is legal. Its literal "ZZZZZ" differs from the group's image in the first character
      *>    position under any extent (8.8.4.2.7 compares left to right), so the answer is N without
      *>    depending on how the ODO extent is measured.
      *> 6) A GROUP CONTAINING A FIXED OCCURS TABLE OF DISPLAY ITEMS. Same c) reasoning as leg 2; the image
      *>    after the two MOVEs is "AABB", so TG-COND is true.
      *> 7) A NATIONAL GROUP. SR24 c) is confined to an ALPHANUMERIC group; 13.18.29.4 GR2 makes NG "an
      *>    elementary item of usage national described with PICTURE N(m)", i.e. not an alphanumeric group at
      *>    all, so its members' usage national does not exclude it. Its as-if image is N"AB", so NG-COND is
      *>    true.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-ASSOC-OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P PIC X(2) VALUE "AB".
       88 P-AB VALUE "AB".
       88 P-CD VALUE "CD".
       88 P-AB-OR-CD VALUE "AB" "CD".
       01 AG.
       88 AG-COND VALUE "ABCD".
          05 AGX PIC X(2) VALUE "AB".
          05 AGY PIC X(2) VALUE "CD".
       01 REC.
          05 RA PIC X(2) VALUE "AB".
          05 RB PIC X(2) VALUE "CD".
       66 R1 RENAMES RA THRU RB.
       01 Q PIC X(2) VALUE "AB".
       88 Q-AB VALUE "AB".
       01 T IS TYPEDEF STRONG.
          05 F1 PIC X(2).
       88 F1-AB VALUE "AB".
          05 F2 PIC X(2).
       01 V TYPE T.
       01 ODO-G.
       88 ODO-COND VALUE "ZZZZZ".
          05 ODO-N PIC 9 VALUE 2.
          05 ODO-E PIC X(2) OCCURS 1 TO 3 DEPENDING ON ODO-N.
       01 TG.
       88 TG-COND VALUE "AABB".
          05 TGE PIC X(2) OCCURS 2.
       01 NG GROUP-USAGE NATIONAL.
       88 NG-COND VALUE N"AB".
          05 NGF PIC N(2) VALUE N"AB".
       PROCEDURE DIVISION.
           MOVE "AB" TO F1 OF V
           MOVE "AA" TO TGE(1)
           MOVE "BB" TO TGE(2)
           IF P-AB DISPLAY "P-AB=Y" ELSE DISPLAY "P-AB=N" END-IF
           IF P-CD DISPLAY "P-CD=Y" ELSE DISPLAY "P-CD=N" END-IF
           IF P-AB-OR-CD DISPLAY "P-EITHER=Y" ELSE DISPLAY "P-EITHER=N" END-IF
           IF AG-COND DISPLAY "AG=Y" ELSE DISPLAY "AG=N" END-IF
           IF Q-AB DISPLAY "Q-AB=Y" ELSE DISPLAY "Q-AB=N" END-IF
           IF F1-AB OF V DISPLAY "F1-AB=Y" ELSE DISPLAY "F1-AB=N" END-IF
           IF ODO-COND DISPLAY "ODO=Y" ELSE DISPLAY "ODO=N" END-IF
           IF TG-COND DISPLAY "TG=Y" ELSE DISPLAY "TG=N" END-IF
           IF NG-COND DISPLAY "NG=Y" ELSE DISPLAY "NG=N" END-IF
           GOBACK.
END PROGRAM PB488-COND-ASSOC-OK.
*>--- test
*> id: based-level-05
*> rules: [SR-13.16.3-16]
*> portable: unverified
*>---
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPT07.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 B PIC X(5) BASED.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: pb516-based-in-file-section
*> rules: [SR-13.16.3-16]
*> portable: unverified
*>---
      *> kb/Work PB516 - ISO 13.16.3 SR16 (cite.py OK): "The BASED clause may be
      *> specified only in data description entries in the linkage section, in
      *> the working-storage section, and in the local-storage section." A BASED
      *> record under a file description entry is refused (it used to compile:
      *> a record area the file fills, described as an unallocated template).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB516FD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB516FD.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R BASED PIC X(10).
       WORKING-STORAGE SECTION.
       77  Z PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
*>--- test
*> id: pb516-composed-based-in-file-section
*> rules: [SR-13.16.3-16]
*> portable: unverified
*>---
      *> kb/Work PB516 - the SAME rule (ISO 13.16.3 SR16, cite.py OK) for a BASED
      *> clause a TYPE clause COMPOSES: 13.18.57.4 GR1 (cite.py OK) makes the TYPE
      *> clause's effect "as though the data description identified by
      *> type-name-1 had been coded in place", so R under the FD is a BASED entry
      *> in the file section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB516FDT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB516FDT.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R TYPE T.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF BASED PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
*>--- test
*> id: pb516_based_residence
*> rules: [SR-13.16.3-16]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB516 - ISO 13.16.3 SR16 (cite.py OK): "The BASED clause may be
      *> specified only in data description entries in the linkage section, in
      *> the working-storage section, and in the local-storage section. The level
      *> number of such data description entries shall be 1 or 77." Every admitted
      *> residence binds as a based item: a 77 and an 01 in working-storage, an
      *> entry composed BASED by a TYPE clause (13.18.57.4 GR1), and a
      *> local-storage 01. Each is pointed at BUF by SET ADDRESS OF, so
      *> each shows BUF's leading characters at its own length.
      *> Expected: WXYZ/WX/WXY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB516RES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BUF PIC X(4) VALUE "WXYZ".
       77 A BASED PIC X(4).
       01 T TYPEDEF BASED PIC X(2).
       01 B TYPE T.
       LOCAL-STORAGE SECTION.
       01 C BASED PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET ADDRESS OF A TO ADDRESS OF BUF
           SET ADDRESS OF B TO ADDRESS OF BUF
           SET ADDRESS OF C TO ADDRESS OF BUF
           DISPLAY A "/" B "/" C
           GOBACK.
END PROGRAM PB516RES.
