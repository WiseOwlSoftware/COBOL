*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb354-start-occurs-operand-indexed
*> rules: [SR-14.9.41.3-4]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.41.3 SR4 - "Data-name-1 or record-key-name-1 shall not be subject to any OCCURS
*> clauses." The indexed arm used to reject this only as a SIDE EFFECT of the offset walk bailing out
*> on an OCCURS ancestor, and it reported SR6's message - a sentence that is FALSE of IX-ELEM (1),
*> which DOES begin at the record key's leftmost character position and IS shorter than it. SR4 now
*> has its own named check ahead of the position walk, so the reported reason is the real one.
*> kb/Work PB5883: the SUBSCRIPT is now refused first, by the one shape screen every KEY phrase asks
*> (COBOL2024); its message quotes 14.9.41.3 SR4 at 2023, 14.9.37.2 SR4 at 2014, IX.4.7.3 SR2 at 1985.
IDENTIFICATION DIVISION.
PROGRAM-ID. P354OCIX.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "p354ocix.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS IX-KEY.
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KEY.
      10 IX-ELEM PIC X(3) OCCURS 2 TIMES.
   05 IX-DATA PIC X(10).
PROCEDURE DIVISION.
MAIN.
    START IXF KEY IS = IX-ELEM (1) END-START
    STOP RUN.
*>--- test
*> id: pb354-start-occurs-operand-relative
*> rules: [SR-14.9.41.3-4]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.41.3 SR4 on the RELATIVE arm - the arm that had NO OCCURS test at all. The
*> relative screen compared the operand's DataItem to the RELATIVE KEY item by reference, which is
*> TRUE for a subscripted reference to that same item, and it never called the offset walk that gave
*> the indexed arm its accidental rejection. One rule, two arms, one of them silent.
*> kb/Work PB5883: the SUBSCRIPT is now refused first, by the one shape screen every KEY phrase asks
*> (COBOL2024); its message quotes 14.9.41.3 SR4 at 2023, 14.9.37.2 SR4 at 2014, VIII.4.7.3 SR2 at 1985.
IDENTIFICATION DIVISION.
PROGRAM-ID. P354OCRL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RLF ASSIGN TO "p354ocrl.dat"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC
        RELATIVE KEY IS WS-RK.
DATA DIVISION.
FILE SECTION.
FD RLF.
01 RL-REC PIC X(8).
WORKING-STORAGE SECTION.
01 WS-RKT.
   05 WS-RK PIC 9(4) OCCURS 3 TIMES.
PROCEDURE DIVISION.
MAIN.
    START RLF KEY IS = WS-RK (2) END-START
    STOP RUN.
*>--- test
*> id: pb602-start-key-refmod-slice
*> rules: [SR-14.9.41.3-4, SR-8.4.3.3.3-5]
*> portable: unverified
*>---
      *> kb/Work PB602 - ISO 14.9.41.3 SR5: "For relative files, data-name-1, if specified, shall be the data
      *> item specified in the RELATIVE KEY clause in the associated file control entry." "Shall BE the data
      *> item" is an IDENTITY over data items, and ISO 8.4.3.3.4 GR5 makes a reference-modified operand a
      *> different one: "Reference modification creates a unique data item that is a subset of the data item
      *> referenced by identifier-1."
      *> It compiled clean while the screen asked the place for the item whose ATTRIBUTES and STORAGE it reads -
      *> which for a slice is still WS-RK - and positioned the file on the relative record number the key's first
      *> two characters spell, where ISO 12.4.5.13.4 GR1 makes 1 the first legal relative record number. A silent
      *> wrong answer at every edition.
      *> The positive control is conformance-suite/cases/14.9.41-START/pb602_start_key_identity.cob.
      *> kb/Work PB5883: the reference-modifier is now refused first, by the one shape screen every KEY
      *> phrase asks (COBOL2024): "where data-name-n is used in a general format or syntax rule, then
      *> reference-modification is not permitted" (ISO 8.4.3.3.3 NOTE).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB602NEGSLICE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "pb602ns.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-RK.
       DATA DIVISION.
       FILE SECTION.
       FD RLF.
       01 RL-REC PIC X(2).
       WORKING-STORAGE SECTION.
       01 WS-RK PIC 9(4).
       PROCEDURE DIVISION.
           OPEN INPUT RLF
           START RLF KEY IS = WS-RK(1:2)
               INVALID KEY CONTINUE
           END-START
           CLOSE RLF
           STOP RUN.
*>--- test
*> id: pb602-start-key-renames-alias
*> rules: [SR-14.9.41.3-5]
*> portable: unverified
*>---
      *> kb/Work PB602 - ISO 14.9.41.3 SR5's identity again, through the OTHER reference form that shares one
      *> item's storage while being another item: a non-THROUGH level-66 alias. ISO 13.18.45.4 GR1 - "When the
      *> THROUGH phrase is not specified, all of the data attributes of data-name-2 become the data attributes of
      *> data-name-1 and the storage area occupied by data-name-2 becomes the storage area occupied by
      *> data-name-1" - shares the attributes and the storage, NOT the name: RK-ALIAS is a data item of its own,
      *> and it is not the item the RELATIVE KEY clause specifies.
      *> The THROUGH form was already refused here, because it composes a place of its own; the non-THROUGH form
      *> forwarded to the renamed item's place outright and became indistinguishable from writing WS-RK. Two
      *> spellings of one rule, one arm implemented (feedback_two_arm_dispatch).
      *> The positive control - where the same alias is a legal MOVE and ADD receiver - is
      *> conformance-suite/cases/14.9.41-START/pb602_start_key_identity.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB602NEGALIAS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "pb602na.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-RK.
       DATA DIVISION.
       FILE SECTION.
       FD RLF.
       01 RL-REC PIC X(2).
       WORKING-STORAGE SECTION.
       01 WS-KEYS.
          05 WS-RK  PIC 9(4).
          05 WS-PAD PIC X(2).
       66 RK-ALIAS RENAMES WS-RK.
       PROCEDURE DIVISION.
           OPEN INPUT RLF
           START RLF KEY IS = RK-ALIAS
               INVALID KEY CONTINUE
           END-START
           CLOSE RLF
           STOP RUN.
*>--- test
*> id: pb352-start-length-non-indexed
*> rules: [SR-14.9.41.3-8]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.41.3 SR8 - "If the LENGTH phrase is specified, file-name-1 shall reference a file
*> with indexed organization." Two spellings of the same violation, and until kb/Work PB352 only ONE of
*> them was reachable: the relative arm reported SR8, while on a SEQUENTIAL file the check sat behind an
*> early return, so `START SQF KEY IS = SQ-REC WITH LENGTH 2` violated SR8 AND SR2 and reported NEITHER.
*> The organization-independent syntax rules are now screened before either arm bails, so this program
*> draws SR8 for both files (and SR2 for the sequential one, which is the point: every rule a statement
*> violates gets reported).
IDENTIFICATION DIVISION.
PROGRAM-ID. P352LEN8.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SQF ASSIGN TO "p352len8s.dat"
        ORGANIZATION IS SEQUENTIAL
        ACCESS MODE IS SEQUENTIAL.
    SELECT RLF ASSIGN TO "p352len8r.dat"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC
        RELATIVE KEY IS WS-RK.
DATA DIVISION.
FILE SECTION.
FD SQF.
01 SQ-REC PIC X(5).
FD RLF.
01 RL-REC PIC X(8).
WORKING-STORAGE SECTION.
01 WS-RK PIC 9(4).
PROCEDURE DIVISION.
MAIN.
    START SQF KEY IS = SQ-REC WITH LENGTH 2 END-START
    START RLF KEY IS = WS-RK WITH LENGTH 2 END-START
    STOP RUN.
