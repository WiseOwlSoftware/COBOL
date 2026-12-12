*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1309_working_storage_four_entry_kinds
*> rules: [FMT-13.5.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1309 - ISO 13.5.2 general format: WORKING-STORAGE SECTION. [ { 77-level-description-entry |
      *> constant-entry | record-description-entry | type-declaration-entry } ... ] - any number, in any order.
      *> cite.py: OK 13.5.2 (General format) "type-declaration-entry". The constant and type-declaration entries
      *> are COBOL-2002 (13.10, 13.18.58), so 2002 is the introducing edition of the four-kind format. The
      *> leading-entry half (a section whose first entry is not level 1 or 77 is none of the four kinds, 13.11.1)
      *> is pinned by negative/pb1246-section-first-entry-not-level-1 (COBOL2771).
      *> Expected: A=007 (PIC 9(3) VALUE 7), K=42, the record typed by the TYPEDEF carries the type's VALUE "AB",
      *> B=WXY, and the alphanumeric constant KS=HI; the BYTE-LENGTH OF constant form is accepted here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1020HPB1309WS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77 A PIC 9(3) VALUE 7.
       01 K CONSTANT AS 42.
       01 T-REC TYPEDEF.
          05 T-X PIC X(2) VALUE "AB".
       01 R TYPE T-REC.
       77 B PIC X(3) VALUE "WXY".
       01 KB CONSTANT AS BYTE-LENGTH OF B.
       01 KS CONSTANT AS "HI".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY A " " K " " T-X OF R " " B " " KS.
           GOBACK.
END PROGRAM W1020HPB1309WS.
*>--- test
*> id: recursive_ws
*> rules: [GR-13.5.4-1, GR-14.9.5.4-1, GR-14.9.5.4-3, GR-14.9.5.4-6, FMT-11.10.2, FMT-14.9.5.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 8.6.6 (:8819 a recursive program's internal data is initialized per 14.6.2; :8821
      *> functions are ALWAYS recursive) + 13.5.4 GR1 (the WS of a non-initial program or a function
      *> is STATIC data) + 14.6.2.3.3 (static data is in LAST-USED state: ONE copy shared across all
      *> concurrent and successive activations) + 13.6.4 GR1 / 14.6.2.3.2 (LOCAL-STORAGE is AUTOMATIC
      *> data: a fresh copy in INITIAL state on EVERY activation) + 14.9.5 GR3 (after CANCEL the next
      *> activation finds the initial state - including the static WS).
      *> Depth-3 self-recursion: WS-CTR accumulates ACROSS activations (D1 shows WS=03; the outer
      *> depths still see 03 after return - one shared copy), while LS-V re-initializes AT EACH DEPTH
      *> (D3/D2/D1 show 5+depth, never an accumulated value) and each activation KEEPS ITS OWN LS copy
      *> across the nested call (R-lines). CANCEL then re-calls: WS back to initial (D1 WS=01).
      *> The UDF twin: FCTR-P10RW's WS call-counter accumulates across three invocations (1, 2, 13).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FCTR-P10RW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CNT PIC 9(4) VALUE 0.
       LINKAGE SECTION.
       01 L-A PIC 9(2).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-A RETURNING L-R.
       P.
           ADD 1 TO WS-CNT.
           COMPUTE L-R = WS-CNT + L-A.
           GOBACK.
       END FUNCTION FCTR-P10RW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWMAIN-P10RW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FCTR-P10RW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC 9(1).
       01 WS-F PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 3 TO WS-D.
           CALL "RWREC-P10RW" USING WS-D.
           CANCEL "RWREC-P10RW".
           MOVE 1 TO WS-D.
           CALL "RWREC-P10RW" USING WS-D.
           COMPUTE WS-F = FUNCTION FCTR-P10RW(0).
           DISPLAY "U1=" WS-F.
           COMPUTE WS-F = FUNCTION FCTR-P10RW(0).
           DISPLAY "U2=" WS-F.
           COMPUTE WS-F = FUNCTION FCTR-P10RW(10).
           DISPLAY "U3=" WS-F.
           GOBACK.
       END PROGRAM RWMAIN-P10RW.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWREC-P10RW RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CTR PIC 9(2) VALUE 0.
       LOCAL-STORAGE SECTION.
       01 LS-V PIC 9(2) VALUE 5.
       01 LS-N PIC 9(1).
       LINKAGE SECTION.
       01 L-D PIC 9(1).
       PROCEDURE DIVISION USING L-D.
       P.
           ADD 1 TO WS-CTR.
           ADD L-D TO LS-V.
           DISPLAY "D" L-D " WS=" WS-CTR " LS=" LS-V.
           IF L-D > 1
               COMPUTE LS-N = L-D - 1
               CALL "RWREC-P10RW" USING LS-N
           END-IF.
           DISPLAY "R" L-D " WS=" WS-CTR " LS=" LS-V.
           GOBACK.
       END PROGRAM RWREC-P10RW.

*>--- test
*> id: pb1308-method-working-storage-every-edition
*> rules: [SR-13.5.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1308, decision R62 - a METHOD's WORKING-STORAGE SECTION is illegal at EVERY edition.
      *> ISO §2023:13.5.3 SR1 (cite.py --check 13.5.3 "only in a factory definition or an instance definition, but not
      *> in a method definition" -> OK 13.5.3 1)): "Within a class definition, the working-storage section may be
      *> specified only in a factory definition or an instance definition, but not in a method definition."
      *> Annex E.2 lists no 2023 removal of it (it does list EXIT METHOD's), and the vendor documentation that
      *> follows the 2002 OO model states the same sentence, so the ban is original text, not a 2023 window: this
      *> program is refused at 2002 and 2014 exactly as at 2023 (COBOL1519, the method-placement class the
      *> FILE / REPORT / SCREEN sections of a method already draw). The method's storage is LOCAL-STORAGE and
      *> LINKAGE; data shared across activations lives in the factory or instance definition - see the positive
      *> golden 2002/pb1308_method_storage_is_local_or_object.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1308N1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1308NC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 USAGE OBJECT REFERENCE PB1308NC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1308NC "NEW" RETURNING T1.
           INVOKE T1 "TICK".
           INVOKE T1 "TICK".
           STOP RUN.
       END PROGRAM PB1308N1.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1308NC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TICK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CTR PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           ADD 1 TO WS-CTR.
           DISPLAY "CTR=" WS-CTR.
       END METHOD TICK.
       END OBJECT.
       END CLASS PB1308NC.
*>--- test
*> id: pb1308_method_storage_is_local_or_object
*> rules: [SR-13.5.3-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1308, decision R62 - what a method DOES have, now that its WORKING-STORAGE is illegal at every edition.
      *> ISO §2023:13.5.3 SR1: the working-storage section "may be specified only in a factory definition or an instance
      *> definition, but not in a method definition" (negative: pb1308-method-working-storage-every-edition).
      *> A method's own storage is LOCAL-STORAGE (ISO §2023:8.6.4: "allocated and set to initial state each time the
      *> runtime element containing them is activated") and LINKAGE; state that persists across activations lives in
      *> the instance definition's working-storage (object data, one copy per instance).
      *> Derivation (two instances A and B, TICK invoked A, A, B):
      *>   OBJ = object data, one copy per instance, persistent across activations -> A: 1, 2   B: 1
      *>   LOC = local-storage, initial state on EVERY activation                  -> always 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1308P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1308PC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE PB1308PC.
       01 B USAGE OBJECT REFERENCE PB1308PC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1308PC "NEW" RETURNING A.
           INVOKE PB1308PC "NEW" RETURNING B.
           INVOKE A "TICK".
           INVOKE A "TICK".
           INVOKE B "TICK".
           GOBACK.
       END PROGRAM PB1308P1.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1308PC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ-CTR PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. TICK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 LOC-CTR PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           ADD 1 TO OBJ-CTR.
           ADD 1 TO LOC-CTR.
           DISPLAY "OBJ=" OBJ-CTR " LOC=" LOC-CTR.
       END METHOD TICK.
       END OBJECT.
       END CLASS PB1308PC.
