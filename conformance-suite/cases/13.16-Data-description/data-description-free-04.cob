*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb487-any-length-excluded-clauses
*> rules: [SR-13.16.3-17]
*> portable: unverified
*>---
      *> kb/Work PB487 - ISO 13.16.3 syntax rule 17: "If the ANY LENGTH clause is specified, the only other
      *> clauses permitted are level-number, entry-name, PICTURE, USAGE, and VALUE."
      *> IS GLOBAL is not among them.  The check was an `||` chain over ten decode flags and GLOBAL was not one
      *> of them - deliberately so, in a sense: 13.18.27's clause binds POST-BUILD (CallBindExternalAndGlobal),
      *> so it leaves no flag for an allowlist keyed on decode state to test, and this entry compiled clean.
      *> Reading the WRITTEN clause SET off the parse tree instead of the decode flags is what fixes that whole
      *> CLASS of miss - PROPERTY escaped for the same reason, and ALIGNED, CONSTANT RECORD, DYNAMIC LENGTH,
      *> GROUP-USAGE, SAME AS, SELECT WHEN and the validation clauses escaped simply by never being listed.
      *> Nine of the fourteen clauses SR17 excludes were invisible.  COBOL1542.
      *> Rejected from 2002: the ANY LENGTH clause is a COBOL-2002 introduction.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB487AL2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH IS GLOBAL.
       PROCEDURE DIVISION USING L.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           EXIT PROGRAM.
*>--- test
*> id: pb64t6-picture-locale-sign
*> rules: [SR-13.16.3-19]
*> portable: unverified
*>---
      *> ISO 13.16.3 SR19 - "If the LOCALE phrase of the PICTURE clause is specified, the SIGN clause shall not
      *> be specified" (a format-2 item's sign representation is the LOCALE's, 13.18.40.5 r13) - COBOL1674.
      *> The SCREEN twin is 13.17.3 SR9; a REPORT GROUP entry carries NO such rule (13.15.3 - kb/Work PB113's
      *> asserted non-arm).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T6SG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE FR IS "fr-FR".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P PIC +Z9 LOCALE IS FR SIZE IS 6 SIGN IS LEADING SEPARATE.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb485-level-77-filler
*> rules: [SR-13.16.3-2]
*> portable: unverified
*>---
      *> ISO 13.16.3 SR2: "The data-name format of the entry-name clause
      *> shall be specified if level-number is 77." 13.18.33.4 GR2a says
      *> why -- level 77 identifies a NONCONTIGUOUS working storage, local
      *> storage or linkage item, and an item nothing can name is not one:
      *> it has no group to be a part of and no name to be referenced by,
      *> so it is unreachable storage. FILLER is the filler format of the
      *> entry-name clause, not the data-name format. kb/Work PB485.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB485NB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC X(3) VALUE "ABC".
       77  FILLER PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY V
           STOP RUN.
*>--- test
*> id: pb485-level-77-unnamed
*> rules: [SR-13.16.3-2]
*> portable: unverified
*>---
      *> ISO 13.16.3 SR2 again, through SR4: "If no entry-name clause is
      *> specified, it is as though the filler format of the entry-name
      *> clause were specified." An OMITTED entry-name is therefore the
      *> filler format and fails SR2 exactly as the written FILLER does --
      *> the sibling spelling of the same rule, and the one a screen that
      *> only tested for the literal word FILLER would miss.
      *> kb/Work PB485.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB485NC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC X(3) VALUE "ABC".
       77  PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY V
           STOP RUN.
*>--- test
*> id: pb1650-property-composed-based
*> rules: [SR-13.16.3-21]
*> portable: unverified
*>---
      *> kb/Work PB1650 - ISO 13.16.3 SR21 (cite.py OK): "The PROPERTY clause shall
      *> not be specified in the same data description entry as: a) a BASED
      *> clause". 13.18.57.4 GR1 (cite.py OK): the TYPE clause's effect is "as
      *> though the data description identified by type-name-1 had been coded in
      *> place", so P carries the BASED clause of T beside its PROPERTY clause.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1650CPB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF BASED PIC X(4).
       01 P TYPE T PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB1650CPB.
*>--- test
*> id: pb1650_property_typed
*> rules: [SR-13.16.3-21]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1650 - ISO 13.16.3 SR14 (cite.py OK) admits PROPERTY beside TYPE,
      *> and SR21 (cite.py OK) refuses it only beside a BASED or TYPEDEF clause. T
      *> is not BASED, so P TYPE T PROPERTY is legal: P is described as T's
      *> PIC X(4) VALUE "ABCD" (13.18.57.4 GR1) and its GET and SET accessors
      *> read and write it through the object property P OF O.
      *> Expected: ABCD / WXYZ.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1650PT INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF PIC X(4) VALUE "ABCD".
       01 P TYPE T PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB1650PT.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1650M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1650PT
           PROPERTY P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB1650PT.
       PROCEDURE DIVISION.
           INVOKE PB1650PT "NEW" RETURNING O.
           DISPLAY P OF O.
           MOVE "WXYZ" TO P OF O.
           DISPLAY P OF O.
           GOBACK.
       END PROGRAM PB1650M.
*>--- test
*> id: pb521-property-with-based
*> rules: [SR-13.16.3-21]
*> portable: unverified
*>---
      *> kb/Work PB521 / PB956 -- ISO 13.16.3 SR21: "The PROPERTY clause shall not be specified in the same
      *> data description entry as: a) a BASED clause, b) a TYPEDEF clause."  PB is BASED and PROPERTY at once.
      *> Until PB956 this was refused only by the whole-unit "BASED data in a class" stage; now the rule itself
      *> owns it, asked of the entry's own clauses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB521NB.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB521NB.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB521CB.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PB PIC X(4) BASED PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB521CB.
*>--- test
*> id: pb521-property-with-typedef
*> rules: [SR-13.16.3-21]
*> portable: unverified
*>---
      *> kb/Work PB521 -- ISO 13.16.3 SR21 b): the PROPERTY clause shall not be specified in the same data
      *> description entry as a TYPEDEF clause.  The property roster searched Roots for its subject, and a
      *> TYPEDEF entry is a template kept OFF Roots, so the subject was null and the entry was skipped as
      *> "already diagnosed" -- when nothing had diagnosed it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB521NT.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB521NT.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB521CT.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PT TYPEDEF PIC X(4) PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB521CT.
*>--- test
*> id: pb488-cond-var-after-constant-entry
*> rules: [SR-13.16.3-24]
*> portable: unverified
*>---
*> ISO 1989:2023 13.16.3 syntax rule 24 - "The condition-name entries for a particular conditional variable
*> shall immediately follow the entry describing the item with which the condition-name is associated."
*>
*> A CONSTANT entry (13.10) is a compile-time substitution and describes NO data item, so the 88 written
*> after one follows no entry describing an item. kb/Work PB488: the old `stack.Peek()` reader stepped over
*> the constant entry exactly as it stepped over a level-66 alias and silently associated ORPHAN with A.
*> The CONSTANT entry is a COBOL-2002 addition, so 85 rejects it at its own introduction gate instead.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-AFTER-CONSTANT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(2) VALUE "AB".
       01 K CONSTANT AS 3.
       88 ORPHAN VALUE "AB".
       PROCEDURE DIVISION.
           IF ORPHAN DISPLAY "T" ELSE DISPLAY "F" END-IF
           STOP RUN.
*>--- test
*> id: pb488-cond-var-alphanumeric-group-usage
*> rules: [SR-13.16.3-24]
*> portable: unverified
*>---
*> ISO 1989:2023 13.16.3 syntax rule 24 - "A condition-name may be associated with any data description
*> entry that contains a level-number except the following: ... c) An alphanumeric group containing items
*> with a usage other than display."
*>
*> G is an alphanumeric group (no GROUP-USAGE clause, 13.18.29.4 GR3) and X is USAGE BINARY, so G has no
*> character image to compare the condition-name's literal against. kb/Work PB488 measured it compiling and
*> EVALUATING. COBOL-85 states the same exclusion ("a group containing items with descriptions including
*> JUSTIFIED, SYNCHRONIZED or USAGE (other than USAGE IS DISPLAY)"), so every edition rejects.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-GROUP-USAGE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
       88 G-COND VALUE "ABCDEF".
          05 X PIC 9(4) USAGE BINARY VALUE 1.
          05 Y PIC X(2) VALUE "CD".
       PROCEDURE DIVISION.
           IF G-COND DISPLAY "T" ELSE DISPLAY "F" END-IF
           STOP RUN.
*>--- test
*> id: pb488-cond-var-any-length
*> rules: [SR-13.16.3-24]
*> portable: unverified
*>---
*> ISO 1989:2023 13.16.3 syntax rule 24 - "... f) A data item described with the ANY LENGTH clause."
*>
*> An ANY LENGTH formal has no length until it is bound to an argument (13.18.2.4), so a condition-name
*> over it has no fixed-size subject to compare - which is why the rule excludes it rather than leaving the
*> comparison implementor-defined. kb/Work PB488 measured the contained-program spelling compiling and
*> evaluating. ANY LENGTH is a COBOL-2002 addition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-ANY-LENGTH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ARG PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
           CALL "PB488-COND-VAR-ANY-LENGTH-SUB" USING ARG
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-ANY-LENGTH-SUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 AL PIC X ANY LENGTH.
       88 AL-C VALUE "AAA".
       PROCEDURE DIVISION USING AL.
           IF AL-C DISPLAY "T" ELSE DISPLAY "F" END-IF
           GOBACK.
       END PROGRAM PB488-COND-VAR-ANY-LENGTH-SUB.
       END PROGRAM PB488-COND-VAR-ANY-LENGTH.
*>--- test
*> id: pb488-cond-var-group-justified
*> rules: [SR-13.16.3-24]
*> portable: unverified
*>---
*> ISO 1989:2023 13.16.3 syntax rule 24 - "A condition-name may be associated with any data description
*> entry that contains a level-number except the following: ... d) A group containing items described with a
*> JUSTIFIED or SYNCHRONIZED clause."
*>
*> The JUSTIFIED member makes the group's character image depend on a right-justified store, so the group
*> cannot be a conditional variable. 13.18.31.3 SR1 confines JUSTIFIED to the elementary item level, so this
*> is the only spelling of the JUSTIFIED half of d). kb/Work PB488 measured it compiling and evaluating.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-GROUP-JUST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
       88 G-COND VALUE "ABCD".
          05 X PIC X(2) JUSTIFIED RIGHT.
          05 Y PIC X(2) VALUE "CD".
       PROCEDURE DIVISION.
           IF G-COND DISPLAY "T" ELSE DISPLAY "F" END-IF
           STOP RUN.
