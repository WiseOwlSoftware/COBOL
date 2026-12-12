*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1281-redefines-subscripted
*> rules: [SR-13.18.44.3-5]
*> portable: unverified
*>---
      *> kb/Work PB1281 - ISO 13.18.44.3 SR5: "data-name-2 may be subordinate to an item whose data description
      *> entry contains an OCCURS clause. In this case, the reference to data-name-2 in the REDEFINES clause shall
      *> not be subscripted." cite.py: OK 13.18.44.3 5). Refused by the one data-name-n shape screen, quoting SR5
      *> (it used to fall to COBOL1654 "names no preceding entry" on the glued text A(1)).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1020HPB1281SUBS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 TIMES.
             10 A PIC X(4).
             10 B REDEFINES A (1) PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY B (1).
           STOP RUN.
*>--- test
*> id: pb177-redefines-target-occurs
*> rules: [SR-13.18.44.3-5]
*> portable: unverified
*>---
      *> ISO 13.18.44.3 SR5, SENTENCE 1: "The data description entry for data-name-2 shall not contain an OCCURS
      *> clause." SR5 has FOUR sentences and this repo read only the fourth ("Neither the original definition nor
      *> the redefinition shall include an occurs-depending table", which is COBOL0855's rule), concluded the
      *> whole rule was about something else, and shipped a comment saying the OCCURS-bearing data-name-2 case
      *> "NO syntax rule literally names". Sentence 1 names it outright. Measured before the screen: this program
      *> compiled CLEAN and ran, laying R over one occurrence's worth of storage.
      *> Sentence 2 - "However, data-name-2 may be subordinate to an item whose data description entry contains
      *> an OCCURS clause" - is the LIMIT of the screen: the test is on data-name-2's OWN entry, never an
      *> ancestor walk, or it would reject legal source.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB177N9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A.
          05 T PIC X(3) OCCURS 4.
          05 R REDEFINES T PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "X"
           STOP RUN.
*>--- test
*> id: pb2071-template-redefines-table
*> rules: [SR-13.18.44.3-5]
*> portable: unverified
*>---
      *> kb/Work PB2071 - an UNUSED TYPEDEF template. ISO 13.18.44.3 SR5 (cite.py OK): "The data description entry for
      *> data-name-2 shall not contain an OCCURS clause." A carries OCCURS 4. No TYPE clause references the template,
      *> which has no storage (ISO 13.18.58.4 GR2, cite.py OK), but a syntax rule binds the source as written (ISO 4.3),
      *> so the template is non-conforming. Before kb/Work PB2071 ResolveRedefines walked the storage forest only, so
      *> this compiled clean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W37BPB2071SR5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U IS TYPEDEF.
          05 A PIC X OCCURS 4.
          05 B REDEFINES A PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "P11".
           STOP RUN.
*>--- test
*> id: pb2071-template-redefines-typed-table
*> rules: [SR-13.18.44.3-5]
*> portable: unverified
*>---
      *> kb/Work PB2071 - an UNUSED TYPEDEF template. ISO 13.18.44.3 SR5 (cite.py OK): "The data description entry for
      *> data-name-2 shall not contain an OCCURS clause." G's own entry carries OCCURS 2 beside its TYPE clause. No TYPE
      *> clause references the template, which has no storage (ISO 13.18.58.4 GR2, cite.py OK), but a syntax rule binds
      *> the source as written (ISO 4.3), so the template is non-conforming. Before kb/Work PB2071 ResolveRedefines
      *> walked the storage forest only, so this compiled clean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W37BPB2071SR5T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T2 IS TYPEDEF.
          05 TA PIC X(2).
       01 U IS TYPEDEF.
          05 G TYPE T2 OCCURS 2.
          05 H REDEFINES G PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "R08".
           STOP RUN.
*>--- test
*> id: pb1281-redefines-qualified
*> rules: [SR-13.18.44.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1281 - ISO 13.18.44.3 SR6: "Data-name-2 shall not be qualified." cite.py: OK 13.18.44.3 6).
      *> The operand used to be resolved as its glued text AOFG, so this program compiled clean and B silently
      *> redefined the unrelated item AOFG (it printed WXYZ). Now the qualifier is refused by name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1020HPB1281QUAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X(4) VALUE "ABCD".
          05 AOFG PIC X(4) VALUE "WXYZ".
          05 B REDEFINES A OF G PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY B.
           STOP RUN.
*>--- test
*> id: pb2071-template-redefines-chain
*> rules: [SR-13.18.44.3-7]
*> portable: unverified
*>---
      *> kb/Work PB2071 - an UNUSED TYPEDEF template. ISO 13.18.44.3 SR7 (cite.py OK): "Multiple redefinitions of the
      *> same storage area shall each specify as data-name-2 the data-name of the entry that originally defined the
      *> area." C names B, itself a redefinition. No TYPE clause references the template, which has no storage (ISO
      *> 13.18.58.4 GR2, cite.py OK), but a syntax rule binds the source as written (ISO 4.3), so the template is
      *> non-conforming. Before kb/Work PB2071 ResolveRedefines walked the storage forest only, so this compiled clean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W37BPB2071SR7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U IS TYPEDEF.
          05 A PIC X(2).
          05 B REDEFINES A PIC X(2).
          05 C REDEFINES B PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "R02".
           STOP RUN.
*>--- test
*> id: pb93-redefines-of-redefinition
*> rules: [SR-13.18.44.3-7]
*> portable: unverified
*>---
      *> ISO 13.18.44.3 SR7: "Multiple redefinitions of the same storage area shall each specify as data-name-2 the
      *> data-name of the entry that originally defined the area" - C REDEFINES B, where B is itself a redefinition
      *> of A, is a chain ISO forbids (error strict; the anchor-chased chain is a --permissive leniency). kb/Work PB93.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB93N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC X(2) VALUE "ab".
          05 B REDEFINES A PIC X(2).
          05 C REDEFINES B PIC X(2).
       PROCEDURE DIVISION.
           DISPLAY C.
           STOP RUN.
*>--- test
*> id: pb2071-template-redefines-unresolved
*> rules: [SR-13.18.44.3-7, SR-13.18.44.3-10]
*> portable: unverified
*>---
      *> kb/Work PB2071 - an UNUSED TYPEDEF template. ISO 13.18.44.3 SR7 and SR10 (cite.py OK): data-name-2 is "the
      *> data-name of the entry that originally defined the area", and the redefining entries "shall follow the entries
      *> defining the area of data-name-2". NOSUCH names no preceding entry of the template. No TYPE clause references
      *> the template, which has no storage (ISO 13.18.58.4 GR2, cite.py OK), but a syntax rule binds the source as
      *> written (ISO 4.3), so the template is non-conforming. Before kb/Work PB2071 ResolveRedefines walked the storage
      *> forest only, so this compiled clean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W37BPB2071SR10.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U IS TYPEDEF.
          05 A PIC X(2).
          05 B REDEFINES NOSUCH PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "R01".
           STOP RUN.
*>--- test
*> id: pb1280-redefines-bits-larger
*> rules: [SR-13.18.44.3-8]
*> portable: unverified
*>---
      *> kb/Work PB1280 - SR8 - the area is measured in BITS (13.18.44.4 GR1): 8 bits over 4, inside one byte.
      *>   cite.py --check 13.18.44.3 "The storage area required for the subject of the entry shall not be larger than the storage area required" -> OK
      *> COBOL2739 (redefines-entry-rule; SR8 is COBOL1539, SR10 COBOL1654). The positive twin is
      *> conformance/2002/pb1280_redefines_entry_rules_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1280N5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC 1(4) USAGE BIT.
          05 B REDEFINES A PIC 1(8) USAGE BIT.
          05 C PIC X.
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb2071-template-redefines-larger
*> rules: [SR-13.18.44.3-8]
*> portable: unverified
*>---
      *> kb/Work PB2071 - an UNUSED TYPEDEF template. ISO 13.18.44.3 SR8 (cite.py OK): "The storage area required for the
      *> subject of the entry shall not be larger than the storage area required for the data item referenced by
      *> data-name-2", unless data-name-2 is level 1 without EXTERNAL. B (4 characters) redefines the 2-character level-5
      *> A. No TYPE clause references the template, which has no storage (ISO 13.18.58.4 GR2, cite.py OK), but a syntax
      *> rule binds the source as written (ISO 4.3), so the template is non-conforming. Before kb/Work PB2071
      *> ResolveRedefines walked the storage forest only, so this compiled clean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W37BPB2071SR8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U IS TYPEDEF.
          05 A PIC X(2).
          05 B REDEFINES A PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "P12".
           STOP RUN.
