*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb829-fd-unrecognized-clause
*> rules: [FMT-13.4.5.2]
*> portable: unverified
*>---
      *> kb/Work PB829 - the CLOSED ISO 13.4.5.2 general format.  ONE grammar rule -
      *> `genericClause : IDENTIFIER (IDENTIFIER|literal)*`, described in the grammar as a
      *> "vendor/extension hook" - was wired into SIX sites spanning EIGHT closed general formats, and
      *> every one of them swallowed any word run the format does not define, at every edition and every
      *> strictness, with no diagnostic anywhere.  This program compiled CLEAN and RAN, with WIBBLE simply
      *> discarded.  ISO 4.2.2 makes a general format the definition of what may be written ("An
      *> implementation shall provide a warning mechanism ... to indicate violations of the general formats
      *> and the explicit syntax rules of standard COBOL"), so the word is now NAMED: COBOL1970.
      *> The 13.4.5.2 clause list was RENDERED from the printed page (PDF p372-373 / folios 342-343) before it was
      *> closed - closing a list against the lossy OCR diagram would REJECT LEGAL SOURCE, which is strictly
      *> worse than the silence it replaces.
      *> Rejected at 85 as well as 2023: the general format is a closed list in every edition of the
      *> standard, and neither WIBBLE nor WOBBLE is a reserved word at any of them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB829FD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb829fd.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F WIBBLE WOBBLE.
       01 FREC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: l1_external_fd_agreement
*> rules: [GR-13.4.5.4-2]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> ISO §2023:13.4.5.4 GR2 a)-d) — two programs' agreeing EXTERNAL FDs (BLOCK, CODE-SET, LINAGE, record size) share one connector
      *> RULE (§2023:13.4.5.4 GR2, cite.py OK a) b) c) 1. c) 2. d)): "If the
      *> EXTERNAL clause is specified, all file description entries in the
      *> run unit that reference the same file connector as file-name shall
      *> obey the following rules: a) ... BLOCK CONTAINS ... same minimum
      *> and maximum size ... b) ... CODE-SET ... same character set. c) ...
      *> LINAGE ... 1. the same corresponding values for any literals ...
      *> 2. the same corresponding external data items. d) ... the same
      *> smallest and largest record size." The rule binds the PROGRAMS;
      *> the observable obligation on the implementation is that a run
      *> unit that OBEYS it works: both FDs name ONE external file
      *> connector (§2023:13.18.22.4 4) a), 5): the externalized name is the FD
      *> name; cite.py OK). Main L1FDXMN and the separately described
      *> L1FDXSB both carry:
      *>   XF  BLOCK 2 RECORDS / RECORD 6 / LINAGE 20 (a literal, c) 1.) /
      *>       CODE-SET STANDARD-1
      *>   YF  BLOCK 2 RECORDS / RECORD 4 / CODE-SET STANDARD-1
      *>   ZF  LINAGE IS L1FDX-PG LINES, where L1FDX-PG is the SAME
      *>       EXTERNAL data item in both programs (c) 2.)
      *> b) is "the same CHARACTER SET", not the same alphabet-name: the
      *> main names STANDARD-1 L1FDX-STD, the sub names it L1FDX-ASC.
      *> DERIVATION:
      *>  LINAGE-COUNTER is EXTERNAL (§2023:13.4.5.4 GR3, cite.py OK), set to 1
      *>  by OPEN OUTPUT and +1 per WRITE without ADVANCING (§2023:13.18.34.4 GR7
      *>  d) and c) 3., cite.py OK). Two files have LINAGE, so every
      *>  reference is qualified (§2023:13.18.34.4 GR7b, cite.py OK).
      *>  XF: main OPEN -> 1; main WRITE -> 2; sub WRITE -> 3:
      *>                                                    SUB LC=0003
      *>  ZF: main OPEN -> 1; main WRITE -> 2; sub WRITE -> 3:
      *>                                                    SUB ZLC=0003
      *>  XF: main WRITE -> 4:                              MAIN LC=0004
      *>  YF: main writes AAAA, the sub writes BBBB through ITS OWN FD on
      *>  the SAME open connector (it never opens it), main writes CCCC;
      *>  reading back yields the three records in write order, then EOF.
      *>  CODE-SET STANDARD-1 is a round trip, so content is unchanged.
      *> GR2 e) (REPORT) is pinned by l1_external_fd_report_agreement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FDXMN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET L1FDX-STD IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "L1FDXX.TXT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT YF ASSIGN TO "L1FDXY.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT ZF ASSIGN TO "L1FDXZ.TXT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD XF IS EXTERNAL
           BLOCK CONTAINS 2 RECORDS
           RECORD CONTAINS 6 CHARACTERS
           LINAGE IS 20 LINES
           CODE-SET IS L1FDX-STD.
       01 XF-REC PIC X(6).
       FD YF IS EXTERNAL
           BLOCK CONTAINS 2 RECORDS
           RECORD CONTAINS 4 CHARACTERS
           CODE-SET IS L1FDX-STD.
       01 YF-REC PIC X(4).
       FD ZF IS EXTERNAL
           LINAGE IS L1FDX-PG LINES.
       01 ZF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 L1FDX-PG PIC 99 EXTERNAL.
       01 WS-LC PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 20 TO L1FDX-PG.
           OPEN OUTPUT XF YF ZF.
           WRITE XF-REC FROM "MAIN-1".
           WRITE YF-REC FROM "AAAA".
           WRITE ZF-REC FROM "ZZZ1".
           CALL "L1FDXSB".
           WRITE XF-REC FROM "MAIN-2".
           WRITE YF-REC FROM "CCCC".
           MOVE LINAGE-COUNTER OF XF TO WS-LC.
           DISPLAY "MAIN LC=" WS-LC.
           CLOSE XF YF ZF.
           OPEN INPUT YF.
           READ YF.
           DISPLAY "Y1=" YF-REC.
           READ YF.
           DISPLAY "Y2=" YF-REC.
           READ YF.
           DISPLAY "Y3=" YF-REC.
           READ YF
               AT END DISPLAY "EOF"
           END-READ.
           CLOSE YF.
           GOBACK.
       END PROGRAM L1FDXMN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FDXSB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET L1FDX-ASC IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "L1FDXX.TXT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT YF ASSIGN TO "L1FDXY.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT ZF ASSIGN TO "L1FDXZ.TXT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD XF IS EXTERNAL
           BLOCK CONTAINS 2 RECORDS
           RECORD CONTAINS 6 CHARACTERS
           LINAGE IS 20 LINES
           CODE-SET IS L1FDX-ASC.
       01 XF-REC PIC X(6).
       FD YF IS EXTERNAL
           BLOCK CONTAINS 2 RECORDS
           RECORD CONTAINS 4 CHARACTERS
           CODE-SET IS L1FDX-ASC.
       01 YF-REC PIC X(4).
       FD ZF IS EXTERNAL
           LINAGE IS L1FDX-PG LINES.
       01 ZF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 L1FDX-PG PIC 99 EXTERNAL.
       01 WS-LC PIC 9(4).
       PROCEDURE DIVISION.
       SB1.
           WRITE XF-REC FROM "SUB--1".
           WRITE YF-REC FROM "BBBB".
           MOVE LINAGE-COUNTER OF XF TO WS-LC.
           DISPLAY "SUB LC=" WS-LC.
           WRITE ZF-REC FROM "ZZZ2".
           MOVE LINAGE-COUNTER OF ZF TO WS-LC.
           DISPLAY "SUB ZLC=" WS-LC.
           GOBACK.
       END PROGRAM L1FDXSB.
*>--- test
*> id: l1_external_fd_report_agreement
*> rules: [GR-13.4.5.4-2]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> ISO §2023:13.4.5.4 GR2e — two programs' EXTERNAL report FDs, both with a REPORT clause, share one connector
      *> RULE (§2023:13.4.5.4 GR2e, cite.py OK): "If any of the file
      *> description entries has a REPORT clause, all shall have a REPORT
      *> clause." Main L1FDRMN and the separately described L1FDRSB each
      *> describe the external file L1FDR-F with a REPORT clause (each naming
      *> its own report, RM and RS, of equal 8-character line width, so
      *> GR2 d)'s record size also agrees). The run unit OBEYS GR2, so it
      *> must work: one external file connector (§2023:13.18.22.4 GR4a,
      *> cite.py OK), opened ONLY by the main; the sub INITIATEs,
      *> GENERATEs and TERMINATEs its own report on that already-open
      *> connector. This golden witnesses only that two agreeing
      *> REPORT-clause FDs are accepted and run. It does NOT prove the
      *> connector is shared: had it not been, the sub's INITIATE would
      *> set EC-REPORT-FILE-MODE (§2023:14.9.21.4 GR3, cite.py OK), and with
      *> that checking off (the default) whether execution continues is
      *> the implementor's (§2023:14.6.13.1.3 GR8), so the same stdout could
      *> result. The report file's record structure is the implementor's
      *> (§2023:13.4.5.4 GR4), so the file content is not compared; the stdout
      *> checkpoints are:
      *>   MAIN-GEN   after the main's GENERATE
      *>   SUB-DONE   after the sub's INITIATE/GENERATE/TERMINATE
      *>   E-DONE     after the main's TERMINATE and CLOSE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FDRMN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT L1FDR-F ASSIGN TO "L1FDRR.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD L1FDR-F IS EXTERNAL
           REPORT IS RM.
       REPORT SECTION.
       RD RM.
       01 RM-D TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X(8) VALUE "MAINLINE".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT L1FDR-F.
           INITIATE RM.
           GENERATE RM-D.
           DISPLAY "MAIN-GEN".
           CALL "L1FDRSB".
           TERMINATE RM.
           CLOSE L1FDR-F.
           DISPLAY "E-DONE".
           GOBACK.
       END PROGRAM L1FDRMN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FDRSB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT L1FDR-F ASSIGN TO "L1FDRR.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD L1FDR-F IS EXTERNAL
           REPORT IS RS.
       REPORT SECTION.
       RD RS.
       01 RS-D TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X(8) VALUE "SUB-LINE".
       PROCEDURE DIVISION.
       SB1.
           INITIATE RS.
           GENERATE RS-D.
           TERMINATE RS.
           DISPLAY "SUB-DONE".
           GOBACK.
       END PROGRAM L1FDRSB.
*>--- test
*> id: l1_fd_clauses_any_order
*> rules: [SR-13.4.5.3-2]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> ISO §2023:13.4.5.3 SR2 — the clauses that follow file-name-1 may appear in any order (reverse of the printed order)
      *> RULE (§2023:13.4.5.3 SR2, cite.py OK): "The clauses that follow
      *> file-name-1 may appear in any order." Both FDs below write their
      *> clauses in the REVERSE of the §2023:13.4.5.2 Format 1 order (EXTERNAL,
      *> GLOBAL, BLOCK, record, LINAGE, CODE-SET). The program must compile
      *> strict and each clause must still take effect:
      *>  L1FDO-P  LINAGE / RECORD / GLOBAL (reversed).
      *>    GLOBAL is witnessed by the contained program L1FDORN writing
      *>    PF-REC. LINAGE is witnessed by LINAGE-COUNTER: §2023:13.18.34.4 GR7d
      *>    "set to one at the time an OPEN statement with the OUTPUT phrase
      *>    is executed" and 7) c) 3. "When the ADVANCING phrase of the
      *>    WRITE statement is not specified, the LINAGE-COUNTER is
      *>    incremented by the value one" (both cite.py OK). OPEN -> 1, two
      *>    WRITEs -> 3 -> "LC=0003" (moved to PIC 9(4): the counter's own
      *>    size is the implementor's).
      *>  SF  CODE-SET / RECORD / BLOCK / GLOBAL / EXTERNAL (reversed).
      *>    Two 4-character records written then read back in order:
      *>    R1=ABCD, R2=WXYZ, then AT END -> EOF. CODE-SET STANDARD-1 is a
      *>    round trip, so the content is unchanged.
      *> SR2 sits under "ALL FORMATS", so Formats 2 and 3 are witnessed
      *> too:
      *>  QF  (Format 2, relative) RECORD / BLOCK / GLOBAL, the reverse of
      *>    the printed GLOBAL, BLOCK, record order. One record QRST is
      *>    written and read back -> Q1=QRST.
      *>  L1FDO-R  (Format 3, report) REPORT / GLOBAL, the reverse of the
      *>    printed GLOBAL ... REPORT order (REPORT is printed last). No
      *>    record description entry (§2023:13.4.5.3 SR8). OPEN OUTPUT, INITIATE,
      *>    GENERATE, TERMINATE, CLOSE, then RPT-DONE. The report file's
      *>    content is not compared (§2023:13.4.5.4 GR4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FDORD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET L1FDO-STD IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT L1FDO-P ASSIGN TO "L1FDORDP.TXT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SF ASSIGN TO "L1FDORDS.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT QF ASSIGN TO "L1FDORDQ.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
           SELECT L1FDO-R ASSIGN TO "L1FDORDR.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD L1FDO-P
           LINAGE IS 5 LINES
           RECORD CONTAINS 6 CHARACTERS
           IS GLOBAL.
       01 PF-REC PIC X(6).
       FD SF
           CODE-SET IS L1FDO-STD
           RECORD CONTAINS 4 CHARACTERS
           BLOCK CONTAINS 2 RECORDS
           IS GLOBAL
           IS EXTERNAL.
       01 SF-REC PIC X(4).
       FD QF
           RECORD CONTAINS 4 CHARACTERS
           BLOCK CONTAINS 1 RECORDS
           IS GLOBAL.
       01 QF-REC PIC X(4).
       FD L1FDO-R
           REPORT IS L1FDO-RPT
           IS GLOBAL.
       WORKING-STORAGE SECTION.
       01 WS-LC PIC 9(4).
       REPORT SECTION.
       RD L1FDO-RPT.
       01 L1FDO-D TYPE DETAIL.
          02 LINE PLUS 1 COLUMN 1 PIC X(4) VALUE "RPT1".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT L1FDO-P.
           WRITE PF-REC FROM "LINE-1".
           CALL "L1FDORN".
           MOVE LINAGE-COUNTER TO WS-LC.
           DISPLAY "LC=" WS-LC.
           CLOSE L1FDO-P.
           OPEN OUTPUT SF.
           WRITE SF-REC FROM "ABCD".
           WRITE SF-REC FROM "WXYZ".
           CLOSE SF.
           OPEN INPUT SF.
           READ SF.
           DISPLAY "R1=" SF-REC.
           READ SF.
           DISPLAY "R2=" SF-REC.
           READ SF
               AT END DISPLAY "EOF"
           END-READ.
           CLOSE SF.
           OPEN OUTPUT QF.
           WRITE QF-REC FROM "QRST".
           CLOSE QF.
           OPEN INPUT QF.
           READ QF.
           DISPLAY "Q1=" QF-REC.
           CLOSE QF.
           OPEN OUTPUT L1FDO-R.
           INITIATE L1FDO-RPT.
           GENERATE L1FDO-D.
           TERMINATE L1FDO-RPT.
           CLOSE L1FDO-R.
           DISPLAY "RPT-DONE".
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FDORN.
       PROCEDURE DIVISION.
       N1.
           WRITE PF-REC FROM "LINE-2".
           GOBACK.
       END PROGRAM L1FDORN.
       END PROGRAM L1FDORD.
*>--- test
*> id: pb6488-s2-read-no-into-2002
*> rules: [SR-13.4.5.3-3]
*> portable: unverified
*>---
*> PB6488 S2: the 2002 counterpart of pb694-read-no-into-relative, the same program. At --std 2002 the message cites this
*> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
*> ISO/IEC 1989:2023 §2023:13.4.5.3 syntax rule 3 c): "When no record description entries
*> are specified: ... c) an INTO phrase shall be specified on all READ statements
*> associated with the file." SR3 is a FORMATS 1 AND 2 rule, so it binds a RELATIVE
*> file too (SR7 withdraws the record-less permission for an INDEXED file only). RLF
*> has no record description entry, and the random READ below omits INTO. This is the
*> RELATIVE arm of the READ binder (KeyedIoBinder), which the sequential arm reroutes
*> to; pb694-read-no-into-sequential is the sequential arm. kb/Work PB694 -> COBOL3983.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2READNOINTO2002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "pb694n2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  RLF RECORD CONTAINS 5 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
           OPEN INPUT RLF.
           READ RLF INVALID KEY CONTINUE END-READ.
           CLOSE RLF.
           STOP RUN.
*>--- test
*> id: pb694-read-no-into-relative
*> rules: [SR-13.4.5.3-3]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 §2023:13.4.5.3 syntax rule 3 c): "When no record description entries
*> are specified: ... c) an INTO phrase shall be specified on all READ statements
*> associated with the file." SR3 is a FORMATS 1 AND 2 rule, so it binds a RELATIVE
*> file too (SR7 withdraws the record-less permission for an INDEXED file only). RLF
*> has no record description entry, and the random READ below omits INTO. This is the
*> RELATIVE arm of the READ binder (KeyedIoBinder), which the sequential arm reroutes
*> to; pb694-read-no-into-sequential is the sequential arm. kb/Work PB694 -> COBOL3983.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB694N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "pb694n2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  RLF RECORD CONTAINS 5 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
           OPEN INPUT RLF.
           READ RLF INVALID KEY CONTINUE END-READ.
           CLOSE RLF.
           STOP RUN.
*>--- test
*> id: pb694-read-no-into-sequential
*> rules: [SR-13.4.5.3-3]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 §2023:13.4.5.3 syntax rule 3 c): "When no record description entries
*> are specified: ... c) an INTO phrase shall be specified on all READ statements
*> associated with the file." FIN has no record description entry, so its record area is
*> §2023:14.9.30.4 GR6's implied entry, which has no record-name: "The execution of a READ
*> statement with the INTO phrase when there are no record description entries
*> subordinate to the file description entry proceeds as though there were one record
*> description entry describing an alphanumeric group item of the maximum size
*> established by the RECORD clause". The second READ below omits INTO. This is the
*> SEQUENTIAL arm of the READ binder; pb694-read-no-into-relative is the relative arm.
*> The first READ, with INTO, is legal. kb/Work PB694 -> COBOL3983.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB694N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FIN ASSIGN TO "pb694n1.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  FIN RECORD CONTAINS 10 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  W PIC X(10).
       PROCEDURE DIVISION.
           OPEN INPUT FIN.
           READ FIN INTO W AT END CONTINUE END-READ.
           READ FIN AT END CONTINUE END-READ.
           CLOSE FIN.
           STOP RUN.
*>--- test
*> id: pb345-fd-no-record-clause
*> rules: [SR-13.4.5.3-3, SR-13.18.43.3-1]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 §2023:13.4.5.3 syntax rule 3 a): "When no record description entries
*> are specified: a) a RECORD clause shall be specified in the file description entry"
*> -- restated on the clause itself by §2023:13.18.43.3 syntax rule 1, "If no record
*> description entries are specified in a file description entry for a file that is not
*> a report file, the RECORD clause shall be specified."
*> The rule is load-bearing, not decorative: §2023:14.9.30.4 GR6 sizes the implied record
*> description by "the maximum size established by the RECORD clause", so without one
*> this file has no record area at all. kb/Work PB345 -> COBOL1836.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB345N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb345n1.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       WORKING-STORAGE SECTION.
       01  W PIC X(10).
       PROCEDURE DIVISION.
           OPEN INPUT F1.
           READ F1 INTO W AT END CONTINUE END-READ.
           CLOSE F1.
           STOP RUN.
*>--- test
*> id: pb345_record_less_fd_area_2023
*> rules: [SR-13.4.5.3-3, SR-13.4.5.3-7, GR-13.4.5.4-1, SR-13.18.43.3-1, GR-14.9.30.4-6, GR-14.9.47.4-2, GR-14.9.47.4-3]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 §2023:13.4.5.3 SR3 -- "When no record description entries are
      *> specified: a) a RECORD clause shall be specified in the file description entry,
      *> ... c) an INTO phrase shall be specified on all READ statements associated with
      *> the file." SR7 withdraws that permission only "For an indexed file", so BOTH of
      *> the record-description-less file description entries below -- SEQUENTIAL FIN and
      *> RELATIVE RLF -- are LEGAL source.
      *> §2023:14.9.30.4 GR6 says what such a file's record area IS: "The execution of a READ
      *> statement with the INTO phrase when there are no record description entries
      *> subordinate to the file description entry proceeds as though there were one
      *> record description entry describing an alphanumeric group item of the maximum
      *> size established by the RECORD clause."
      *> kb/Work PB345: before it, NEITHER organization registered a file connector for
      *> such an entry and the first I-O verb aborted the run unit.
      *>
      *> DERIVATION of every line of the .out --
      *>   OPEN=00  §2023:9.1.13.2 GR1: "The input-output statement is successfully executed
      *>            and no further information is available concerning the input-output
      *>            operation."
      *>   R1       the implied 20-byte area moved to a PIC X(20) receiver: same bytes.
      *>   R2       the implied entry is a GROUP item, so §2023:14.9.25.4 GR4 second paragraph
      *>            governs the implicit MOVE -- "Any move that is not an elementary move
      *>            ... is treated exactly as if it were an alphanumeric to alphanumeric
      *>            elementary move" -- and the leftmost 5 characters of
      *>            "12345ABCDEFGHIJKLMNO" land in the PIC 9(5) receiver: 12345. Were the
      *>            implied entry an ELEMENTARY alphanumeric item instead, GR4's FIRST
      *>            paragraph would make this an elementary alphanumeric-to-numeric move
      *>            of all 20 characters, which are not a numeric value at all. This line
      *>            is what pins GR6's word "group".
      *>   R3=10    §2023:9.1.13.4 item 1 a): "A sequential READ statement is attempted and no
      *>            next or prior logical record exists in the physical file because
      *>            a) NEXT was specified or implied and the end of the physical file has
      *>            been reached".
      *>   U1=42    UNLOCK on a CLOSED connector. §2023:14.9.47.4 GR2 -- "File-name-1 shall
      *>            reference a file connector in the open mode." -- is unmet, GR3 --
      *>            "The execution of the UNLOCK statement causes the value of the I-O
      *>            status of the file connector referenced by file-name-1 to be updated."
      *>            -- still applies, and §2023:9.1.13.7 GR2 names the value: "I-O status =
      *>            42. A CLOSE or UNLOCK statement is attempted for a file connector that
      *>            is not in an open mode." RS is seeded "ZZ" first, so 42 is measured
      *>            and not left over.
      *>   RD1=47   READ on a CLOSED connector: §2023:9.1.13.7 GR7, "The execution of a READ
      *>            or START statement is attempted referencing a file connector that is
      *>            not open in the input or I-O mode."
      *>   OO=00 / CL=00   successful OPEN OUTPUT and CLOSE (§2023:9.1.13.2 GR1).
      *>   U2=00    UNLOCK on an OPEN connector: §2023:14.9.47.4 GR1 -- "The presence or
      *>            absence of any record locks does not affect the success of the
      *>            execution of the UNLOCK statement."
      *>   RD2=23   a RANDOM READ of relative record 1 of the empty file just created:
      *>            §2023:9.1.13.5 item 3 a), "an attempt is made to randomly access a record
      *>            that does not exist in the physical file".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB345RA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FOUT ASSIGN TO "pb345ra.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS-OUT.
           SELECT FIN ASSIGN TO "pb345ra.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS-IN.
           SELECT RLF ASSIGN TO "pb345rl.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS FS-RL.
       DATA DIVISION.
       FILE SECTION.
       FD  FOUT.
       01  OREC PIC X(20).
      *> No record description entry -- §2023:13.4.5.3 SR3, and the RECORD clause SR3 a) demands.
       FD  FIN RECORD CONTAINS 20 CHARACTERS.
      *> The relative twin: also no record description entry (SR7 exempts only INDEXED).
       FD  RLF RECORD CONTAINS 5 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  FS-OUT PIC XX.
       01  FS-IN  PIC XX.
       01  FS-RL  PIC XX.
       01  RK     PIC 9(4).
       01  BUF    PIC X(20).
       01  NUMBUF PIC 9(5).
       01  RBUF   PIC X(5).
       PROCEDURE DIVISION.
           OPEN OUTPUT FOUT
           MOVE "ABCDEFGHIJKLMNOPQRST" TO OREC
           WRITE OREC
           MOVE "12345ABCDEFGHIJKLMNO" TO OREC
           WRITE OREC
           CLOSE FOUT
           OPEN INPUT FIN
           DISPLAY "OPEN=" FS-IN
           READ FIN INTO BUF
               AT END DISPLAY "UNEXPECTED-AT-END-1"
           END-READ
           DISPLAY "R1=" FS-IN " [" BUF "]"
           MOVE 99999 TO NUMBUF
           READ FIN INTO NUMBUF
               AT END DISPLAY "UNEXPECTED-AT-END-2"
           END-READ
           DISPLAY "R2=" FS-IN " [" NUMBUF "]"
           READ FIN INTO BUF
               AT END DISPLAY "R3=" FS-IN
           END-READ
           CLOSE FIN
           MOVE "ZZ" TO FS-RL.
           UNLOCK RLF.
           DISPLAY "U1=" FS-RL
           MOVE 1 TO RK
           MOVE "ZZ" TO FS-RL
           READ RLF INTO RBUF
               INVALID KEY CONTINUE
           END-READ
           DISPLAY "RD1=" FS-RL
           OPEN OUTPUT RLF
           DISPLAY "OO=" FS-RL
           CLOSE RLF
           DISPLAY "CL=" FS-RL
           OPEN I-O RLF
           MOVE "ZZ" TO FS-RL.
           UNLOCK RLF.
           DISPLAY "U2=" FS-RL
           MOVE 1 TO RK
           MOVE "ZZ" TO FS-RL
           READ RLF INTO RBUF
               INVALID KEY CONTINUE
           END-READ
           DISPLAY "RD2=" FS-RL
           CLOSE RLF
           GOBACK.
END PROGRAM PB345RA.
*>--- test
*> id: pb1238-line-sequential-record-contains
*> rules: [SR-13.4.5.3-4]
*> portable: unverified
*>---
      *> RECORD CONTAINS ON A LINE SEQUENTIAL FILE (kb/Work PB1238).
      *> ISO/IEC 1989:2023 §2023:13.4.5.3 SR4: "If the LINE SEQUENTIAL phrase of the ORGANIZATION
      *> clause of the sequential format of the 12.4.5, File control entry is specified
      *> neither the BLOCK CONTAINS clause nor the RECORD CONTAINS clause shall be
      *> specified." LINE SEQUENTIAL is new in ISO/IEC 1989:2023, so the rule is 2023-only
      *> (below it the organization itself is refused). Refused, COBOL2605.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1238LS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1238ls.txt"
               ORGANIZATION LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD CONTAINS 10 CHARACTERS.
       01 R PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
*>--- test
*> id: pb1238_line_sequential_varying
*> rules: [SR-13.4.5.3-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> A LINE SEQUENTIAL FILE KEEPS THE VARIABLE-LENGTH RECORD CLAUSE (kb/Work PB1238).
      *> ISO/IEC 1989:2023 §2023:13.4.5.3 SR4 bars only "the BLOCK CONTAINS clause" and "the
      *> RECORD CONTAINS clause" (§2023:13.18.43.2 Formats 1 and 3) from a LINE SEQUENTIAL file;
      *> Format 2, RECORD IS VARYING ... DEPENDING ON, is not a RECORD CONTAINS clause, and
      *> §2023:14.9.51.4 GR22 describes exactly this file: "For a line sequential file with a file
      *> description entry containing a RECORD clause with the DEPENDING phrase". The screen
      *> (COBOL2605) must not refuse it. The record written with LN = 3 is "ABC" (GR22:
      *> the record area is filled to the right as depending on data-name-1); read back into
      *> a space-filled area it is ABC, so the display is [ABC].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1238LV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LS ASSIGN TO "pb1238lv.txt"
               ORGANIZATION LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD LS RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
             DEPENDING ON LN.
       01 LS-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01 LN PIC 99.
       PROCEDURE DIVISION.
           OPEN OUTPUT LS
           MOVE "ABC" TO LS-REC
           MOVE 3 TO LN
           WRITE LS-REC
           CLOSE LS
           OPEN INPUT LS
           MOVE SPACES TO LS-REC
           READ LS
           DISPLAY "[" LS-REC(1:3) "]"
           CLOSE LS
           GOBACK.
END PROGRAM PB1238LV.
*>--- test
*> id: pb1238-report-fd-linage
*> rules: [SR-13.4.5.3-5]
*> portable: unverified
*>---
      *> A LINAGE CLAUSE ON A REPORT FILE'S DESCRIPTION ENTRY (kb/Work PB1238).
      *> ISO/IEC 1989:2023 §2023:13.4.5.3 SR8: "Format 3 is the file description entry for a
      *> report file", and the rendered §2023:13.4.5.2 Format 3 prints IS EXTERNAL, IS GLOBAL,
      *> BLOCK CONTAINS, the record-clause, CODE-SET and REPORT — no linage-clause (a
      *> report's page is described by its RD PAGE clause). Refused, COBOL2604.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1238RL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1238rl.txt".
       DATA DIVISION.
       FILE SECTION.
       FD F LINAGE IS 20 LINES REPORT IS RP.
       REPORT SECTION.
       RD RP PAGE LIMIT IS 20 LINES.
       01 TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
