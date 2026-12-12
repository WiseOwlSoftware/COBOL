*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4236-select-without-assign
*> rules: [FMT-12.4.5.1]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.1 General formats - all four formats print the ASSIGN clause with no bracket
*> around it, and the figure notes say every stacked group is a plain brace (exactly one) or a plain
*> bracket (zero or one), so a SELECT entry shall specify one. This entry writes every OTHER clause a
*> sequential file takes and no ASSIGN: it used to compile at every edition and bind the file to an
*> invented "<file-name>.txt" (kb/Work PB4236). Refused at all four editions, COBOL5701.
IDENTIFICATION DIVISION.
PROGRAM-ID. P4236N.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT NOA ORGANIZATION IS SEQUENTIAL
        ACCESS MODE IS SEQUENTIAL
        FILE STATUS IS NOA-ST.
DATA DIVISION.
FILE SECTION.
FD NOA.
01 NOA-REC PIC X(8).
WORKING-STORAGE SECTION.
01 NOA-ST PIC XX.
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT NOA
    CLOSE NOA
    STOP RUN.
*>--- test
*> id: pb4301-misspelled-clause-keyword-is-named
*> rules: [FMT-12.4.5.1]
*> portable: unverified
*>---
*> kb/Work PB4301. ISO 12.4.5.1 prints the clauses of a file control entry, the ASSIGN clause among them
*>   cite.py: OK  12.4.5.1  (General formats) - "ASSIGN"
*> and a closed list admits no other word (ISO 5.2.1, cite.py OK 5.2.1 "words, phrases, clauses"). ASIGN below is
*> no clause: the refusal names ASIGN, the word the unrecognized run opens with, and not the TO that ended the run
*> (a reserved word the file control entry's clauses also take). It fails if the report names 'TO'.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4301ASIGN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASIGN TO "pb4301.dat".
DATA DIVISION.
FILE SECTION.
FD F1.
01 F1-R PIC X.
PROCEDURE DIVISION.
MAIN-P.
    STOP RUN.
*>--- test
*> id: pb5978-file-name-as-data-cites-2014
*> rules: [FMT-12.4.5.1]
*> portable: unverified
*>---
      *> kb/Work PB5978. A refusal at 2014. §2014:8.4.1: "In order to use a resource, a statement shall
      *> contain a reference that uniquely identifies that resource." FX is a file-name, which the file control
      *> entry declares (§2014:12.4.4: "The file control entry declares the relevant physical attributes of a
      *> file"), so MOVE FX TO Y names no data item and is refused (COBOL1639). The message cites the 2014
      *> clauses, where it cited §2023:12.4.5 and §2023:8.4.2.1 before the fix.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5978F4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FX ASSIGN TO "pb5978f4.dat".
       DATA DIVISION.
       FILE SECTION.
       FD FX.
       01 FX-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 Y PIC X(4).
       PROCEDURE DIVISION.
           MOVE FX TO Y
           DISPLAY "NOT REFUSED"
           STOP RUN.
*>--- test
*> id: pb829-file-control-unrecognized-clause
*> rules: [FMT-12.4.5.1]
*> portable: unverified
*>---
      *> kb/Work PB829 - the CLOSED ISO 12.4.5.1 general format.  ONE grammar rule -
      *> `genericClause : IDENTIFIER (IDENTIFIER|literal)*`, described in the grammar as a
      *> "vendor/extension hook" - was wired into SIX sites spanning EIGHT closed general formats, and
      *> every one of them swallowed any word run the format does not define, at every edition and every
      *> strictness, with no diagnostic anywhere.  This program compiled CLEAN and RAN, with WIBBLE simply
      *> discarded.  ISO 4.2.2 makes a general format the definition of what may be written ("An
      *> implementation shall provide a warning mechanism ... to indicate violations of the general formats
      *> and the explicit syntax rules of standard COBOL"), so the word is now NAMED: COBOL1970.
      *> The 12.4.5.1 clause list was RENDERED from the printed page (PDF p342-344 / folios 312-314) before it was
      *> closed - closing a list against the lossy OCR diagram would REJECT LEGAL SOURCE, which is strictly
      *> worse than the silence it replaces.
      *> Rejected at 85 as well as 2023: the general format is a closed list in every edition of the
      *> standard, and neither WIBBLE nor WOBBLE is a reserved word at any of them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB829FC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
      *> The residue follows ORGANIZATION, not ASSIGN: since the TO phrase became the list ISO 12.4.5.1
      *> prints (kb/Work PB829 finisher), words after an ASSIGN operand are further TO operands, refused
      *> by the ISO 12.4.5.2 SR5 determination (COBOL2256), not by this closed-format rule.
           SELECT F ASSIGN TO "pb829fc.dat" ORGANIZATION IS SEQUENTIAL
               WIBBLE WOBBLE.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01 FREC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb829-assign-target-list
*> rules: [FMT-12.4.5.1, DOC-A.1-71]
*> portable: unverified
*>---
      *> kb/Work PB829 (finisher) - ISO 12.4.5.1 prints `ASSIGN [TO] {device-name-1 | literal-1} ...`, so
      *> a TO phrase with two literals is inside the general format and must PARSE; ISO 12.4.5.2 SR5
      *> ("The meaning and rules for the allowable specification of device-name-1 and the value of
      *> literal-1 are defined by the implementor") is what refuses it.  WiseOwl COBOL's determination
      *> (docs/CONFORMANCE.md section 7, DOC-A.1-71) allows one operand naming the file, or a device
      *> class (DISK or PRINTER) followed by one operand naming the file - two file names are neither,
      *> so this is COBOL2256 BY NAME.  It used to be COBOL0308, a parse error at the second literal.
      *> Rejected at every edition: the list and SR5's latitude are the same in all four.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB829AT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb829at1.dat" "pb829at2.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: w68r-pb1079-external-entry-below-2023
*> rules: [GR-12.4.5.3-1]
*> portable: unverified
*>---
*> kb/Work PB1079 - the edition floor of the positive golden
*> 2023/w68r_pb1079_external_entry_identity: the file control entry identity check
*> (ISO 14.8.4.4 -> 12.4.5.3 GR1) raises EC-EXTERNAL-FILE-MISMATCH, and the EC-EXTERNAL
*> family is new in COBOL-2023 (Annex E.2 item 9) - enabling it by >>TURN at 2002/2014
*> is COBOL0878, never a silent no-op. (At --std 85 the >>TURN directive itself is
*> refused first, COBOL0900 - pinned by the turn-directive registry row.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W68RNEG1.
       >>TURN EC-EXTERNAL-FILE-MISMATCH CHECKING ON
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "w68r-neg1.dat"
               ORGANIZATION INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS XK
               RESERVE 3 AREAS.
       DATA DIVISION.
       FILE SECTION.
       FD XF IS EXTERNAL.
       01 XREC.
           05 XK PIC X(4).
           05 XD PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RAN"
           STOP RUN.
*>--- test
*> id: pb673_external_assign_executor
*> rules: [GR-12.4.5.3-3, GR-14.9.27.4-26]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:12.4.5.3 GR3b - THE ASSIGN ... USING SOURCE IS THE EXECUTING RUNTIME ELEMENT'S.
      *> "When the USING phrase of the ASSIGN clause is specified, the file connector referenced by file-name-1
      *> is associated with a physical file identified by the content of the data item referenced by data-name-1
      *> in the runtime element that executes the OPEN, SORT, or MERGE statement."
      *>
      *> The connector here is EXTERNAL, so §2023:13.18.22.4 GR4a makes it ONE file connector for the whole run
      *> unit ("the file connector associated with this file description entry is an external file connector"),
      *> shared by BOTH describing programs - and §2023:12.4.5.3 GR1b asks of their file control entries only "A
      *> consistent specification for data-name-1, device-name-1, and literal-1 in the ASSIGN clause. The
      *> implementor shall specify the consistency rules"; it does NOT require the same data item the way GR1 i)
      *> does for FILE STATUS ("where data-name-4 shall reference the same corresponding external data item").
      *> WiseOwl COBOL's consistency rule compares the ASSIGN operand text (device class dropped, case ignored) and
      *> the USING data-name by SPELLING (docs/CONFORMANCE.md §7, DOC-A.1-72), which both entries below satisfy
      *> while each program keeps its OWN storage for FNAME.
      *>
      *> ORDER OF EVENTS: PB673A activates (registering the run-unit connector), CALLs PB673B - which activates
      *> and is therefore the LAST program to have run its file-section prologue - and only then executes the
      *> OPEN. GR3 b) names the EXECUTOR, so the physical file is the one PB673A's FNAME names.
      *>
      *> EXPECTED, derived from the rule:
      *>   OPEN=00  the association succeeds and the file is created (§2023:14.9.27.4 Table 18, OUTPUT).
      *>   CHKB=05  "pb673b.dat" - the name in the LAST ACTIVATOR's data item - was never associated, so the
      *>            OPTIONAL connector finds it absent (§2023:14.9.27.4 GR14 / §2023:9.1.13.2 GR5).
      *>   CHKA=00  "pb673a.dat" - the name in the EXECUTOR's data item - exists and holds the record.
      *>   READA=AAAAA  read back through the same EXTERNAL connector.
      *> Before kb/Work PB673 the connector held ONE installed source closure, re-installed unguarded at every
      *> activation, so PB673B's FNAME answered PB673A's OPEN: the record landed in pb673b.dat, silently.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB673A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN USING FNAME
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS EXT-ST.
           SELECT OPTIONAL CHKB ASSIGN TO "pb673b.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-CK.
           SELECT OPTIONAL CHKA ASSIGN TO "pb673a.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-CK.
       DATA DIVISION.
       FILE SECTION.
       FD  F IS EXTERNAL.
       01  F-REC PIC X(5).
       FD  CHKB.
       01  CHKB-REC PIC X(5).
       FD  CHKA.
       01  CHKA-REC PIC X(5).
       WORKING-STORAGE SECTION.
      *> §2023:12.4.5.2 SR7 - data-name-1 is an alphanumeric item, not subordinate to F's FD. It is PB673A's OWN
      *> storage: §2023:12.4.5.3 GR1b does not make it external, and GR3 b) is what decides whose is read.
       01  FNAME  PIC X(20) VALUE "pb673a.dat".
       01  WS-CK  PIC XX.
      *> §2023:12.4.5.3 GR1i + §2023:14.8.4.2 - an external connector's FILE STATUS item shall be the SAME corresponding
      *> external data item in every describing element, so this one is EXTERNAL and identically named in both.
       01  EXT-ST IS EXTERNAL PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB673B".
           OPEN OUTPUT F.
           DISPLAY "OPEN=" EXT-ST.
           MOVE "AAAAA" TO F-REC.
           WRITE F-REC.
           CLOSE F.
           OPEN INPUT CHKB.
           DISPLAY "CHKB=" WS-CK.
           CLOSE CHKB.
           OPEN INPUT CHKA.
           DISPLAY "CHKA=" WS-CK.
           CLOSE CHKA.
           OPEN INPUT F.
           READ F.
           DISPLAY "READA=" F-REC.
           CLOSE F.
           GOBACK.
       END PROGRAM PB673A.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB673B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN USING FNAME
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS EXT-ST.
       DATA DIVISION.
       FILE SECTION.
      *> §2023:13.4.5.4 GR2d - the same smallest and largest record size in every describing entry.
       FD  F IS EXTERNAL.
       01  F-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  FNAME  PIC X(20) VALUE "pb673b.dat".
       01  EXT-ST IS EXTERNAL PIC XX.
       PROCEDURE DIVISION.
       BMAIN.
      *> Activating is the whole job: this program is the LAST to run its prologue and must NOT thereby become
      *> the one whose FNAME the caller's OPEN reads.
           GOBACK.
       END PROGRAM PB673B.
*>--- test
*> id: pb673_recursive_assign_linage
*> rules: [GR-12.4.5.3-3, GR-14.9.27.4-26]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:12.4.5.3 GR3b and §2023:13.18.34.4 GR6b - THE OPERANDS BELONG TO THE ACTIVATION THAT
      *> EXECUTES THE STATEMENT, not to the last one that ran its prologue. The connector of a RECURSIVE,
      *> non-INITIAL program is UNIT-SCOPED last-used state (§2023:8.6.4 "one copy of the item is available in a run
      *> unit"; §2023:14.6.2.3.3), so ONE connector serves every activation while LOCAL-STORAGE is allocated afresh
      *> for each (§2023:8.6.4) - which makes "whose data item?" observable.
      *>
      *> §2023:13.18.34.4 GR6b: "If a data-name is specified, the value is the content of the data item referenced
      *> by the associated data-name at the following times when the indicated statement references the
      *> associated file: 1. At the completion of an OPEN statement with the OUTPUT phrase." That statement is
      *> executed by depth 1, AFTER depth 2 has returned.
      *>
      *> EXPECTED, derived from the rules (depth 1's LOCAL-STORAGE: page size 4, footing start 3, file
      *> "pb673o.dat"; depth 2's: page size 9, footing start 9, file "pb673i.dat"):
      *>   OPEN=00   the association is made with depth 1's LS-NAME.
      *>   §2023:13.18.34.4 GR7d sets LINAGE-COUNTER to one at the OPEN OUTPUT; each WRITE AFTER ADVANCING 1 LINE
      *>   increments it by one (GR7 c) 2.), so the counters observed after the two writes are 02 and 03.
      *>   EOP=N LC=02  counter 2 is below the footing start 3 - no end-of-page (§2023:14.9.51.4 GR26).
      *>   EOP=Y LC=03  §2023:14.9.51.4 GR26b: "the execution of the WRITE statement causes printing or spacing
      *>                within the footing area of a page body ... when the associated LINAGE-COUNTER is equal
      *>                to or exceeds the current value of the footing start and is less than the page size" -
      *>                3 >= 3 and 3 < 4.  (Neither write reaches the page size, so GR26 a) never applies and
      *>                this golden does not depend on the GR26 a)/b) boundary at counter = page size, which
      *>                LinageConformanceTests pins.)
      *>   CHKI=05   "pb673i.dat" - depth 2's name - was never associated, so it is absent.
      *>   CHKO=00   "pb673o.dat" - depth 1's name - holds the output.
      *> Before kb/Work PB673 the connector held one installed source closure and one installed LINAGE evaluator
      *> closure, both re-installed unguarded at every activation, so depth 2's returned activation answered
      *> depth 1's OPEN: the wrong file, and a page model with no footing area in reach (EOP=N twice).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB673RC RECURSIVE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN USING LS-NAME
               FILE STATUS IS FS.
           SELECT OPTIONAL CHKI ASSIGN TO "pb673i.dat"
               FILE STATUS IS CK.
           SELECT OPTIONAL CHKO ASSIGN TO "pb673o.dat"
               FILE STATUS IS CK.
       DATA DIVISION.
       FILE SECTION.
      *> §2023:13.18.34.3 SR2 - the LINAGE operands are elementary unsigned numeric integer items; nothing confines
      *> them to WORKING-STORAGE, and LOCAL-STORAGE is what makes the per-activation reading observable.
       FD  PRT LINAGE IS LS-BODY LINES WITH FOOTING AT LS-FOOT.
       01  PRT-REC PIC X(2).
       FD  CHKI.
       01  CHKI-REC PIC X(2).
       FD  CHKO.
       01  CHKO-REC PIC X(2).
       WORKING-STORAGE SECTION.
      *> A RECURSIVE program's WORKING-STORAGE is static (§2023:13.5.4 GR1), so DEPTH counts activations.
       01  FS    PIC XX.
       01  CK    PIC XX.
       01  DEPTH PIC 9 VALUE 0.
       01  EOPF  PIC X.
       01  LCD   PIC 99.
       LOCAL-STORAGE SECTION.
       01  LS-NAME PIC X(20) VALUE "pb673i.dat".
       01  LS-BODY PIC 99 VALUE 09.
       01  LS-FOOT PIC 99 VALUE 09.
       PROCEDURE DIVISION.
       MAIN.
           ADD 1 TO DEPTH
           IF DEPTH = 1
               MOVE "pb673o.dat" TO LS-NAME
               MOVE 4 TO LS-BODY
               MOVE 3 TO LS-FOOT
      *>       Depth 2 runs its prologue with the LOCAL-STORAGE VALUE clauses above and returns; its storage is
      *>       gone, and nothing it did may reach depth 1's OPEN.
               CALL "PB673RC"
               OPEN OUTPUT PRT
               DISPLAY "OPEN=" FS
               PERFORM 2 TIMES
                   MOVE "XX" TO PRT-REC
                   MOVE "N" TO EOPF
                   WRITE PRT-REC AFTER ADVANCING 1 LINE
                       AT END-OF-PAGE MOVE "Y" TO EOPF
                   END-WRITE
                   MOVE LINAGE-COUNTER OF PRT TO LCD
                   DISPLAY "EOP=" EOPF " LC=" LCD
               END-PERFORM
               CLOSE PRT
               OPEN INPUT CHKI
               DISPLAY "CHKI=" CK
               CLOSE CHKI
               OPEN INPUT CHKO
               DISPLAY "CHKO=" CK
               CLOSE CHKO
           END-IF
           GOBACK.
       END PROGRAM PB673RC.
*>--- test
*> id: pb746-assign-using-below-2002
*> rules: [GR-12.4.5.3-3, GR-14.9.27.4-26]
*> portable: unverified
*>---
      *> The USING phrase of the ASSIGN clause (dynamic file assignment, ISO §2023:9.1.21 / §2023:12.4.5.3 GR3b) is a
      *> COBOL-2002 introduction, on BOTH arms of the clause (kb/Work PB746):
      *>   cite.py --check 9.1.21 "Dynamic file assignment allows the user to defer until runtime the association
      *>     between a file connector and a physical file" -> OK §2023:9.1.21
      *> EDITION, DERIVED (constructs row assign-using-2002, VCR row 7.27): Annex E never names the phrase, so it
      *> predates 2023; GnuCOBOL's per-standard dialect files date it at 2002 (cobol85.conf
      *> assign-using-variable: unconformable, cobol2002.conf: ok) and cobc 3.2 -std=cobol85 refuses it.
      *> Below 2002 each arm draws COBOL0900 naming the phrase: the TO ... USING tail (DYNA) and the bare
      *> ASSIGN USING (DYNB). ASSIGN TO literal-1 alone (CHK) is COBOL-85 and draws nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB746N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DYNA ASSIGN TO "pb746a.dat" USING WS-NAME
               ORGANIZATION IS SEQUENTIAL.
           SELECT DYNB ASSIGN USING WS-NAME
               ORGANIZATION IS SEQUENTIAL.
           SELECT CHK ASSIGN TO "pb746c.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  DYNA.
       01  DYNA-REC PIC X(5).
       FD  DYNB.
       01  DYNB-REC PIC X(5).
       FD  CHK.
       01  CHK-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-NAME PIC X(20) VALUE "pb746b.dat".
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: pb1097_sort_merge_assign_using_content
*> rules: [GR-12.4.5.3-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:12.4.5.3 GR3b and the implementor's content rule DOC-A.1-73 (Annex A.1 item 73; §2023:12.4.5.3 GR4) -
      *> a sort-merge file's ASSIGN USING content is checked at EVERY SORT and MERGE, exactly as at every OPEN.
      *> GR3: "The association occurs at the time of execution of an OPEN, SORT, or MERGE statement that referenced
      *> file-name-1", and "If the association cannot be made because the content of the data item referenced by
      *> data-name-1 is not consistent with the specification for device-name-1 or literal-1, the OPEN, SORT, or
      *> MERGE statement is unsuccessful." DOC-A.1-73 makes content that is empty after the space removal, or that
      *> carries a character below U+0020, inconsistent. §2023:3.176: an unsuccessful execution is one that "does not
      *> result in the execution of all the operations specified by that statement" - so a SORT or MERGE whose sort
      *> file cannot be associated releases nothing, sequences nothing and writes nothing. The GIVING file is the
      *> witness: it is created only by an implicit OPEN OUTPUT that the terminated statement never reaches.
      *>
      *> WHY EACH ARM CAN FAIL on its own:
      *>   ARM 1 - SORT ... USING ... GIVING, all-spaces content: if the statement ran, OUTF would exist (CHK=00).
      *>   ARM 2 - SORT with INPUT and OUTPUT PROCEDURE, a control character in the content: if the statement ran,
      *>           the input procedure would set IP and the output procedure OP.
      *>   ARM 3 - content with leading and trailing spaces around a real name is VALID (DOC-A.1-73: the spaces are
      *>           removed), so the same SORT runs and OUTF holds the two records in key order - the negative arms
      *>           cannot pass by the SORT simply never working.
      *>   ARM 4 - MERGE, all-spaces content: the MERGE is terminated too, OUTF is not created.
      *>   ARM 5 - MERGE with valid content runs and OUTF holds the merged records in key order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1097SM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT ASSIGN USING WS-N.
           SELECT INF ASSIGN TO "pb1097in.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT INF2 ASSIGN TO "pb1097in2.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT INF3 ASSIGN TO "pb1097in3.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT OUTF ASSIGN TO "pb1097out.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT OPTIONAL CHK ASSIGN TO "pb1097out.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-C.
       DATA DIVISION.
       FILE SECTION.
       SD  SRT.
       01  SRT-REC PIC X(3).
       FD  INF.
       01  INF-REC PIC X(3).
       FD  INF2.
       01  INF2-REC PIC X(3).
       FD  INF3.
       01  INF3-REC PIC X(3).
       FD  OUTF.
       01  OUT-REC PIC X(3).
       FD  CHK.
       01  CHK-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-N   PIC X(16) VALUE SPACES.
       01  WS-C   PIC XX.
       01  WS-IP  PIC 9 VALUE 0.
       01  WS-OP  PIC 9 VALUE 0.
       01  WS-EOF PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M-1.
      *> The unsorted input for SORT, and the two pre-sorted inputs MERGE requires (§2023:14.9.24.2 general format: USING file-name-2 {file-name-3} ... - two or more files).
           OPEN OUTPUT INF.
           MOVE "BBB" TO INF-REC.
           WRITE INF-REC.
           MOVE "AAA" TO INF-REC.
           WRITE INF-REC.
           CLOSE INF.
           OPEN OUTPUT INF2.
           MOVE "AAA" TO INF2-REC.
           WRITE INF2-REC.
           MOVE "CCC" TO INF2-REC.
           WRITE INF2-REC.
           CLOSE INF2.
           OPEN OUTPUT INF3.
           MOVE "BBB" TO INF3-REC.
           WRITE INF3-REC.
           MOVE "DDD" TO INF3-REC.
           WRITE INF3-REC.
           CLOSE INF3.
           PERFORM CLEAN-OUT.
      *> ARM 1.
           MOVE SPACES TO WS-N.
           SORT SRT ON ASCENDING KEY SRT-REC USING INF GIVING OUTF.
           OPEN INPUT CHK.
           DISPLAY "ARM1 CHK=" WS-C.
           CLOSE CHK.
      *> ARM 2.
           MOVE SPACES TO WS-N.
           MOVE X"01" TO WS-N (1:1).
           SORT SRT ON ASCENDING KEY SRT-REC
               INPUT PROCEDURE IS IP
               OUTPUT PROCEDURE IS OP.
           DISPLAY "ARM2 IP=" WS-IP " OP=" WS-OP.
      *> ARM 3.
           MOVE "  pb1097w.dat  " TO WS-N.
           SORT SRT ON ASCENDING KEY SRT-REC USING INF GIVING OUTF.
           PERFORM SHOW-OUT.
           DISPLAY "ARM3 done".
      *> ARM 4.
           PERFORM CLEAN-OUT.
           MOVE SPACES TO WS-N.
           MERGE SRT ON ASCENDING KEY SRT-REC USING INF2 INF3 GIVING OUTF.
           OPEN INPUT CHK.
           DISPLAY "ARM4 CHK=" WS-C.
           CLOSE CHK.
      *> ARM 5.
           MOVE "pb1097m.dat" TO WS-N.
           MERGE SRT ON ASCENDING KEY SRT-REC USING INF2 INF3 GIVING OUTF.
           PERFORM SHOW-OUT.
           DISPLAY "ARM5 done".
           PERFORM CLEAN-OUT.
           GOBACK.
       CLEAN-OUT.
           DELETE FILE OUTF.
       SHOW-OUT.
           OPEN INPUT CHK.
           DISPLAY "CHK=" WS-C.
           MOVE 0 TO WS-EOF.
           PERFORM UNTIL WS-EOF = 1
               READ CHK
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END DISPLAY "REC=" CHK-REC
               END-READ
           END-PERFORM.
           CLOSE CHK.
       IP SECTION.
       IP-1.
           MOVE 1 TO WS-IP.
           MOVE "AAA" TO SRT-REC.
           RELEASE SRT-REC.
       OP SECTION.
       OP-1.
           MOVE 1 TO WS-OP.
           RETURN SRT AT END CONTINUE END-RETURN.
END PROGRAM PB1097SM.
*>--- test
*> id: pb699-relative-key-required-entry-only
*> rules: [SR-12.4.5.2-10]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.2 SR10 - "The RELATIVE clause shall be specified if the DYNAMIC or RANDOM
*> phrase of the ACCESS clause is specified." THE CITATION IS THE POINT: this rejection used to cite
*> "12.4.5.13 - required for random/dynamic access", and 12.4.5.13 has no syntax rules at all (they
*> are in 12.4.5.13.3, and none of the three requires the clause); the 12.4.5.1 Format 2 diagram
*> BRACKETS the RELATIVE KEY clause, so the format does not require it either. SR10 is the one
*> sentence that does. Entry-only: no verb names the file (kb/Work PB699).
IDENTIFICATION DIVISION.
PROGRAM-ID. P699LKR.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RLF ASSIGN TO "p699lkr.dat"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS RANDOM.
DATA DIVISION.
FILE SECTION.
FD RLF.
01 RL-REC PIC X(8).
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT RLF
    CLOSE RLF
    STOP RUN.
*>--- test
*> id: pb773-record-delimiter-on-indexed-file
*> rules: [SR-12.4.5.2-11]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.2 SR11 sentence 1 - "Format 3 shall be specified only for a sequential file or
*> a report file." The RECORD DELIMITER clause is printed in 12.4.5.1 Format 3 (sequential) ALONE
*> (Format 1, the indexed format, prints no such clause), so an entry that writes it specifies Format 3
*> - and here the same entry says ORGANIZATION IS INDEXED. The mirror of SR8/SR9's first sentences,
*> except that no KEY clause is involved (kb/Work PB773), so the rule has its own code, COBOL2912,
*> rather than the key-clause band COBOL0863.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB773IXRD.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "pb773ixrd.dat"
        ORGANIZATION IS INDEXED
        RECORD KEY IS IX-KEY
        RECORD DELIMITER IS STANDARD-1.
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KEY PIC X(5).
   05 IX-DATA PIC X(5).
PROCEDURE DIVISION.
MAIN.
    DISPLAY "UNREACHED"
    STOP RUN.
