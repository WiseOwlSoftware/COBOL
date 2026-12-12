*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: constant-record-below-2014
*> rules: [FMT-13.18.15.2]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.15 (cite.py --check 13.18.15 "CONSTANT RECORD clause" -> OK) and Annex E.2 item 10
*> (cite.py --check E.2 "where previously external items could not be strongly typed" -> OK: the 2014 standard already
*> carried the clause). The CONSTANT RECORD clause is a COBOL-2014 introduction (kb/Work PB3600, PB296; VCR row 7.48): the
*> post-ballot 2002 text (J4, 2001-12-04) has no such clause and the 2009 committee draft first has it at clause
*> 13.18.15. So the program below is refused at 85 and at 2002 with COBOL0900 and accepted from 2014 (the positive twin
*> is 13.18.15-CONSTANT-RECORD/constant_record, accepted at 2014 and 2023). Each leg can fail by being accepted at either
*> edition: the version-conformance pass is the only thing that stops it.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGKC02.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CFG CONSTANT RECORD.
   05 CFG-TAG PIC X(4) VALUE "COBL".
PROCEDURE DIVISION.
MAIN.
    DISPLAY CFG-TAG.
    STOP RUN.
*>--- test
*> id: pb1233_constant_record_initialize_content
*> rules: [GR-13.18.15.4-1]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 13.18.15.4 GR1 (kb/Work PB1233): the content of a record described with the CONSTANT
      *> RECORD clause is as though the clause had been omitted and the record had been the subject of
      *> INITIALIZE ... WITH FILLER ALL TO VALUE THEN TO DEFAULT. By 14.9.20.4 GR5 c) 1. b a leaf takes its VALUE
      *> only when its OWN entry carries a data-item VALUE clause (a group-level VALUE is no sender, GR6), and by
      *> GR6 c) every other leaf receives its category's figurative constant by MOVE - ZEROES for a numeric-edited
      *> item, SPACES for an alphanumeric one, FILLER included (the FILLER phrase).
      *> WHY EACH LINE CAN FAIL (an initial-state seed leaves the numeric-edited items blank):
      *>   E1=   [  0.00]  ZZ9.99 <- ZEROES, edited; the ordinary initial state of a VALUE-less item is spaces.
      *>   C1=   [000]     a binary item <- ZEROES.
      *>   V1=   [OK]      its own VALUE clause applies.
      *>   GV=   [    ]    GA and GB have no VALUE of their own: the group VALUE "WXYZ" is no INITIALIZE sender.
      *>   T=    [  0  0]  every occurrence of a table element is a receiving operand, ZZ9 <- ZEROES.
      *>   EV=   [  7]     a VALUE-bearing numeric-edited leaf keeps its own VALUE (the edited form as written,
      *>                   13.18.63.3 SR7).
      *>   CRG=  the whole record as one alphanumeric group: 5 spaces (A1, FILLER), the edited zero, "OK".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1233CRPOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CR CONSTANT RECORD.
           05 A1 PIC X(3).
           05 FILLER PIC X(2).
           05 E1 PIC ZZ9.99.
           05 C1 PIC 9(3) COMP.
           05 V1 PIC X(2) VALUE "OK".
           05 GV VALUE "WXYZ".
               10 GA PIC XX.
               10 GB PIC XX.
           05 T PIC ZZ9 OCCURS 2.
           05 EV PIC ZZ9 VALUE "  7".
       01 CRG CONSTANT RECORD.
           05 G-A1 PIC X(3).
           05 FILLER PIC X(2).
           05 G-E1 PIC ZZ9.99.
           05 G-V1 PIC X(2) VALUE "OK".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "E1=[" E1 "]"
           DISPLAY "C1=[" C1 "]"
           DISPLAY "V1=[" V1 "]"
           DISPLAY "GV=[" GV "]"
           DISPLAY "T=[" T(1) T(2) "]"
           DISPLAY "EV=[" EV "]"
           DISPLAY "CRG=[" CRG "]"
           GOBACK.
END PROGRAM PB1233CRPOS.
*>--- test
*> id: pb1233_constant_record_options_initialize
*> rules: [GR-13.18.15.4-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 13.18.15.4 GR1 + 14.9.20.4 GR5/GR6 (kb/Work PB1233), under an OPTIONS INITIALIZE fill.
      *> OPTIONS INITIALIZE (11.9.10.4 GR5) lays a background over the initial state of working-storage, and
      *> 11.9.10.4 GR7's exception admits a CONSTANT RECORD to that initial state - but its CONTENT is that of an
      *> INITIALIZE (13.18.15.4 GR1), and an INITIALIZE sends each VALUE-less leaf its category's figurative
      *> constant (14.9.20.4 GR6 c): the fill must not reach it. An ordinary record in the same program is
      *> filled, so the fill is genuinely in force. Every storage lane of a record seeds the same content: the
      *> record-struct field (CR), a REDEFINES window over it (RV), a second record (CP) and an EXTERNAL one
      *> (CT, the run-unit cell). (This golden used to take ADDRESS OF CP, to reach the shared-cell lane; 8.4.3.11.3
      *> SR3 -- "Identifier-1 shall not reference a data item that is described with the CONSTANT RECORD clause" --
      *> forbids that operand, so a constant record never lives on an address-taken cell: kb/Work PB1407.)
      *> WHY EACH LINE CAN FAIL:
      *>   CR=   [     0.00  0  0]  A1 is SPACES (not Z), E1 and both K occurrences the edited zero (not Z).
      *>   RV=   [  0.00]          the REDEFINES window reads the same edited zero.
      *>   CP=   [    0]           the second record: PA spaces, PE the edited zero.
      *>   P=    [ZZZZ]            the ordinary item IS filled with X"5A".
      *>   EXT=  [  0]             the EXTERNAL constant's shared cell seeds the edited zero (not Z).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1233CROPT.
       OPTIONS.
           INITIALIZE WORKING-STORAGE SECTION TO X"5A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CR CONSTANT RECORD.
           05 A1 PIC X(3).
           05 E1 PIC ZZ9.99.
           05 RV REDEFINES E1 PIC X(6).
           05 K PIC ZZ9 OCCURS 2.
       01 CP CONSTANT RECORD.
           05 PA PIC X(2).
           05 PE PIC ZZ9.
       01 P PIC X(4).
       01 CTT TYPEDEF STRONG IS EXTERNAL.
           05 CT-E PIC ZZ9.
       01 CT IS EXTERNAL CONSTANT RECORD TYPE CTT.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "CR=[" CR "]"
           DISPLAY "RV=[" RV "]"
           DISPLAY "CP=[" CP "]"
           DISPLAY "P=[" P "]"
           DISPLAY "EXT=[" CT-E IN CT "]"
           GOBACK.
END PROGRAM PB1233CROPT.
*>--- test
*> id: pb881-inspect-replacing-constant-record
*> rules: [SR-13.18.15.3-2]
*> portable: unverified
*>---
*> kb/Work PB881 — ISO 13.18.15.3 SR2: "Neither the data item described by the subject of the entry nor any
*> data item subordinate to the subject of the entry shall be specified as a receiving data item." INSPECT's
*> identifier-1 is a receiving data item whenever REPLACING or CONVERTING stores into it (14.9.22.3 SR8 makes it
*> a SENDING operand only in Format 1, TALLYING alone). Before PB881 INSPECT resolved identifier-1 with the
*> plain reference resolver, so the constant was REWRITTEN at run time with no diagnostic while the identical
*> MOVE drew COBOL1548. Both statements below are refused; the CONSTANT RECORD clause is COBOL-2014, so 85
*> and 2002 are not reject editions for THIS rule (below 2014 the clause itself is refused, a different rule).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB881NIR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CA CONSTANT RECORD PIC X(5) VALUE "aaaaa".
       PROCEDURE DIVISION.
       MAIN.
           INSPECT CA REPLACING ALL "a" BY "b"
           INSPECT CA CONVERTING "a" TO "z"
           STOP RUN.
*>--- test
*> id: pb881-move-corresponding-constant-record
*> rules: [SR-13.18.15.3-2]
*> portable: unverified
*>---
*> kb/Work PB881 — ISO 13.18.15.3 SR2 over MOVE CORRESPONDING: identifier-2 is the receiving group, and every
*> subordinate item paired with it is stored into, so a CONSTANT RECORD shall not be it. The CORRESPONDING
*> binder resolved the receiving group with the plain reference resolver and rewrote the constant's members.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB881NMC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S.
          05 F1 PIC X(3) VALUE "new".
       01 CG CONSTANT RECORD.
          05 F1 PIC X(3) VALUE "old".
       PROCEDURE DIVISION.
       MAIN.
           MOVE CORRESPONDING S TO CG
           STOP RUN.
*>--- test
*> id: pb881-read-into-constant-record
*> rules: [SR-13.18.15.3-2]
*> portable: unverified
*>---
*> kb/Work PB881 — ISO 13.18.15.3 SR2 over READ ... INTO: 14.9.30.4 GR4 b) makes the INTO phrase an implicit
*> MOVE whose receiving operand is identifier-1, so identifier-1 is a receiving data item and a CONSTANT RECORD
*> shall not be one. The READ INTO arm (and RETURN INTO beside it) resolved the receiver with the plain
*> reference resolver and overwrote the constant with the record read.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB881NRI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb881nri.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR PIC X(5).
       WORKING-STORAGE SECTION.
       01 CA CONSTANT RECORD PIC X(5) VALUE "aaaaa".
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT F
           READ F INTO CA AT END CONTINUE END-READ
           CLOSE F
           STOP RUN.
*>--- test
*> id: pb881-search-varying-constant-record
*> rules: [SR-13.18.15.3-2]
*> portable: unverified
*>---
*> kb/Work PB881 — ISO 13.18.15.3 SR2 over SEARCH VARYING: 14.9.37.4 GR1 — "any data item referenced by
*> identifier-2 ... is modified by the execution of the SEARCH statement" — so identifier-2 is a receiving data
*> item and a CONSTANT RECORD shall not be it. The
*> SEARCH binder resolved it with the plain reference resolver.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB881NSV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 3 INDEXED BY IX.
       01 CK CONSTANT RECORD PIC 9(2) VALUE 7.
       PROCEDURE DIVISION.
       MAIN.
           SET IX TO 1
           SEARCH E VARYING CK AT END CONTINUE
             WHEN E(IX) = "c" CONTINUE
           END-SEARCH
           STOP RUN.
*>--- test
*> id: pb416-initialize-target-constant-record
*> rules: [SR-13.18.15.3-2, SR-14.9.20.3-7]
*> portable: unverified
*>---
*> kb/Work PB416 — ISO 14.9.20.3 SR7: "The data item referenced by identifier-1 is the receiving operand."
*> That is not a designation, it is a CONSEQUENCE: identifier-1 is thereby subject to every receiving-operand
*> prohibition the standard states, and 13.18.15.3 SR2 is one — "Neither the data item described by the
*> subject of the entry nor any data item subordinate to the subject of the entry shall be specified as a
*> receiving data item."
*> The CONSTANT RECORD clause is COBOL-2014 (13.18.15; VCR row 7.48), so 85 and 2002 are not reject editions for this
*> program — below 2014 it is refused for the clause itself (COBOL0900), which is a different rule.
*> Before PB416, INITIALIZE resolved identifier-1 with the plain reference resolver instead of the ONE
*> receiving chokepoint, so COBOL1548 — the diagnostic the MOVE form of the same store already got — never
*> fired and the structured constant was DESTROYED at run time, silently. identifier-1 now resolves through
*> ExpressionBinder.ResolveReceiving, which is a funnel rather than a check: the CAPACITY register, a
*> constant-name, LINE-COUNTER and PAGE-COUNTER are refused by the same routing, and so is the next
*> receiving-operand prohibition added there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB416NCR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CR CONSTANT RECORD.
          05 CN PIC 9(4) VALUE 7.
          05 CA PIC X(5) VALUE "abcde".
       PROCEDURE DIVISION.
       MAIN.
           INITIALIZE CR.
           STOP RUN.
*>--- test
*> id: pb881_constant_record_sending_roles
*> rules: [SR-13.18.15.3-2, SR-14.9.22.3-8]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB881 — the POSITIVE half of ISO 13.18.15.3 SR2: the rule bars a CONSTANT RECORD only as a
      *> RECEIVING data item, so every SENDING use stays legal. The fix routes each verb's operand by its ROLE,
      *> and this program pins the roles that must NOT be refused:
      *>   * INSPECT TALLYING alone — 14.9.22.3 SR8: "Identifier-1 is a sending operand." (Format 1)
      *>     "aabaa" holds four "a" (14.9.22.4 GR12 a), and the constant is unchanged.
      *>   * MOVE CORRESPONDING with the constant as identifier-1 (the SENDING group): F1 OF S gets "old".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB881POS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CA CONSTANT RECORD PIC X(5) VALUE "aabaa".
       01 CG CONSTANT RECORD.
          05 F1 PIC X(3) VALUE "old".
       01 S.
          05 F1 PIC X(3) VALUE "new".
       01 CN PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           INSPECT CA TALLYING CN FOR ALL "a"
           DISPLAY "CN=" CN " CA=[" CA "]"
           MOVE CORRESPONDING CG TO S
           DISPLAY "F1=[" F1 OF S "] CG=[" F1 OF CG "]"
           GOBACK.
END PROGRAM PB881POS.
