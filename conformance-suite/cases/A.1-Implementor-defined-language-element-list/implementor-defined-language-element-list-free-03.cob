*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1537_figurative_literal_clauses
*> rules: [DOC-A.1-42, DOC-A.1-181]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB1537 - ISO 12.3.7.3 SR11 bars ONE kind of figurative constant from literal-4 and literal-9:
      *> "Literal-1, literal-2, literal-3, literal-4, literal-5, literal-6, and literal-9 shall specify neither a
      *> symbolic-character figurative constant nor a zero-length literal" (cite.py --check 12.3.7.3 "Literal-1,
      *> literal-2, literal-3, literal-4, literal-5, literal-6, and literal-9 shall specify neither a symbolic-character
      *> figurative constant nor a zero-length literal"), and 8.3.3.6.3 SR1 admits every other figurative constant
      *> wherever "literal" appears in a format (cite.py --check 8.3.3.6.3 "A figurative constant may be used whenever
      *> 'literal' appears in a format"). SPACE and QUOTE are such constants, so `ORDER TABLE BADT IS SPACE` and
      *> `LOCALE XX IS QUOTE` are LEGAL source. The screen refused every figurative constant, quoting SR11.
      *> What the clause then names is the implementor's (12.3.7.4 GR17 for the table, GR5 for the locale: one
      *> character, the space / the quotation mark, which no table or locale of this processor answers to), so the
      *> outcome is the RUN-TIME one: 15.85.4 rule 2 sets EC-ORDER-NOT-SUPPORTED at the reference, and 14.9.39.4 GR24
      *> sets EC-LOCALE-MISSING at the SET - exactly what pb101_ec_order_not_supported and pb64t1_ec_locale_missing pin
      *> for a literal that names nothing. Each declarative resumes at the next statement, so the compiled program runs.
      *>   HANDLED #1 - STANDARD-COMPARE over the SPACE-named table raises; R keeps its VALUE (the MOVE never completed).
      *>   HANDLED #2 - SET LOCALE to the QUOTE-named locale raises.
       >>TURN EC-ORDER-NOT-SUPPORTED CHECKING ON
       >>TURN EC-LOCALE-MISSING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1537FIG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ORDER TABLE BADT IS SPACE
           LOCALE XX IS QUOTE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X VALUE "?".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ORDER-NOT-SUPPORTED
               EC-LOCALE-MISSING.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE FUNCTION STANDARD-COMPARE("a" "b" BADT) TO R.
           DISPLAY "R=[" R "]".
           SET LOCALE LC_COLLATE TO XX
           DISPLAY "AFTER".
           STOP RUN.
*>--- test
*> id: delete_file
*> rules: [DOC-A.1-51]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 14.9.10 (COBOL-2023) — DELETE FILE deletes the physical file. After deleting, OPEN INPUT of the
      *> same file reports "file not available" (I-O status 35).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELFILE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "df-conf.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE "HELLO" TO F-REC.
           WRITE F-REC.
           CLOSE F.
           DELETE FILE F.
           OPEN INPUT F.
           DISPLAY "ST=" WS-ST.
           GOBACK.
END PROGRAM DELFILE.
*>--- test
*> id: pb1053_dynamic_members_both_sides
*> rules: [DOC-A.1-63]
*> accept: [2014]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB1053 - a record whose dynamic-length members sit on
      *> BOTH sides of a fixed member (and side by side) round-trips
      *> through every organization that frames its records, and through
      *> the sort. The record is sent as its contiguous image (ISO
      *> 8.5.1.11.2), so "AA" "KEY" "CCCC" and "AAKEY" "CCC" "C" are the
      *> same characters; the frame carries each member's length beside
      *> the record (determination D-FRA (v), docs/CONFORMANCE.md section
      *> 3), and a READ / RETURN into the same description gives every
      *> member back the content it was written with (8.5.1.10.4: "the
      *> new value becomes the content of the item"). The keys below
      *> follow a dynamic member and precede another; the trailing FILLER
      *> keeps each key's furthest reach within the minimum record size
      *> (14.9.40.3 SR6 g; 12.4.5.12.3 SR4), and each key is found at the
      *> position the record's own member lengths give it (14.9.30.4 GR32;
      *> 14.9.40.4 GR8).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1053-BOTH-SIDES.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT QF ASSIGN TO "pb1053.seq"
               ORGANIZATION IS SEQUENTIAL.
           SELECT VF ASSIGN TO "pb1053.rel"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS VK.
           SELECT XF ASSIGN TO "pb1053.idx"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS XK.
           SELECT SF ASSIGN TO "pb1053.srt".
           SELECT UF ASSIGN TO "pb1053.use"
               ORGANIZATION IS SEQUENTIAL.
           SELECT GF ASSIGN TO "pb1053.giv"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD QF.
       01 QR.
          05 QA PIC X DYNAMIC LENGTH LIMIT 5.
          05 QK PIC X(3).
          05 QC PIC X DYNAMIC LENGTH LIMIT 5.
          05 QD PIC X DYNAMIC LENGTH LIMIT 5.
          05 FILLER PIC X(2).
       FD VF.
       01 VR.
          05 VA PIC X DYNAMIC LENGTH LIMIT 5.
          05 VKY PIC X(3).
          05 VC PIC X DYNAMIC LENGTH LIMIT 5.
       FD XF.
       01 XR.
          05 XA PIC X DYNAMIC LENGTH LIMIT 5.
          05 XK PIC X(2).
          05 XC PIC X DYNAMIC LENGTH LIMIT 5.
          05 FILLER PIC X(8).
       SD SF.
       01 SR.
          05 SA PIC X DYNAMIC LENGTH LIMIT 5.
          05 SK PIC 9(2).
          05 SC PIC X DYNAMIC LENGTH LIMIT 5.
          05 FILLER PIC X(10).
       FD UF.
       01 UR.
          05 UA PIC X DYNAMIC LENGTH LIMIT 5.
          05 UK PIC 9(2).
          05 UC PIC X DYNAMIC LENGTH LIMIT 5.
          05 FILLER PIC X(10).
       FD GF.
       01 GR.
          05 GA PIC X DYNAMIC LENGTH LIMIT 5.
          05 GK PIC 9(2).
          05 GC PIC X DYNAMIC LENGTH LIMIT 5.
          05 FILLER PIC X(10).
       WORKING-STORAGE SECTION.
       01 VK PIC 9(4).
       01 EOF-F PIC X VALUE "N".
       PROCEDURE DIVISION.
       P0.
      *> Record sequential: members on both sides of QK, and QC / QD
      *> side by side.
           OPEN OUTPUT QF.
           MOVE "AA" TO QA. MOVE "KEY" TO QK. MOVE "CCCC" TO QC.
           MOVE "D" TO QD.
           WRITE QR.
           MOVE "AAAAA" TO QA. MOVE "K2Y" TO QK. MOVE "C" TO QC.
           MOVE "DDD" TO QD.
           WRITE QR.
           CLOSE QF.
           OPEN I-O QF.
           READ QF.
           DISPLAY "SEQ1 [" QA "] [" QK "] [" QC "] [" QD "]".
      *> The same record length (14.9.35.4 GR16), another split.
           MOVE "B" TO QA. MOVE "CCCCC" TO QC. MOVE "D" TO QD.
           REWRITE QR.
           READ QF.
           DISPLAY "SEQ2 [" QA "] [" QK "] [" QC "] [" QD "]".
           CLOSE QF.
           OPEN INPUT QF.
           READ QF.
           DISPLAY "SEQ3 [" QA "] [" QK "] [" QC "] [" QD "]".
           CLOSE QF.
      *> Relative.
           OPEN OUTPUT VF.
           MOVE "A" TO VA. MOVE "R01" TO VKY. MOVE "CCCCC" TO VC.
           MOVE 1 TO VK. WRITE VR.
           MOVE "AAAA" TO VA. MOVE "R02" TO VKY. MOVE "CC" TO VC.
           MOVE 2 TO VK. WRITE VR.
           CLOSE VF.
           OPEN INPUT VF.
           MOVE 2 TO VK. READ VF.
           DISPLAY "REL2 [" VA "] [" VKY "] [" VC "]".
           MOVE 1 TO VK. READ VF.
           DISPLAY "REL1 [" VA "] [" VKY "] [" VC "]".
           CLOSE VF.
      *> Indexed: XK follows XA and precedes XC.
           OPEN OUTPUT XF.
           MOVE "A" TO XA. MOVE "20" TO XK. MOVE "CCCCC" TO XC.
           WRITE XR.
           MOVE "AAAAA" TO XA. MOVE "10" TO XK. MOVE "C" TO XC.
           WRITE XR.
           MOVE "AAA" TO XA. MOVE "30" TO XK. MOVE "Q" TO XC.
           WRITE XR.
           CLOSE XF.
           OPEN I-O XF.
           MOVE "N" TO EOF-F.
           PERFORM UNTIL EOF-F = "Y"
               READ XF NEXT AT END MOVE "Y" TO EOF-F
               NOT AT END DISPLAY "IX " XK " [" XA "] [" XC "]"
               END-READ
           END-PERFORM.
           MOVE "ZZZ" TO XA. MOVE "20" TO XK. MOVE "Y" TO XC.
           READ XF KEY IS XK INVALID KEY DISPLAY "NO 20"
               NOT INVALID KEY DISPLAY "KEY " XK " [" XA "] [" XC "]"
           END-READ.
           MOVE "QQ" TO XA. MOVE "QQQ" TO XC.
           REWRITE XR INVALID KEY DISPLAY "NO REWRITE 20".
           MOVE "Z" TO XA. MOVE "20" TO XK. MOVE "ZZZZZ" TO XC.
           READ XF KEY IS XK INVALID KEY DISPLAY "NO 20"
               NOT INVALID KEY DISPLAY "RW  " XK " [" XA "] [" XC "]"
           END-READ.
           MOVE "WWWW" TO XA. MOVE "10" TO XK. MOVE "W" TO XC.
           DELETE XF INVALID KEY DISPLAY "NO DELETE 10".
           MOVE "V" TO XA. MOVE "00" TO XK. MOVE "VVVVV" TO XC.
           START XF KEY IS > XK INVALID KEY DISPLAY "NO START".
           MOVE "N" TO EOF-F.
           PERFORM UNTIL EOF-F = "Y"
               READ XF NEXT AT END MOVE "Y" TO EOF-F
               NOT AT END DISPLAY "IX2 " XK " [" XA "] [" XC "]"
               END-READ
           END-PERFORM.
           CLOSE XF.
      *> The sort: RELEASE / RETURN, then USING / GIVING.
           SORT SF ASCENDING SK
               INPUT PROCEDURE IS P-IN
               OUTPUT PROCEDURE IS P-OUT.
           OPEN OUTPUT UF.
           MOVE "U" TO UA. MOVE 60 TO UK. MOVE "UUUUU" TO UC.
           WRITE UR.
           MOVE "UUUUU" TO UA. MOVE 50 TO UK. MOVE "U" TO UC.
           WRITE UR.
           CLOSE UF.
           SORT SF ASCENDING SK USING UF GIVING GF.
           OPEN INPUT GF.
           MOVE "N" TO EOF-F.
           PERFORM UNTIL EOF-F = "Y"
               READ GF AT END MOVE "Y" TO EOF-F
               NOT AT END DISPLAY "GIV " GK " [" GA "] [" GC "]"
               END-READ
           END-PERFORM.
           CLOSE GF.
           STOP RUN.
       P-IN.
           MOVE "S" TO SA. MOVE 40 TO SK. MOVE "SSSSS" TO SC.
           RELEASE SR.
           MOVE "SSSSS" TO SA. MOVE 30 TO SK. MOVE "S" TO SC.
           RELEASE SR.
       P-OUT.
           MOVE "N" TO EOF-F.
           PERFORM UNTIL EOF-F = "Y"
               RETURN SF AT END MOVE "Y" TO EOF-F
               NOT AT END DISPLAY "SRT " SK " [" SA "] [" SC "]"
               END-RETURN
           END-PERFORM.
*>--- test
*> id: pb3441_dynamic_national_member_record
*> rules: [DOC-A.1-63]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB3441 - a RECORD holding a DYNAMIC-LENGTH NATIONAL item round-trips through a sequential file, with its
      *> member lengths and with characters past ISO 8859-1, in both forms of the record (determinations D-FRA (v) and
      *> (vi), docs/CONFORMANCE.md section 3).
      *>
      *> ISO 1989:2023 8.5.1.11.2: a WRITE sends a variable-length record "as though it were in fact contiguous with its
      *> neighbors", and DOC-A.1-63 makes the record image of a national member its bytes - two a character position,
      *> UTF-16BE (13.18.60.4 GR8; D-N1) - so a character whose code point does not fit one byte (U+4E2D) is sent whole.
      *> Each member comes back at the length it was written with (8.5.1.10.4: "the new value becomes the content of the
      *> item"). In a file of FIXED-LENGTH records (13.18.43.4 GR6: Format 1 "is used to specify fixed-length records") each member is padded with
      *> SPACES to its maximum size and read back without them (D-FRA (vi); 14.9.51.4 GR21 drops a LINE SEQUENTIAL
      *> record's trailing spaces by the same reading), and the space of a NATIONAL member is the NATIONAL space, the pair
      *> 00 20: U+2020 - the pair 20 20 - is a character of the data, and is not padding.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE DETERMINATION - NOT FROM A RUN (QA and QC are national, a position is two
      *> bytes; NX"4E2D" is one position, NX"2020" one position, NX"006100620063" three):
      *>   Q1  QA U+4E2D (2 bytes) + QK "KEY" + QC U+2020 (2 bytes)        2 2 KEY, both members equal what was written
      *>   Q2  QA "abc" (6 bytes) + QK "K2 " + QC empty                    6 0 K2
      *>   F1  FA U+2020 (2) + FK "XY" + FC "Z" (1)                         2 XY 1, FA equal U+2020: the data is not padding
      *>   F2  FA "a" (2) + FK "XY" + FC empty                              2 XY 0
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3441C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT QF ASSIGN TO "pb3441.seq"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FF ASSIGN TO "pb3441.fix"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD QF.
       01 QR.
          05 QA PIC N DYNAMIC LENGTH LIMIT IS 5.
          05 QK PIC X(3).
          05 QC PIC N DYNAMIC LENGTH LIMIT IS 5.
       FD FF RECORD CONTAINS 20 CHARACTERS.
       01 FR.
          05 FA PIC N DYNAMIC LENGTH LIMIT IS 5.
          05 FK PIC X(2).
          05 FC PIC X DYNAMIC LENGTH LIMIT IS 4.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT QF
           MOVE NX"4E2D" TO QA
           MOVE "KEY" TO QK
           MOVE NX"2020" TO QC
           WRITE QR
           MOVE NX"006100620063" TO QA
           MOVE "K2 " TO QK
           MOVE N"" TO QC
           WRITE QR
           CLOSE QF
           OPEN OUTPUT FF
           MOVE NX"2020" TO FA
           MOVE "XY" TO FK
           MOVE "Z" TO FC
           WRITE FR
           MOVE NX"0061" TO FA
           MOVE "XY" TO FK
           MOVE "" TO FC
           WRITE FR
           CLOSE FF
           MOVE N"zzzzz" TO QA QC
           OPEN INPUT QF
           READ QF
           DISPLAY "Q1 " FUNCTION BYTE-LENGTH (QA) " " FUNCTION BYTE-LENGTH (QC) " " QK
           IF QA = NX"4E2D" DISPLAY "QA-OK" ELSE DISPLAY "QA-BAD" END-IF
           IF QC = NX"2020" DISPLAY "QC-OK" ELSE DISPLAY "QC-BAD" END-IF
           READ QF
           DISPLAY "Q2 " FUNCTION BYTE-LENGTH (QA) " " FUNCTION BYTE-LENGTH (QC) " " QK
           IF QA = NX"006100620063" DISPLAY "QA-OK" ELSE DISPLAY "QA-BAD" END-IF
           CLOSE QF
           MOVE N"zzzzz" TO FA
           MOVE "WWWW" TO FC
           OPEN INPUT FF
           READ FF
           DISPLAY "F1 " FUNCTION BYTE-LENGTH (FA) " " FK " " FUNCTION BYTE-LENGTH (FC)
           IF FA = NX"2020" DISPLAY "FA-OK" ELSE DISPLAY "FA-BAD" END-IF
           IF FC = "Z" DISPLAY "FC-OK" ELSE DISPLAY "FC-BAD" END-IF
           READ FF
           DISPLAY "F2 " FUNCTION BYTE-LENGTH (FA) " " FK " " FUNCTION BYTE-LENGTH (FC)
           IF FA = NX"0061" DISPLAY "FA-OK" ELSE DISPLAY "FA-BAD" END-IF
           CLOSE FF
           GOBACK.
       END PROGRAM PB3441C.
*>--- test
*> id: w73d-pb1539-as-literal-all-spaces
*> rules: [DOC-A.1-68]
*> portable: unverified
*>---
      *> kb/Work PB1539 - an AS literal of spaces only. ISO 11.10.3 SR1 admits it (it is
      *> not a zero-length literal), but ISO 8.3.2.2 2) leaves the FORMATION of an
      *> externalized name to the implementor, and DOC-A.1-68 forms every externalized
      *> name without its leading and trailing spaces - so this literal forms the
      *> zero-length name, which no CALL, CANCEL or program-address target can name.
      *> Where the clause itself refuses a zero-length literal the formation rule
      *> refuses this one too (COBOL2643) instead of creating a program nothing can
      *> reach.  Below 2002 the AS phrase itself is the introduction gate
      *> (negative/pb303_as_phrase_below_2002).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1539NA AS "   ".
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM PB1539NA.
*>--- test
*> id: w73d_pb1539_as_name_formation
*> rules: [DOC-A.1-68]
*> accept: [2002]
*> portable: unverified
*>---
       *> kb/Work PB1539 - an externalized name is FORMED by one rule on both sides.
       *> ISO 8.3.2.2 2): "the content of the literal specified in that AS phrase is
       *> a name that is externalized to the operating environment. The implementor
       *> defines the formation and mapping rules of these names."  DOC-A.1-68 fixes
       *> formation: leading and trailing spaces are removed, from an AS literal and
       *> from a CALL target alike; mapping ignores case.  ISO 14.9.4.4 GR3 b) makes a
       *> CALL literal "the program-name of the program being called, as described in
       *> 8.3.2.2", so all three CALLs below name PB1539S, and 8.3.2.2 ("when two or
       *> more source elements identify something with the same externalized name,
       *> they refer to the same instance") makes the two EXTERNAL items one item.
       *> Each AS literal with spaces draws warning COBOL2642.
       *> Expected (derived from those rules, not observed):
       *>   IN PB1539S 1   - CALL "pb1539-trail" (the formed name, other case)
       *>   IN PB1539S 2   - CALL " PB1539-TRAIL  " (formed the same way)
       *>   IN PB1539S 3   - CALL identifier holding "  pb1539-trail" (run-time form)
       *>   SHARED=ABC     - EXTERNAL AS "PB1539 Shared " is EXTERNAL AS "pb1539 shared"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1539M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-TARGET PIC X(20) VALUE "  pb1539-trail".
       01  WS-SHARED PIC X(3) EXTERNAL AS "PB1539 Shared ".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO WS-SHARED.
           CALL "pb1539-trail".
           CALL " PB1539-TRAIL  ".
           CALL WS-TARGET.
           GOBACK.
       END PROGRAM PB1539M.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1539S AS " PB1539-Trail  ".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-COUNT PIC 9 VALUE 0.
       01  WS-VIEW PIC X(3) EXTERNAL AS "pb1539 shared".
       PROCEDURE DIVISION.
       S-P.
           ADD 1 TO WS-COUNT.
           DISPLAY "IN PB1539S " WS-COUNT.
           IF WS-COUNT = 3
               DISPLAY "SHARED=" WS-VIEW
           END-IF.
           GOBACK.
       END PROGRAM PB1539S.
*>--- test
*> id: l1_fatal_ec_runtime_detection
*> rules: [DOC-A.1-69]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> ISO §2023:14.6.13.1.3 GR8 / A.1 item 69 — fatal ECs detected at run time, code always produced
      *> RULE (§2023:14.6.13.1.3 GR8, last paragraph; cite.py OK): "If checking
      *> is not enabled for a fatal exception condition and the exception
      *> condition is detected by the compiler, the implementor is not
      *> required to produce executable code. It is implementor-defined
      *> which fatal exception conditions, if any, are detected at compile
      *> time, and the circumstances under which they are detected."
      *> DETERMINATION PINNED (docs/CONFORMANCE.md DOC-A.1-69): the
      *> compile-time detections are the COBOL1662 warning for an
      *> unprovided ORDER TABLE and a LITERAL reference modification
      *> outside a fixed-size item (kb/Work PB1707: COBOL2670 error
      *> where EC-BOUND-REF-MOD checking is off, COBOL2671 warning
      *> where it is on). With checking ON the compiler still produces
      *> executable code: a constant subscript outside the OCCURS bounds,
      *> a constant reference modification outside the item (the warning
      *> above), a literal zero divisor and a constant intrinsic argument
      *> outside its domain compile and raise the fatal condition at RUN
      *> time. (DOC-A.1-69 also says "with checking off it continues";
      *> that is item 70's question, and DOC-A.1-70 answers it
      *> differently for a zero divisor and, since PB1707, for a
      *> reference modification. See the unchecked half below.)
      *> WHY EACH LEG CAN FAIL: a compile-time REJECTION of any of the
      *> four constant cases at checking ON fails the strict compile;
      *> omitting their code loses a CAUGHT line or leaves V=0050000; a
      *> run-time crash with checking OFF loses the last lines (the
      *> corpus also requires exit code 0).
      *> DERIVATION (checked half, >>TURN ... CHECKING ON):
      *>   E (6) on OCCURS 5: §2023:8.4.2.3.4 GR2 "greater than the highest
      *>     permissible occurrence number, the EC-BOUND-SUBSCRIPT
      *>     exception condition is set to exist" (cite.py OK)
      *>   S (7:2) on PIC X(5): §2023:8.4.3.3.4 GR5c EC-BOUND-REF-MOD
      *>     (cite.py OK)
      *>   N / 0: §2023:14.7.5 2) "if the divisor in a divide operation ... is
      *>     zero, the EC-SIZE-ZERO-DIVIDE exception condition is set to
      *>     exist" (cite.py OK)
      *>   SQRT (-1): §2023:15.84.3 AR2 "The value of argument-1 shall be zero
      *>     or positive"; §2023:15.3 AR14 EC-ARGUMENT-FUNCTION (cite.py OK)
      *>   All four are Fatal (Table 13). §2023:14.6.13.1.3 GR5: checking is
      *>   enabled and a USE names the condition, so the declarative runs;
      *>   it displays §2023:15.33.3 RV1 EXCEPTION-STATUS (31 chars, trailing
      *>   spaces trimmed by the harness) and RESUME AT NEXT STATEMENT
      *>   (§2023:14.9.33.4 GR2a, cite.py OK) continues after the statement,
      *>   so each statement yields exactly one CAUGHT line, in order.
      *> DERIVATION (unchecked half, after >>TURN EC-ALL CHECKING OFF):
      *>   §2023:14.6.13.1.1 "if checking for an exception condition is not
      *>   enabled, the exception condition will not be raised" -> no
      *>   CAUGHT line. Whether execution continues is A.1 item 70 (NOT
      *>   item 69), §2023:14.6.13.1.3 GR8 "the implementor defines whether or
      *>   not execution will continue" (cite.py OK), determined by
      *>   docs/CONFORMANCE.md DOC-A.1-70.
      *>   NO UNCHECKED ZERO DIVISOR: DOC-A.1-70 determines that a zero
      *>   divisor (§2023:14.7.5 case 2) has no result to store and, with
      *>   checking not enabled, the run unit terminates abnormally
      *>   (exit 1), which a golden cannot carry. It is left out here.
      *>   NO UNCHECKED REFERENCE MODIFICATION: a literal one outside the
      *>   item is refused at compile time while checking is off
      *>   (COBOL2670, negative:pb1707-refmod-literal-out-of-range),
      *>   and a computed one ends the run unit (owner decision R60),
      *>   which a golden cannot carry (tests in
      *>   RefModUncheckedTerminationTests). It is left out here.
      *>   The unchecked subscript leg has no observable receiving
      *>   value; it shows only that the code runs and execution
      *>   continues.
      *>   OBSERVABLE LEG: V is set to 5, then SQRT (-1) with checking
      *>   off. §2023:15.3 AR14 "the implementor defines the result of the
      *>   function reference" (cite.py OK); DOC-A.1-90 determines the
      *>   numeric result is 0, so V=0000000 (PIC 9(3)V9(4), 7 digits, no
      *>   point). If the code for the statement were omitted, V would
      *>   still show 0050000, so this line shows code was produced.
      *>   Then UNCHECKED-DONE prints.
       >>TURN EC-BOUND-SUBSCRIPT EC-BOUND-REF-MOD CHECKING ON
       >>TURN EC-SIZE-ZERO-DIVIDE EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FECRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 5 TIMES.
       01 S PIC X(5) VALUE "HELLO".
       01 R PIC X(2) VALUE "??".
       01 N PIC 9(3) VALUE 7.
       01 V PIC 9(3)V9(4) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT
               EC-BOUND-REF-MOD EC-SIZE-ZERO-DIVIDE
               EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       CHECKED-P.
           MOVE ALL "A" TO T.
           MOVE E (6) TO R.
           MOVE S (7:2) TO R.
           COMPUTE N = N / 0.
           COMPUTE V = FUNCTION SQRT (-1).
           DISPLAY "CHECKED-DONE".
       >>TURN EC-ALL CHECKING OFF
       UNCHECKED-P.
           MOVE E (6) TO R.
           MOVE 5 TO V.
           COMPUTE V = FUNCTION SQRT (-1).
           DISPLAY "V=" V.
           DISPLAY "UNCHECKED-DONE".
           STOP RUN.
*>--- test
*> id: w59h_non_cobol_function_not_found
*> rules: [DOC-A.1-88]
*> accept: [2014, 2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB1536 Q1 / R43 item 3, kb/Work PB5703 - Annex A.1 item 88 is
      *> CONDITIONALLY REQUIRED on support for non-COBOL functions, and
      *> WiseOwl COBOL provides none: docs/CONFORMANCE.md section 7 records it
      *> as "Condition absent.". THIS PROGRAM IS THE WITNESS: a function
      *> prototype whose externalized name spells a real NON-COBOL module
      *> deployed beside every WiseOwl COBOL program - the runtime assembly
      *> WiseOwl.Cobol.Runtime.dll - is never located.
      *>   cite.py --check 8.4.3.2.4 "If the function is not found, the
      *>     EC-FUNCTION-NOT-FOUND exception condition is set to exist"
      *>     -> OK 8.4.3.2.4 6)
      *> DERIVATION of every .out line:
      *>   FN-NOT-FOUND    the function is not found, EC-FUNCTION-NOT-FOUND
      *>                   (enabled by the TURN) runs its declarative, which
      *>                   resumes at the statement after the MOVE.
      *>   Y=7             so the MOVE never stores: Y keeps VALUE 7.
      *> It runs from 2014: EC-FUNCTION-NOT-FOUND is on the 2014 and 2023
      *> exception-name lists and not on 2002's (§2002:8.4.2.2.3 names
      *> EC-PROGRAM-NOT-FOUND for a function that is not found).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. W59HFN AS "WiseOwl.Cobol.Runtime" IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION W59HFN.
       >>TURN EC-FUNCTION-NOT-FOUND CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W59HFNF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION W59HFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y  PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       DECLARATIVES.
       HF SECTION.
           USE AFTER EXCEPTION CONDITION EC-FUNCTION-NOT-FOUND.
       HF-P.
           DISPLAY "FN-NOT-FOUND".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           MOVE FUNCTION W59HFN TO Y
           DISPLAY "Y=" Y
           STOP RUN.
       END PROGRAM W59HFNF.
*>--- test
*> id: l1_argument_default_boolean_length
*> rules: [DOC-A.1-90]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 15.3 rule 14 - the result when a function's ARGUMENT rules are
      *> violated and checking for EC-ARGUMENT-FUNCTION is not enabled - at
      *> the BOOLEAN-OF-INTEGER site of docs/CONFORMANCE.md row DOC-A.1-90.
      *> Landed with the kb/Work PB383 fix, which put this site in the row's
      *> zero-length class where it belongs. Row DOC-A.1-93's twin rule (a
      *> returned value past the implementor's 8 191-position maximum) is a
      *> DIFFERENT obligation with its own witness,
      *> l1_returned_value_limit_boolean_repro; PB383 was one condition
      *> answering both, and answering both wrongly.
      *>
      *> THE RULE. 15.13.3 r2: "Argument-2 shall be a positive nonzero
      *> integer." Zero and a negative value each violate it, so
      *> EC-ARGUMENT-FUNCTION is set to exist and 15.3 rule 14 hands the
      *> result to the implementor: "If the EC-ARGUMENT-FUNCTION exception
      *> condition is set to exist and checking for EC-ARGUMENT-FUNCTION is
      *> not enabled, the implementor defines the result of the function
      *> reference."
      *>
      *> WHICH ANSWER THE ROW GIVES DEPENDS ON WHICH ARGUMENT WAS REJECTED,
      *> and that is the whole point of this golden. Row DOC-A.1-90's general
      *> clause is "the zero value of the type the function returns", but the
      *> row carves out the functions "where the returned LENGTH is itself
      *> derived from the rejected argument", whose answer is a ZERO-LENGTH
      *> value. 15.13.4 r1 makes the returned value "a boolean item of usage
      *> bit" whose length is argument-2, so:
      *>   A2ZERO / A2NEG  argument-2 itself is rejected. There is no length
      *>                   left to return, so the answer is the zero-length
      *>                   value: 14.9.11.4 GR1 - "If an operand is a
      *>                   zero-length data item or a zero-length literal, no
      *>                   data is transferred for that operand" - closes the
      *>                   brackets on nothing, and 15.50.4 r1 reads the
      *>                   length out as the number 0 ("an integer equal to
      *>                   the length of argument-1 in boolean positions").
      *>                   Both legs are needed: a one-position "0" would
      *>                   print [0] and measure 1.
      *>   A1NEG           argument-1 is rejected (15.13.3 r1) while
      *>                   argument-2 is VALID, so the returned length is
      *>                   fully determined and the row's GENERAL clause
      *>                   applies instead - the zero value of a boolean item
      *>                   of 8 positions is eight zero positions, length 8.
      *> A1NEG is the control: it proves the zero-length legs report the
      *> ARGUMENT-2 rule specifically and not "an error happened".
      *>
      *> Every argument is a data item, so the values reach the runtime guard
      *> rather than a bind-time literal screen.
      *>
      *> 15.50.3 r1 admits "a data item of any class or category" as LENGTH's
      *> argument; 8.4.3.2.1 makes a function-identifier a reference to "the
      *> unique data item that results from the evaluation of a function" and
      *> 8.4.3.2.4 r2 permits one as an argument - "An argument being
      *> evaluated may itself be a function-identifier".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1ADBOOLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A2ZERO PIC S9(5) VALUE 0.
       01 W-A2NEG  PIC S9(5) VALUE -4.
       01 W-A2OK   PIC S9(5) VALUE 8.
       01 W-A1NEG  PIC S9(5) VALUE -3.
       01 W-VAL    PIC S9(5) VALUE 5.
       01 W-LEN    PIC 9(5).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "A2ZERO=["
               FUNCTION BOOLEAN-OF-INTEGER(W-VAL, W-A2ZERO) "]"
           MOVE FUNCTION LENGTH(
               FUNCTION BOOLEAN-OF-INTEGER(W-VAL, W-A2ZERO)) TO W-LEN
           DISPLAY "A2ZEROLEN=" W-LEN
           DISPLAY "A2NEG=["
               FUNCTION BOOLEAN-OF-INTEGER(W-VAL, W-A2NEG) "]"
           MOVE FUNCTION LENGTH(
               FUNCTION BOOLEAN-OF-INTEGER(W-VAL, W-A2NEG)) TO W-LEN
           DISPLAY "A2NEGLEN=" W-LEN
           DISPLAY "A1NEG=["
               FUNCTION BOOLEAN-OF-INTEGER(W-A1NEG, W-A2OK) "]"
           MOVE FUNCTION LENGTH(
               FUNCTION BOOLEAN-OF-INTEGER(W-A1NEG, W-A2OK)) TO W-LEN
           DISPLAY "A1NEGLEN=" W-LEN
           DISPLAY "OK=["
               FUNCTION BOOLEAN-OF-INTEGER(W-VAL, W-A2OK) "]"
           GOBACK.
END PROGRAM L1ADBOOLEN.
*>--- test
*> id: pb470_locale_argument_substitute
*> rules: [DOC-A.1-90]
*> accept: [2014]
*> portable: unverified
*> main: yes
*>---
      *> ISO 15.3 rule 14 - the result when a function's ARGUMENT rules are
      *> violated and checking for EC-ARGUMENT-FUNCTION is not enabled - at
      *> the LOCALE-DATE / LOCALE-TIME / LOCALE-TIME-FROM-SECONDS sites of
      *> docs/CONFORMANCE.md row DOC-A.1-90. Landed with the kb/Work PB470
      *> fix, which moved all four guards out of the row's zero-length class
      *> and into its general "spaces" clause.
      *>
      *> WHY THIS GOLDEN HAD TO BE WRITTEN AT ALL. The path was already
      *> exercised - 2014/pb64t4_locale_functions has
      *>     MOVE FUNCTION LOCALE-DATE("20261399") TO S
      *>     DISPLAY "ARG=[" FUNCTION TRIM(S) "]"
      *> expecting ARG=[] - and that leg is GREEN under either answer:
      *> 14.6.8.5 says "If the sending data item or literal is zero-length,
      *> the entire receiving data item is space filled", so a zero-length
      *> sender and a one-space sender leave S identical and TRIM erases the
      *> difference. Nothing here MOVEs a result; every leg reads the
      *> function reference DIRECTLY.
      *>
      *> THE RULE, and which class each site is in.
      *> 15.3 rule 14: "If the EC-ARGUMENT-FUNCTION exception condition is
      *> set to exist and checking for EC-ARGUMENT-FUNCTION is not enabled,
      *> the implementor defines the result of the function reference."
      *> Row DOC-A.1-90 settles the class by asking what determines the
      *> returned item's LENGTH. Its zero-length class is the functions
      *> "where the returned LENGTH is itself derived from the rejected
      *> argument" - nothing survives to size a result. For these three,
      *> 15.52.4 r3, 15.53.4 r3 and 15.54.4 r3 all say the same thing: "The
      *> length of the returned value depends on the format indicated in the
      *> locale." The length therefore derives from the LOCALE, which
      *> rejecting argument-1 leaves untouched, so the zero-length class does
      *> not reach these and the row's GENERAL clause does - and 15.52.1 /
      *> 15.53.1 / 15.54.1 each say "The function type is alphanumeric", so
      *> the answer is SPACES.
      *> ONE space, because DETERMINATION L10 renders d_fmt / t_fmt as the
      *> culture's own patterns, whose width varies with the VALUE as well as
      *> with the format (under en-US's M/d/yyyy a date is 8 or 10 positions
      *> wide), so once the value is rejected the format alone fixes no width
      *> to fill. The standard answers that exact shape itself at 15.30.3
      *> r1 - an alphanumeric function whose length is "based on its
      *> contents" (r2) returns "one alphanumeric space character" when the
      *> contents are absent - and the row adopts it.
      *>
      *> WHAT EACH LEG MEASURES. Two observation kinds per site, because
      *> either alone is worthless:
      *>   [...] a DISPLAY of the reference between delimiters. 14.9.11.4
      *>         GR1 - "If an operand is a zero-length data item or a
      *>         zero-length literal, no data is transferred for that
      *>         operand" - so the defective zero-length answer prints [] and
      *>         the correct answer prints [ ].
      *>   ...LEN a FUNCTION LENGTH read-out. 15.50.4 r3 - "the returned
      *>         value is an integer equal to the length of argument-1 in
      *>         alphanumeric character positions" - 00000 defective, 00001
      *>         correct. 15.50.3 r1 admits a data item of any class as the
      *>         argument, 8.4.3.2.1 makes a function-identifier a reference
      *>         to "the unique data item that results from the evaluation of
      *>         a function", and 8.4.3.2.4 r2 permits one as an argument.
      *> Each of the four rejected sites sits beside a legal CONTROL leg
      *> through the same locale, so a leg reporting one space cannot be
      *> mistaken for "the function returns one space".
      *>
      *> THE FOUR REJECTED SITES, one per guard:
      *>   DBAD   15.52.3 r2 - argument-1 shall be "valid according to the
      *>          definition of a returned value from" CURRENT-DATE. Month 13
      *>          is not.
      *>   TFORM  15.53.3 r1/r2 - argument-1 shall be in CURRENT-DATE
      *>          positions 9 through 14 form. "13X509" is not.
      *>   TRANGE 15.53.3 r3 a) - "The hours past midnight shall be 00
      *>          through 24." 25 is not. A SECOND guard, deliberately
      *>          measured apart from TFORM: the two were separate arms
      *>          before PB470 and each wrote its own substitute.
      *>   SBAD   15.54.3 r1 - "Argument-1 shall be a numeric value in
      *>          standard numeric time form", whose range 7.3.17.4 GR5 sets
      *>          at "greater than or equal to zero and less than 86,400"
      *>          with LEAP-SECOND OFF, the implied default. 90000 is not.
      *>
      *> RAISED / ON are the other arm of the same rule, measured because
      *> row DOC-A.1-90 asserts it: "The exception condition is always SET,
      *> so a declarative sees it whenever checking is on; only the
      *> substituted result is defined here." With CHECKING ON the same
      *> rejected argument reaches the declarative instead of substituting,
      *> and because EC-ARGUMENT-FUNCTION is FATAL (Table 13) the MOVE is
      *> interrupted - W-ON keeps its "???" sentinel, so NO substituted value
      *> is stored at all. This is the one leg that uses a MOVE, and it uses
      *> it precisely to show that nothing arrived.
      *>
      *> Every argument is a DATA ITEM, so each value reaches the runtime
      *> guard rather than a bind-time literal screen (LOCALE-DATE's
      *> argument-1 width is screened at bind, 15.52.3 r1).
      *> A 2014 golden because LOCALE-TIME-FROM-SECONDS is a 2014 addition;
      *> 2002/pb470_locale_argument_substitute_2002 measures the same
      *> determination at the two functions COBOL-2002 already had.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB470LOCSB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE FR IS "fr-FR".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-DOK    PIC X(8) VALUE "20260819".
       01 W-DBAD   PIC X(8) VALUE "20261399".
       01 W-TOK    PIC X(6) VALUE "130509".
       01 W-TFORM  PIC X(6) VALUE "13X509".
       01 W-TRANGE PIC X(6) VALUE "250000".
       01 W-SOK    PIC 9(6) VALUE 47109.
       01 W-SBAD   PIC 9(6) VALUE 90000.
       01 W-LEN    PIC 9(5).
       01 W-ON     PIC X(3) VALUE "???".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "RAISED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "DOK=[" FUNCTION LOCALE-DATE(W-DOK FR) "]"
           MOVE FUNCTION LENGTH(
               FUNCTION LOCALE-DATE(W-DOK FR)) TO W-LEN
           DISPLAY "DOKLEN=" W-LEN
           DISPLAY "DBAD=[" FUNCTION LOCALE-DATE(W-DBAD FR) "]"
           MOVE FUNCTION LENGTH(
               FUNCTION LOCALE-DATE(W-DBAD FR)) TO W-LEN
           DISPLAY "DBADLEN=" W-LEN
           DISPLAY "TOK=[" FUNCTION LOCALE-TIME(W-TOK FR) "]"
           MOVE FUNCTION LENGTH(
               FUNCTION LOCALE-TIME(W-TOK FR)) TO W-LEN
           DISPLAY "TOKLEN=" W-LEN
           DISPLAY "TFORM=[" FUNCTION LOCALE-TIME(W-TFORM FR) "]"
           MOVE FUNCTION LENGTH(
               FUNCTION LOCALE-TIME(W-TFORM FR)) TO W-LEN
           DISPLAY "TFORMLEN=" W-LEN
           DISPLAY "TRANGE=[" FUNCTION LOCALE-TIME(W-TRANGE FR) "]"
           MOVE FUNCTION LENGTH(
               FUNCTION LOCALE-TIME(W-TRANGE FR)) TO W-LEN
           DISPLAY "TRANGELEN=" W-LEN
           DISPLAY "SOK=["
               FUNCTION LOCALE-TIME-FROM-SECONDS(W-SOK FR) "]"
           MOVE FUNCTION LENGTH(
               FUNCTION LOCALE-TIME-FROM-SECONDS(W-SOK FR)) TO W-LEN
           DISPLAY "SOKLEN=" W-LEN
           DISPLAY "SBAD=["
               FUNCTION LOCALE-TIME-FROM-SECONDS(W-SBAD FR) "]"
           MOVE FUNCTION LENGTH(
               FUNCTION LOCALE-TIME-FROM-SECONDS(W-SBAD FR)) TO W-LEN
           DISPLAY "SBADLEN=" W-LEN
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
           MOVE FUNCTION LOCALE-DATE(W-DBAD FR) TO W-ON
       >>TURN EC-ARGUMENT-FUNCTION CHECKING OFF
           DISPLAY "ON=[" W-ON "]"
           STOP RUN.
*>--- test
*> id: pb470_locale_argument_substitute_2002
*> rules: [DOC-A.1-90]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> The COBOL-2002 half of kb/Work PB470's witness. LOCALE-DATE and
      *> LOCALE-TIME are 2002 additions (Annex A.4.9 items 3 and 4); their
      *> 2014 sibling LOCALE-TIME-FROM-SECONDS and the FULL derivation of the
      *> expected values live in 2014/pb470_locale_argument_substitute.
      *>
      *> WHY A SECOND EDITION AT ALL. The substituted result of a rejected
      *> function reference is 15.3 rule 14's implementor-defined value, and
      *> docs/CONFORMANCE.md row DOC-A.1-90 states ONE determination for
      *> every edition this compiler targets. Nothing in the runtime guard is
      *> edition-conditional, and this file is what keeps that true: an
      *> edition gate added to the LOCALE family later cannot quietly hand
      *> COBOL-2002 a different answer than COBOL-2014 without turning red.
      *>
      *> IN BRIEF: 15.52.4 r3 and 15.53.4 r3 both say "The length of the
      *> returned value depends on the format indicated in the locale", so
      *> the returned length derives from the LOCALE and survives the
      *> rejection of argument-1 intact. Row DOC-A.1-90's zero-length class
      *> is only for a length "derived from the rejected argument", so its
      *> GENERAL clause applies and the answer for an alphanumeric result
      *> (15.52.1 / 15.53.1) is SPACES - one, on 15.30.3 r1's own answer for
      *> an alphanumeric function whose contents are absent.
      *> Each leg is read twice, since either kind alone is blind: a DISPLAY
      *> between delimiters (14.9.11.4 GR1 transfers nothing for a
      *> zero-length operand, so the defective answer prints []) and a
      *> FUNCTION LENGTH read-out (15.50.4 r3; 00000 defective, 00001
      *> correct). Nothing is MOVEd - 14.6.8.5 space-fills a receiver from a
      *> zero-length sender, which is what hid the defect for a year.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB470LOC02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE FR IS "fr-FR".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-DOK    PIC X(8) VALUE "20260819".
       01 W-DBAD   PIC X(8) VALUE "20261399".
       01 W-TOK    PIC X(6) VALUE "130509".
       01 W-TFORM  PIC X(6) VALUE "13X509".
       01 W-TRANGE PIC X(6) VALUE "250000".
       01 W-LEN    PIC 9(5).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DOK=[" FUNCTION LOCALE-DATE(W-DOK FR) "]"
           MOVE FUNCTION LENGTH(
               FUNCTION LOCALE-DATE(W-DOK FR)) TO W-LEN
           DISPLAY "DOKLEN=" W-LEN
           DISPLAY "DBAD=[" FUNCTION LOCALE-DATE(W-DBAD FR) "]"
           MOVE FUNCTION LENGTH(
               FUNCTION LOCALE-DATE(W-DBAD FR)) TO W-LEN
           DISPLAY "DBADLEN=" W-LEN
           DISPLAY "TOK=[" FUNCTION LOCALE-TIME(W-TOK FR) "]"
           MOVE FUNCTION LENGTH(
               FUNCTION LOCALE-TIME(W-TOK FR)) TO W-LEN
           DISPLAY "TOKLEN=" W-LEN
           DISPLAY "TFORM=[" FUNCTION LOCALE-TIME(W-TFORM FR) "]"
           MOVE FUNCTION LENGTH(
               FUNCTION LOCALE-TIME(W-TFORM FR)) TO W-LEN
           DISPLAY "TFORMLEN=" W-LEN
           DISPLAY "TRANGE=[" FUNCTION LOCALE-TIME(W-TRANGE FR) "]"
           MOVE FUNCTION LENGTH(
               FUNCTION LOCALE-TIME(W-TRANGE FR)) TO W-LEN
           DISPLAY "TRANGELEN=" W-LEN
           STOP RUN.
*>--- test
*> id: pb547_redefines_national_view_of_wide_character
*> rules: [GR-8.1.2-1, GR-13.18.60.4-7, DOC-A.1-31, DOC-A.1-33, DOC-A.1-46]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*> main: yes
*>---
      *> ISO/IEC 1989:2023 §2023:8.1.2 GR1: "The number of bytes used in the memory of the computer to represent characters in
      *> the alphanumeric coded character set shall be the same for all characters in that coded character set", and
      *> §2023:13.18.44.4 GR1: a REDEFINES entry's storage association is ONE storage area, so the national item N1 below
      *> reads the very bytes of the alphanumeric item A1 (§2023:13.18.60.4 GR7 / GR8: one byte per DISPLAY position, two per
      *> NATIONAL position, UTF-16BE).
      *>
      *> The determination (docs/CONFORMANCE.md DOC-A.1-31, -33, -46; kb/Work PB547): an alphanumeric position holds any
      *> UTF-16 code unit in memory; at an in-memory byte channel a code unit with no one-byte image (above U+00FF, other
      *> than HIGH-VALUE, which is the byte 0xFF) is the byte '?' (0x3F) and EC-DATA-CONVERSION is set, "visible under
      *> checking and never silent" — the disposition decided for CONVERT's byte legs, applied to the storage image
      *> every view reads. Before PB547 the national view read the euro (U+20AC) as its low-order byte 0xAC, so N1 held
      *> U+AC41 and a write back through N1 turned the euro into U+00AC, with no condition.
      *>
      *> Why each leg can fail:
      *>  CTL-A  - "ABCD" are bytes 41 42 43 44: N1 is U+4142 U+4344 (ORD 16707, 17221) and nothing is raised.
      *>  CTL-HV - HIGH-VALUES is the byte 0xFF (§2023:8.3.3.6.4 GR6 with the storage-byte law): N1 is U+FFFF U+FFFF (ORD 65536
      *>           twice) and nothing is raised — a character WITH a byte image never trips the condition.
      *>  EURO-N - A1 = euro + "ABC": the euro's byte is 3F, so N1(1) is U+3F41 (ORD 16194) not U+AC41 (ORD 44098), and
      *>           N1(2) is U+4243 (ORD 16964); EC-DATA-CONVERSION is the last exception.
      *>  EURO-W - writing N1 back (MOVE SAVEN TO N1) stores the bytes it read: A1 is "?ABC", the euro's image, and no
      *>           longer the unrelated U+00AC "¬" the defect stored.
identification division.
program-id. PB547NV.
data division.
working-storage section.
01 g1.
   05 a1 pic x(4).
01 r1 redefines g1.
   05 n1 pic n(2).
01 saven pic n(2).
procedure division.
main.
>>TURN EC-DATA-CONVERSION CHECKING ON
    move "ABCD" to a1
    move n1 to saven
    display "CTL-A " function ord(saven(1:1)) " " function ord(saven(2:1))
    move high-values to a1
    move n1 to saven
    display "CTL-HV " function ord(saven(1:1)) " " function ord(saven(2:1))
    display "EC0=[" function exception-status "]"
    move "€ABC" to a1
    move n1 to saven
    display "EURO-N " function ord(saven(1:1)) " " function ord(saven(2:1))
    display "EC1=[" function exception-status "]"
    move saven to n1
    display "EURO-W [" a1 "]"
    stop run.
