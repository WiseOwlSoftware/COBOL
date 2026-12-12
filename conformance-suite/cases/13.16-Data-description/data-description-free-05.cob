*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb488-cond-var-group-synchronized-member
*> rules: [SR-13.16.3-24]
*> portable: unverified
*>---
*> ISO 1989:2023 13.16.3 syntax rule 24 d) - "A group containing items described with a JUSTIFIED or
*> SYNCHRONIZED clause."
*>
*> The SYNCHRONIZED half, written on the MEMBER. 13.18.55.4 GR2 lets a synchronized item leave unused bytes
*> between natural boundaries which "are included in the size of any alphanumeric group item ... that
*> contains the subject of the entry", so the containing group's image is implementor-positioned and the
*> rule excludes it from being a conditional variable.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-GROUP-SYNC-MEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
       88 G-COND VALUE "ABCD".
          05 X PIC 9(4) SYNCHRONIZED.
          05 Y PIC X(2) VALUE "CD".
       PROCEDURE DIVISION.
           IF G-COND DISPLAY "T" ELSE DISPLAY "F" END-IF
           STOP RUN.
*>--- test
*> id: pb488-cond-var-group-synchronized-self
*> rules: [SR-13.16.3-24]
*> portable: unverified
*>---
*> ISO 1989:2023 13.16.3 syntax rule 24 d) - "A group containing items described with a JUSTIFIED or
*> SYNCHRONIZED clause."
*>
*> The SYNCHRONIZED half written on the GROUP ITSELF. 13.18.55.3 SR1 permits it there ("The SYNCHRONIZED
*> clause may be specified for group and elementary items") and 13.18.55.4 GR1 makes that a description of
*> the members: "When this clause is specified for a group item, it is treated as though it had instead been
*> separately specified for each of the subordinate elementary items for which this clause is permitted." So
*> G contains items described with a SYNCHRONIZED clause and d) excludes it. The binder records the clause on
*> the entry that wrote it rather than propagating it, so a screen reading only the members would miss this
*> spelling entirely. A group-level SYNCHRONIZED is a COBOL-2023 addition, so only 2023 reaches d) here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-GROUP-SYNC-SELF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G SYNCHRONIZED.
       88 G-COND VALUE "ABCD".
          05 X PIC X(2) VALUE "AB".
          05 Y PIC X(2) VALUE "CD".
       PROCEDURE DIVISION.
           IF G-COND DISPLAY "T" ELSE DISPLAY "F" END-IF
           STOP RUN.
*>--- test
*> id: pb488-cond-var-level-66
*> rules: [SR-13.16.3-24]
*> portable: unverified
*>---
*> ISO 1989:2023 13.16.3 syntax rule 24 - "A condition-name may be associated with any data description
*> entry that contains a level-number except the following: ... b) A level 66 entry."
*>
*> kb/Work PB488: this was a WRONG ANSWER, not a permissiveness. A level-66 RENAMES entry never enters the
*> binder's level stack, so the old `stack.Peek()` reader walked BACK PAST the alias and bound COND-R to the
*> preceding `05 B` - the probe printed BOUND-TO-B, i.e. the condition-name the programmer wrote over the
*> renamed span answered about a different item. Every edition rejects: the exclusion is COBOL-85 text too
*> ("Condition-names may be associated with any data description entry which contains a level-number except
*> ... a level 66 item").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-LEVEL-66.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC X(2) VALUE "AB".
          05 B PIC X(2) VALUE "CD".
       66 R1 RENAMES A THRU B.
       88 COND-R VALUE "CD".
       PROCEDURE DIVISION.
           IF COND-R DISPLAY "BOUND-TO-B" ELSE DISPLAY "NOT-B" END-IF
           STOP RUN.
*>--- test
*> id: pb488-cond-var-none
*> rules: [SR-13.16.3-24]
*> portable: unverified
*>---
*> ISO 1989:2023 13.16.3 syntax rule 24 - "The condition-name entries for a particular conditional variable
*> shall immediately follow the entry describing the item with which the condition-name is associated."
*>
*> This level-88 entry is the FIRST entry of working-storage, so it follows no entry at all and has no
*> conditional variable. kb/Work PB488: the binder bound an 88 only `if (stack.Count > 0)` and said nothing
*> otherwise, so this compiled clean and threw NotImplementedCobolFeatureException at RUN TIME on IF ORPHAN -
*> a compile-time syntax rule reported, if at all, as a run-time crash.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-NONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       88 ORPHAN VALUE "AB".
       01 A PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
           IF ORPHAN DISPLAY "T" ELSE DISPLAY "F" END-IF
           STOP RUN.
*>--- test
*> id: pb488-cond-var-strong-typedef
*> rules: [SR-13.16.3-24]
*> portable: unverified
*>---
*> ISO 1989:2023 13.16.3 syntax rule 24 - "... g) A type declaration described with the STRONG phrase, or a
*> group item subordinate to such a type declaration."
*>
*> The subject here is the type DECLARATION itself. kb/Work PB488 measured the condition-name being cloned
*> onto every TYPE reference site and evaluating there. TYPEDEF STRONG is a COBOL-2002 addition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-STRONG-TYPEDEF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T IS TYPEDEF STRONG.
       88 T-COND VALUE "AB".
          05 F1 PIC X(2).
       01 V TYPE T.
       PROCEDURE DIVISION.
           MOVE "AB" TO F1 OF V
           IF T-COND DISPLAY "T" ELSE DISPLAY "F" END-IF
           STOP RUN.
*>--- test
*> id: pb488-cond-var-strong-typedef-subordinate-group
*> rules: [SR-13.16.3-24]
*> portable: unverified
*>---
*> ISO 1989:2023 13.16.3 syntax rule 24 g)'s SECOND arm - "or a group item subordinate to such a type
*> declaration". G is a group inside a STRONG type declaration, so it may not be a conditional variable even
*> though the declaration root is not the subject. (An ELEMENTARY member of the same template may be one -
*> the letter says "a group item" - which the positive golden pb488_condition_name_associations_ok pins.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-STRONG-SUB-GROUP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T IS TYPEDEF STRONG.
          05 G.
       88 G-COND VALUE "AB".
             10 F1 PIC X(2).
       01 V TYPE T.
       PROCEDURE DIVISION.
           MOVE "AB" TO F1 OF G OF V
           IF G-COND DISPLAY "T" ELSE DISPLAY "F" END-IF
           STOP RUN.
*>--- test
*> id: pb488-cond-var-variable-length-group-dynamic-capacity
*> rules: [SR-13.16.3-24]
*> portable: unverified
*>---
*> ISO 1989:2023 13.16.3 syntax rule 24 - "... h) A variable-length group."
*>
*> 8.5.1.12.1 defines the shape: "A variable-length group is a group item whose data description has at
*> least one dynamic-length elementary item or dynamic-capacity table as a subordinate item." G holds a
*> dynamic-capacity table, so it has no fixed record window to compare a condition-name's literal against -
*> kb/Work PB488 measured it compiling and then crashing at run time in the group image.
*> OCCURS DYNAMIC is a COBOL-2014 addition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-VLG-DYNCAP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
       88 G-COND VALUE "AB".
          05 E PIC X(2) OCCURS DYNAMIC CAPACITY IN N FROM 1 TO 3.
       PROCEDURE DIVISION.
           IF G-COND DISPLAY "T" ELSE DISPLAY "F" END-IF
           STOP RUN.
*>--- test
*> id: pb488-cond-var-variable-length-group-dynamic-length
*> rules: [SR-13.16.3-24]
*> portable: unverified
*>---
*> ISO 1989:2023 13.16.3 syntax rule 24 h) with 8.5.1.12.1 - the DYNAMIC LENGTH half of "a variable-length
*> group is a group item whose data description has at least one dynamic-length elementary item or
*> dynamic-capacity table as a subordinate item". The DYNAMIC LENGTH clause is a COBOL-2023 addition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-VLG-DYNLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
       88 G-COND VALUE "AB".
          05 D PIC X DYNAMIC LENGTH LIMIT IS 5.
       PROCEDURE DIVISION.
           IF G-COND DISPLAY "T" ELSE DISPLAY "F" END-IF
           STOP RUN.
*>--- test
*> id: pb947-cond-var-variable-length-group-with-comp-member
*> rules: [SR-13.16.3-24]
*> portable: unverified
*>---
*> ISO 1989:2023 13.16.3 syntax rule 24 h) - "A variable-length group." with 3.11 and 8.5.1.12.1. VG is a variable-length
*> group (it has a dynamic-length elementary item as a subordinate, 8.5.1.12.1), so it is NOT an alphanumeric group item
*> (3.11 excludes a variable-length group item by name) and letter c) "An alphanumeric group containing items with a
*> usage other than display" is not the rule it violates, even though V1 is USAGE BINARY. The .err pins the LETTER,
*> because every lettered exclusion produces COBOL1976 and only the quoted sentence differs (kb/Work PB947).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB947-COND-VAR-VLG-COMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VG.
          88 VG-A VALUE "XXXXXX".
          05 V1 PIC 9(4) COMP.
          05 V2 PIC X DYNAMIC LENGTH LIMIT IS 5.
       PROCEDURE DIVISION.
           IF VG-A DISPLAY "T" ELSE DISPLAY "F" END-IF
           STOP RUN.
*>--- test
*> id: pb849-condition-name-entry-filler
*> rules: [SR-13.16.3-24, FMT-13.16.2]
*> portable: unverified
*>---
      *> ISO 13.16.2 formats 3 and 4 print the level-88 entries as
      *>     88 condition-name-1 value-clause .
      *>     88 [ condition-name-2 ] value-clause .
      *> Neither carries an entry-name clause, so FILLER (13.18.20.2
      *> format 3, the filler format of the entry-name clause, which only
      *> format 1 carries) is not a name either format admits; 13.16.3
      *> SR24 - "Format 3 or 4 is used for each condition-name". Edition-
      *> independent. Before kb/Work PB849 this compiled CLEAN and the
      *> entry evaporated with no diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB849NEG88F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X VALUE "A".
          88 FILLER VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY A
           STOP RUN.
*>--- test
*> id: message-tag-refused-condition-name
*> rules: [SR-13.16.3-24, SR-13.18.60.3-11]
*> portable: unverified
*>---
      *> kb/Work PB4740 - a message tag (USAGE MESSAGE-TAG, ISO 13.18.60.4 GR9: class and category message-tag) in a position its rules refuse.
      *> ISO 13.16.3 SR24 e): "A data item of the class index, message-tag, object, or pointer." is not a
      *> conditional variable; 13.18.60.3 SR11 states it from the usage side.
      *> A level-88 entry follows a message tag.
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMESSAGETAGREFUSEDCONDITIONNAME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
          88 T-OK VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CONTINUE
           STOP RUN.
       END PROGRAM NEGMESSAGETAGREFUSEDCONDITIONNAME.
*>--- test
*> id: pb488-cond-var-class-object
*> rules: [SR-13.16.3-24, SR-13.18.60.3-11]
*> portable: unverified
*>---
*> ISO 1989:2023 13.16.3 syntax rule 24 e) / 13.18.60.3 syntax rule 11 - a data item of the class object
*> shall not be a conditional variable. The object-reference sibling of the pointer case, measured by
*> kb/Work PB488 to leak the same raw Roslyn error. USAGE OBJECT REFERENCE is a COBOL-2002 addition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-CLASS-OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       88 O-NULL VALUE NULL.
       PROCEDURE DIVISION.
           IF O-NULL DISPLAY "T" ELSE DISPLAY "F" END-IF
           STOP RUN.
