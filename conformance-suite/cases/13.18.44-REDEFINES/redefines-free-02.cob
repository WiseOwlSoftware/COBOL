*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1282_redefines_in_weak_typedef_ok
*> rules: [SR-13.18.44.3-14]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1282's conforming counterpart. ISO 13.18.44.3 SR14 bars a data-name-2 that is "an item
      *> subordinate to a strongly-typed group item" -- and only that: 13.18.57.3 SR4 and Annex D.8.3 restrict items of
      *> a type declared with the STRONG phrase. WEAKT is a type declaration WITHOUT it, so the REDEFINES written
      *> inside its template, assumed by every group defined with the type-name (13.18.58.4 GR3), names a data-name-2
      *> that is subordinate to no strongly-typed group, and is legal. The strong spelling of the same template is the
      *> negative pb1282-redefines-in-strong-typedef.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1282WEAK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WEAKT IS TYPEDEF.
          05 SA PIC X(4) VALUE "abcd".
          05 SB REDEFINES SA PIC X(2).
       01 S1 TYPE WEAKT.
       01 S2 TYPE WEAKT.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "SA=" SA IN S1 " SB=" SB IN S1.
           MOVE "wxyz" TO SA IN S2.
           DISPLAY "SB2=" SB IN S2.
           GOBACK.
END PROGRAM PB1282WEAK.
*>--- test
*> id: pb2071-template-redefines-in-nested-strong
*> rules: [SR-13.18.44.3-14]
*> portable: unverified
*>---
      *> kb/Work PB2071 - an UNUSED TYPEDEF template. ISO 13.18.44.3 SR14 (cite.py OK): data-name-2 shall not be "an item
      *> subordinate to a strongly-typed group item". Inside U, G is a TYPE subject naming the STRONG T2 (strongly typed
      *> by ISO 8.5.3.1, cite.py OK), and the copy of T2's TB REDEFINES TA that G holds names TA, subordinate to G. T2's
      *> own entry conforms: T2's level-1 entry carries TYPEDEF, not a TYPE clause. No TYPE clause references the
      *> template, which has no storage (ISO 13.18.58.4 GR2, cite.py OK), but a syntax rule binds the source as written
      *> (ISO 4.3), so the template is non-conforming. Before kb/Work PB2071 ResolveRedefines walked the storage forest
      *> only, so this compiled clean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W37BPB2071SR14S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T2 IS TYPEDEF STRONG.
          05 TA PIC X(2).
          05 TB REDEFINES TA PIC X(2).
       01 U IS TYPEDEF STRONG.
          05 G TYPE T2.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "R10".
           STOP RUN.
*>--- test
*> id: pb2071-template-redefines-pointer
*> rules: [SR-13.18.44.3-14]
*> portable: unverified
*>---
      *> kb/Work PB2071 - an UNUSED TYPEDEF template. ISO 13.18.44.3 SR14 (cite.py OK): "Data-name-2 shall not be of
      *> class object, message-tag, or pointer, a strongly-typed group item, or an item subordinate to a strongly-typed
      *> group item." P is of class pointer. No TYPE clause references the template, which has no storage (ISO 13.18.58.4
      *> GR2, cite.py OK), but a syntax rule binds the source as written (ISO 4.3), so the template is non-conforming.
      *> Before kb/Work PB2071 ResolveRedefines walked the storage forest only, so this compiled clean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W37BPB2071SR14P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U IS TYPEDEF STRONG.
          05 P USAGE POINTER.
          05 Q REDEFINES P PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "P9".
           STOP RUN.
*>--- test
*> id: pb2071_unused_template_redefines_conforms
*> rules: [SR-13.18.44.3-14]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB2071 - COMPILE-ONLY positive: REDEFINES clauses written in UNUSED TYPEDEF templates that conform, so
      *> the template screen added for PB2071 must keep them clean. ISO 13.18.44.3 SR14 (cite.py OK) bars a data-name-2
      *> that is "a strongly-typed group item, or an item subordinate to a strongly-typed group item", and ISO 8.5.3.1
      *> (cite.py OK) makes a group strongly typed when it "is described with a TYPE clause that references a type
      *> declaration specifying the STRONG phrase". A template's level-1 entry carries TYPEDEF, not TYPE, so UX, X and
      *> the group X2 are subordinate to no strongly-typed group item in their own templates (ISO 13.18.58.4 GR2: a type
      *> declaration has no storage). The weak template's REDEFINES obeys every rule of ISO 13.18.44.3 as written. A TYPE
      *> subject of the STRONG templates would be refused at the subject (negative pb1282-redefines-in-strong-typedef).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W37BPB2071TPLOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U IS TYPEDEF STRONG.
          05 UX PIC X(4).
          05 UY REDEFINES UX PIC X(4).
       01 U2 IS TYPEDEF STRONG.
          05 X PIC X(4).
          05 H REDEFINES X.
             10 HA PIC X(4).
       01 U3 IS TYPEDEF STRONG.
          05 X2.
             10 XA PIC X(4).
          05 H2 REDEFINES X2 PIC X(4).
       01 W IS TYPEDEF.
          05 WX PIC X(4).
          05 WY REDEFINES WX PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           GOBACK.
END PROGRAM W37BPB2071TPLOK.
*>--- test
*> id: pb1280-redefines-aligned-over-mid-byte-bits
*> rules: [SR-13.18.44.3-15]
*> portable: unverified
*>---
      *> kb/Work PB1280 - SR15 - an ALIGNED bit subject (13.18.1.4 GR1: the first bit of a byte) over a bit item that begins at bit 3.
      *>   cite.py --check 13.18.44.3 "The description of the subject of the entry shall be such that its required alignment is the same as the alignment" -> OK
      *> COBOL2739 (redefines-entry-rule; SR8 is COBOL1539, SR10 COBOL1654). The positive twin is
      *> conformance/2002/pb1280_redefines_entry_rules_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1280N8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC 1(3) USAGE BIT.
          05 B PIC 1(5) USAGE BIT.
          05 C REDEFINES B PIC 1(5) USAGE BIT ALIGNED.
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb1280-redefines-character-over-mid-byte-bits
*> rules: [SR-13.18.44.3-15]
*> portable: unverified
*>---
      *> kb/Work PB1280 - SR15 - a character subject over a bit item that begins at bit 3 of its byte (8.5.1.6.3: the next bit position after a same-level bit item).
      *>   cite.py --check 13.18.44.3 "The description of the subject of the entry shall be such that its required alignment is the same as the alignment" -> OK
      *> COBOL2739 (redefines-entry-rule; SR8 is COBOL1539, SR10 COBOL1654). The positive twin is
      *> conformance/2002/pb1280_redefines_entry_rules_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1280N7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC 1(3) USAGE BIT.
          05 B PIC 1(8) USAGE BIT.
          05 C REDEFINES B PIC X.
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb177-redefines-dynamic-length-target
*> rules: [SR-13.18.44.3-17]
*> portable: unverified
*>---
      *> ISO 13.18.44.3 SR17, the DATA-NAME-2 arm of the same two-sided rule (kb/Work PB177 arm C). Here the
      *> redefined item is itself a DYNAMIC-LENGTH ELEMENTARY item, the second shape SR17 names. Two fixtures
      *> for two arms - the two-arm discipline applied to the fixture set, since a screen written for one side
      *> only is exactly this repo's most reproducible defect shape.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB177N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH.
       01 B REDEFINES D PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "X".
           STOP RUN.
*>--- test
*> id: pb2071-template-redefines-dynamic-length
*> rules: [SR-13.18.44.3-17]
*> portable: unverified
*>---
      *> kb/Work PB2071 - an UNUSED TYPEDEF template. ISO 13.18.44.3 SR17 (cite.py OK): "Neither data-name-2 nor the
      *> subject of the entry shall be a variable-length group or a dynamic-length elementary item." A is described with
      *> DYNAMIC LENGTH (2014 on). No TYPE clause references the template, which has no storage (ISO 13.18.58.4 GR2,
      *> cite.py OK), but a syntax rule binds the source as written (ISO 4.3), so the template is non-conforming. Before
      *> kb/Work PB2071 ResolveRedefines walked the storage forest only, so this compiled clean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W37BPB2071SR17.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U IS TYPEDEF.
          05 A PIC X DYNAMIC LENGTH.
          05 B REDEFINES A PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "R06".
           STOP RUN.
*>--- test
*> id: pb2071-template-redefines-outside-group
*> rules: [SR-13.18.44.3-2, SR-13.18.44.3-4]
*> portable: unverified
*>---
      *> kb/Work PB2071 - an UNUSED TYPEDEF template. ISO 13.18.44.3 SR2 and SR4 (cite.py OK): "The level-numbers of
      *> data-name-2 and the subject of the entry shall be identical", and "No entry having a level-number numerically
      *> lower than the level-number of data-name-2 may occur between" them. The level-10 B names the level-5 A across
      *> the group G. No TYPE clause references the template, which has no storage (ISO 13.18.58.4 GR2, cite.py OK), but
      *> a syntax rule binds the source as written (ISO 4.3), so the template is non-conforming. Before kb/Work PB2071
      *> ResolveRedefines walked the storage forest only, so this compiled clean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W37BPB2071SR2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U IS TYPEDEF.
          05 A PIC X(2).
          05 G.
             10 B REDEFINES A PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "R09".
           STOP RUN.
*>--- test
*> id: pb93-redefines-undefined-target
*> rules: [SR-13.18.44.3-4]
*> portable: unverified
*>---
      *> ISO 13.18.44.3 SR4/SR7/SR10 place REDEFINES data-name-2 among the entries PRECEDING the subject at the same
      *> level, and 8.4.2.1 requires every reference to identify a resource: a data-name-2 that names nothing is an
      *> error at every edition (it used to compile silently — kb/Work PB93).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB93N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X.
       01 CPY-B REDEFINES NOPE PIC 9(2).
       PROCEDURE DIVISION.
           MOVE 1 TO CPY-B.
           STOP RUN.
*>--- test
*> id: pb93-redefines-later-sibling
*> rules: [SR-13.18.44.3-4, SR-13.18.44.3-10]
*> portable: unverified
*>---
      *> ISO 13.18.44.3 SR10: "The entries giving the new descriptions of the storage area shall follow the entries
      *> defining the area of data-name-2" - a REDEFINES naming a LATER sibling is not a redefinition of a preceding
      *> area (it used to bind to the later entry silently — kb/Work PB93).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB93N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A REDEFINES B PIC X(2).
          05 B PIC X(2) VALUE "ab".
       PROCEDURE DIVISION.
           DISPLAY A.
           STOP RUN.
*>--- test
*> id: pb1281-redefines-odo-in-redefinition
*> rules: [SR-13.18.44.3-5]
*> portable: unverified
*>---
      *> kb/Work PB1281 (SR5's last sentence, the row's remaining unwitnessed arm) - ISO 13.18.44.3 SR5: "neither
      *> the original definition nor the redefinition shall include an occurs-depending table."
      *> cite.py: OK 13.18.44.3 5). Here the REDEFINITION (group B) includes the occurs-depending table B-T.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1020HPB1281ODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       01 G.
          05 A PIC X(6).
          05 B REDEFINES A.
             10 B-T PIC X OCCURS 1 TO 6 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
           DISPLAY A.
           STOP RUN.
