*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: open-reversed
*> rules: [FMT-14.9.27.2]
*> portable: unverified
*>---
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGOR01.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "negor01" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(10).
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT F REVERSED.
    CLOSE F.
    STOP RUN.
*>--- test
*> id: pb236-open-undeclared-file
*> rules: [FMT-14.9.27.2]
*> portable: unverified
*>---
*> kb/Work PB236 - OPEN's general format (ISO 14.9.27.2) writes the operand as file-name-1, and ISO 8.4.2.1
*> fixes what a name must do: "In order to use a resource, a statement shall contain a reference that uniquely
*> identifies that resource." NOSUCH identifies no file connector, so it identifies no resource.
*> SEVEN binder sites - UNLOCK, OPEN, CLOSE, READ, DELETE, DELETE FILE, START - each wrote its own
*> FilesByName.TryGetValue and its own unreported BoundUnsupported. They now share one resolution step, and
*> the diagnostic is the EXISTING undefined-reference descriptor rather than an eighth spelling of it.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB236OPENUND.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-X PIC X(5).
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT NOSUCH.
    STOP RUN.
*>--- test
*> id: pb316_open_group_scope
*> rules: [GR-14.9.27.4-20, GR-14.9.27.4-22, GR-14.9.27.4-23, GR-14.9.27.4-24, FMT-14.9.27.2]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB316OPNGRP.
      *> kb/Work PB316 - the OPEN statement's general format (ISO
      *> 14.9.27.2) has TWO nested brace pairs. The OUTER pair encloses
      *> the whole group
      *>     {open-mode} [sharing-phrase] [retry-phrase]
      *>                                {file-name-1 [WITH NO REWIND]} ...
      *> and carries its own trailing ellipsis, so the sharing- and
      *> retry-phrases sit INSIDE the repeated group, beside the open mode
      *> and the file-names they govern - confirmed against the printed
      *> page, not only the transcription.
      *>
      *> 14.9.27.4 GR20 then fixes the semantics: "If more than one
      *> file-name is specified in an OPEN statement, the result of
      *> executing this OPEN statement is the same as if a separate OPEN
      *> statement had been written for each file-name in the same order
      *> as specified in the OPEN statement. These separate OPEN
      *> statements would each have the same open mode specification, the
      *> sharing-phrase, retry-phrase, and REWIND phrase as specified in
      *> the OPEN statement." The open mode in that list is unarguably
      *> per group - a multi-group OPEN exists to open files in differing
      *> modes - so the phrases listed beside it are per group too.
      *> 14.9.27.4 GR23 bounds the other direction: "If there is no
      *> SHARING phrase on the OPEN statement, then file sharing is
      *> completely specified in the file control entry."
      *>
      *> THE SHAPE OF THE TEST: every arbitration below is written TWICE -
      *> once as separate OPEN statements (GR20's own reference form) and
      *> once as one statement with the same groups - and the two forms
      *> shall print the same statuses. That is GR20 asserted directly,
      *> and it does not depend on any implementor-defined default.
      *>
      *> RE-TRUED BY kb/Work PB321 (landing train 9). REF-A / ONE-A read
      *> '00' when this golden was written, because an OPEN of a file
      *> carrying no SHARING and no LOCK MODE clause was not arbitrated
      *> against the physical-file registry at all - so F-SEED, open on
      *> pb316grp.dat, was INVISIBLE to F-A's arbitration. PB321 made
      *> 14.9.27.4 Table 19 arbitrate EVERY open, and 9.1.15 is explicit
      *> for the sharing-with-no-other row: "Associating this file
      *> connector with the physical file will be unsuccessful if the
      *> physical file is currently open through other file connectors."
      *> F-A declares SHARING WITH NO OTHER and F-SEED holds the physical
      *> file open, so '61' (9.1.13.9 item 1) is the conforming answer and
      *> the old '00' was the hole. GR20's assertion is untouched: the two
      *> forms still agree, now at '61'.
      *>
      *> WHAT PARTS (1) AND (2) PIN, AND WHERE THE RETRY PHRASE'S SCOPE IS
      *> ASSERTED INSTEAD (kb/Work PB675): with every open arbitrated,
      *> parts (1) and (2) do not DISCRIMINATE a leak of F-E's RETRY
      *> phrase into F-SEED's group, and nothing a COBOL program can print
      *> does. A leaked retry would route F-SEED through the
      *> phrase-bearing runtime entry, which registers it with the same
      *> UNDETERMINED sharing mode and the same no-lock posture an
      *> unregistered connector already arbitrates under, and a RETRY
      *> phrase changes no status within one run unit (every form lands
      *> the conflict's own '61', as the case pb142_retry_conflict_class_ec
      *> shows). Parts (1) and (2) therefore pin only GR20's equivalence of
      *> the two written forms. The scope of the retry-phrase, like that of
      *> the sharing-phrase, is asserted on the bound tree, where the
      *> defect lived, by OpenGroupScopeDriftTests (unit): its theory binds
      *> multi-group OPEN statements and requires each file-name's entry to
      *> carry the retry-phrase and sharing-phrase of its own group only.
      *> Parts (3)
      *> and (4) (the SHARING phrase) and part (5) (SR8, at compile time)
      *> still discriminate their leaks here.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
      *> Three connectors on ONE physical file. F-SEED carries neither a
      *> SHARING clause nor a LOCK MODE clause; F-A declares SHARING WITH
      *> NO OTHER; F-E declares SHARING WITH READ ONLY.
           SELECT F-SEED ASSIGN TO "pb316grp.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SEED-ST.
           SELECT F-A ASSIGN TO "pb316grp.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH NO OTHER
               FILE STATUS IS A-ST.
           SELECT F-B ASSIGN TO "pb316grp.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               FILE STATUS IS B-ST.
           SELECT F-E ASSIGN TO "pb316grp.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH READ ONLY
               FILE STATUS IS E-ST.
      *> Two connectors on their own files, for the SR8 half. F-C carries
      *> NEITHER a SHARING clause NOR a LOCK MODE clause, so it is the
      *> file 14.9.27.3 SR8 would reject if a sibling group's ALL phrase
      *> reached it.
           SELECT F-C ASSIGN TO "pb316gc.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS C-ST.
           SELECT F-D ASSIGN TO "pb316gd.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               FILE STATUS IS D-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F-SEED.
       01 SEED-REC PIC X(5).
       FD F-A.
       01 A-REC PIC X(5).
       FD F-B.
       01 B-REC PIC X(5).
       FD F-E.
       01 E-REC PIC X(5).
       FD F-C.
       01 C-REC PIC X(5).
       FD F-D.
       01 D-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 SEED-ST PIC XX.
       01 A-ST    PIC XX.
       01 B-ST    PIC XX.
       01 E-ST    PIC XX.
       01 C-ST    PIC XX.
       01 D-ST    PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F-SEED.
           MOVE "AAAAA" TO SEED-REC.
           WRITE SEED-REC.
           CLOSE F-SEED.
      *> ------------------------------------------------------------
      *> (1) THE RETRY PHRASE is nested in the same repeated group as the
      *> sharing phrase, so it is scoped the same way. Its leak is not a
      *> status of its own (see the header: the scope assertion is the
      *> unit witness's), so this part pins GR20's reference form only:
      *> F-SEED, whose group carries no phrase and whose file control
      *> entry specifies no sharing, then a retry group on F-E, then an
      *> OPEN of the no-other connector F-A while F-SEED is still open.
           OPEN INPUT F-SEED.
           OPEN INPUT RETRY 2 TIMES F-E.
           CLOSE F-E.
           OPEN INPUT F-A.
           DISPLAY "REF-S=" SEED-ST " REF-E=" E-ST " REF-A=" A-ST.
           CLOSE F-A.
           CLOSE F-SEED.
      *> (2) The same two groups as ONE statement. GR20 requires all
      *> three statuses to match (1) exactly: F-SEED's group carries
      *> neither phrase, so by GR23 its sharing stays whatever its file
      *> control entry gives it - which is what (1) measured - and F-E's
      *> RETRY phrase shall not reach it (asserted on the bound tree by
      *> the unit witness named in the header).
           OPEN INPUT F-SEED INPUT RETRY 2 TIMES F-E.
           CLOSE F-E.
           OPEN INPUT F-A.
           DISPLAY "ONE-S=" SEED-ST " ONE-E=" E-ST " ONE-A=" A-ST.
           CLOSE F-A.
           CLOSE F-SEED.
      *> ------------------------------------------------------------
      *> (3) THE SHARING PHRASE, GR20's reference form: one OPEN
      *> statement per file-name. F-A opens under its own file control
      *> SHARING WITH NO OTHER; F-B then requests SHARING WITH ALL OTHER
      *> in the INPUT mode against that existing no-other connector,
      *> which Table 19 (row SHARING WITH ALL OTHER / INPUT, column
      *> "sharing with no other") makes an "Unsuccessful open" - I-O
      *> status '61', 9.1.13.9 item 1. F-B is therefore NOT open and is
      *> not closed. These two parts come LAST among the shared-file
      *> parts precisely because a compiler that leaks the phrase leaves
      *> F-B open, and nothing after them may depend on that.
           OPEN INPUT F-A.
           OPEN INPUT SHARING WITH ALL OTHER F-B.
           DISPLAY "REF-A2=" A-ST " REF-B=" B-ST.
           CLOSE F-A.
      *> (4) The SAME two groups written as ONE statement. GR20 requires
      *> the identical result: F-A's group carries no sharing phrase, so
      *> by GR23 its sharing is still completely specified in its file
      *> control entry, and F-B's ALL OTHER stays inside F-B's group.
           OPEN INPUT F-A INPUT SHARING WITH ALL OTHER F-B.
           DISPLAY "ONE-A2=" A-ST " ONE-B=" B-ST.
           CLOSE F-A.
      *> ------------------------------------------------------------
      *> (5) 14.9.27.3 SR8 is a per-group rule for the same reason: "if
      *> the sharing phrase is omitted from the OPEN statement and the
      *> ALL phrase is specified in the SHARING clause of the file
      *> control entry for file-name-1 or if the ALL phrase is specified
      *> on the OPEN statement, the LOCK MODE clause shall be specified
      *> in the file control entry for file-name-1". F-C's group carries
      *> no sharing phrase and F-C's file control entry carries no
      *> SHARING clause, so neither antecedent holds for F-C and its
      *> missing LOCK MODE clause is legal. The ALL phrase belongs to
      *> F-D's group alone. Both orderings are the same repeated group
      *> and shall compile alike - this program compiling IS that
      *> assertion.
           OPEN OUTPUT SHARING WITH ALL OTHER F-D OUTPUT F-C.
           DISPLAY "FWD-D=" D-ST " FWD-C=" C-ST.
           CLOSE F-D.
           CLOSE F-C.
           OPEN OUTPUT F-C OUTPUT SHARING WITH ALL OTHER F-D.
           DISPLAY "REV-C=" C-ST " REV-D=" D-ST.
           CLOSE F-C.
           CLOSE F-D.
           GOBACK.
END PROGRAM PB316OPNGRP.
*>--- test
*> id: pb322_clauseless_reader_sees_record_lock
*> rules: [GR-14.9.27.4-23, DOC-A.1-131]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB322CLR.
      *> kb/Work PB322 determination A with PB669. A connector with NO
      *> SHARING clause, NO LOCK MODE clause and no phrase is the
      *> implementor-defined case of 9.1.15 / 14.9.27.4 GR23 and of
      *> 12.4.5.9.4 GR1 b) 2. This compiler's defaults for it
      *> (docs/CONFORMANCE.md DOC-A.1-131 and DOC-A.1-153) are: OPEN
      *> INPUT establishes SHARING WITH READ ONLY, and the connector
      *> SETS no record lock. Table 19 (14.9.27.4) admits a READ ONLY
      *> input request beside a connector that declared SHARING WITH ALL
      *> OTHER in the input mode, and 9.1.16 then applies to the pair:
      *> "While locked by a given file connector, a record is not
      *> accessible to another file connector in the same or a different
      *> run unit, except by the execution of a READ statement with the
      *> IGNORING LOCK phrase." The clause-less reader therefore SEES the
      *> lock F-A set, though it set none itself.
      *> EXPECTED VALUES, COMPUTED FROM THE RULES:
      *>   OPENA, OPENB '00' - Table 19, request READ ONLY/input vs
      *>          existing ALL OTHER/input: Normal open (and F-A's own
      *>          ALL OTHER/input request vs nothing).
      *>   READA  '00' ALPHA - READ WITH LOCK under MANUAL locking sets
      *>          the lock (12.4.5.9.4 GR5; ALL OTHER keeps record locks
      *>          in effect, 9.1.15 3).
      *>   READB  '51' - 14.9.30.4 GR9 with no RETRY phrase is the record
      *>          operation conflict condition (9.1.13.8 item 1).
      *>   IGNB   '00' ALPHA - 14.9.30.4 GR12.
      *>   READB2 '00' BRAVO - GR9 names the record IDENTIFIED for
      *>          access; record 2 is not locked.
      *>   AFTER  '00' ALPHA - 14.9.47 GR1: UNLOCK releases F-A's locks.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-A ASSIGN TO "pb322clr.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS A-KEY
               FILE STATUS IS A-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F-B ASSIGN TO "pb322clr.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS B-KEY
               FILE STATUS IS B-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F-A.
       01 A-REC PIC X(5).
       FD F-B.
       01 B-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 A-KEY PIC 9(4).
       01 B-KEY PIC 9(4).
       01 A-ST  PIC XX.
       01 B-ST  PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F-B.
           MOVE 1 TO B-KEY. MOVE "ALPHA" TO B-REC. WRITE B-REC.
           MOVE 2 TO B-KEY. MOVE "BRAVO" TO B-REC. WRITE B-REC.
           CLOSE F-B.
           OPEN INPUT F-A. DISPLAY "OPENA=" A-ST.
           OPEN INPUT F-B. DISPLAY "OPENB=" B-ST.
           MOVE 1 TO A-KEY. READ F-A WITH LOCK.
           DISPLAY "READA=" A-ST " " A-REC.
           MOVE 1 TO B-KEY. READ F-B.
           DISPLAY "READB=" B-ST.
           MOVE 1 TO B-KEY. READ F-B IGNORING LOCK.
           DISPLAY "IGNB=" B-ST " " B-REC.
           MOVE 2 TO B-KEY. READ F-B.
           DISPLAY "READB2=" B-ST " " B-REC.
           UNLOCK F-A.
           MOVE 1 TO B-KEY. READ F-B.
           DISPLAY "AFTER=" B-ST " " B-REC.
           CLOSE F-A. CLOSE F-B.
           GOBACK.
END PROGRAM PB322CLR.
*>--- test
*> id: pb322_default_sharing_by_open_mode
*> rules: [GR-14.9.27.4-4, GR-14.9.27.4-18, GR-14.9.27.4-23, DOC-A.1-77, DOC-A.1-131]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB322DSH.
      *> kb/Work PB322 determination A (Annex A.1 items 77 and 131).
      *> ISO 9.1.15: "If no specification is made in either location, the
      *> implementor defines the sharing mode in which the file is
      *> opened"; 14.9.27.4 GR23 sends an OPEN with no SHARING phrase and
      *> no SHARING clause to the same implementor choice. WiseOwl COBOL
      *> establishes one of 9.1.15's own three modes from the OPEN's mode
      *> (docs/CONFORMANCE.md DOC-A.1-77 and DOC-A.1-131): OPEN INPUT is
      *> SHARING WITH READ ONLY and OPEN OUTPUT, I-O and EXTEND are
      *> SHARING WITH NO OTHER. Table 19 (14.9.27.4) then arbitrates
      *> every other connector against that mode, so each status below
      *> is the printed cell, not a choice made here:
      *>   READ ONLY input request vs existing READ ONLY input: normal.
      *>   NO OTHER (I-O/EXTEND/OUTPUT) request vs ANY existing: 61.
      *>   READ ONLY input request vs a NO OTHER holder: 61 (9.1.15 1:
      *>   exclusive access).
      *> A refused OPEN leaves the connector closed (14.9.27.4 GR25), so
      *> the program does not CLOSE it.
      *> Three clause-less SELECTs share one file (the DOC-A.1-131
      *> example); F-L carries only a LOCK MODE clause, which 9.1.15
      *> does not treat as a sharing specification, so it gets the same
      *> default.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-SEED ASSIGN TO "pb322dsh.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SEED-ST.
           SELECT F-A ASSIGN TO "pb322dsh.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS A-ST.
           SELECT F-B ASSIGN TO "pb322dsh.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS B-ST.
           SELECT F-C ASSIGN TO "pb322dsh.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS C-ST.
           SELECT F-L ASSIGN TO "pb322dsh.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               FILE STATUS IS L-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F-SEED.
       01 SEED-REC PIC X(5).
       FD F-A.
       01 A-REC PIC X(5).
       FD F-B.
       01 B-REC PIC X(5).
       FD F-C.
       01 C-REC PIC X(5).
       FD F-L.
       01 L-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 SEED-ST PIC XX.
       01 A-ST    PIC XX.
       01 B-ST    PIC XX.
       01 C-ST    PIC XX.
       01 L-ST    PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F-SEED.
           DISPLAY "SEED-OUT=" SEED-ST.
           MOVE "AAAAA" TO SEED-REC.
           WRITE SEED-REC.
           CLOSE F-SEED.
      *> (1) Readers share: two clause-less OPEN INPUTs are both READ
      *> ONLY, and an updater or writer is refused beside them.
           OPEN INPUT F-A.
           OPEN INPUT F-B.
           DISPLAY "A-IN=" A-ST " B-IN=" B-ST.
           OPEN I-O F-C.
           DISPLAY "C-IO=" C-ST.
           OPEN EXTEND F-C.
           DISPLAY "C-EXT=" C-ST.
           OPEN OUTPUT F-C.
           DISPLAY "C-OUT=" C-ST.
           CLOSE F-B.
           CLOSE F-A.
      *> (2) A clause-less updater has the file to itself: it is open
      *> I-O, so any other OPEN, in any mode, is refused.
           OPEN I-O F-A.
           DISPLAY "A-IO=" A-ST.
           OPEN INPUT F-B.
           DISPLAY "B-IN2=" B-ST.
           OPEN I-O F-C.
           DISPLAY "C-IO2=" C-ST.
           CLOSE F-A.
      *> (3) The LOCK MODE clause alone does not specify sharing: F-L
      *> opens READ ONLY for INPUT beside a clause-less reader, and NO
      *> OTHER (refused beside one) for I-O.
           OPEN INPUT F-A.
           OPEN INPUT F-L.
           DISPLAY "L-IN=" L-ST.
           CLOSE F-L.
           OPEN I-O F-L.
           DISPLAY "L-IO=" L-ST.
           CLOSE F-A.
      *> (4) After the readers close the file is free again: the mode
      *> lasts for the duration of the OPEN (9.1.15), not longer.
           OPEN I-O F-L.
           DISPLAY "L-IO2=" L-ST.
           CLOSE F-L.
           OPEN INPUT F-B.
           DISPLAY "B-IN3=" B-ST.
           CLOSE F-B.
      *> (5) OPEN OUTPUT with the file free: 00, and the successful
      *> execution creates the file with no records (14.9.27.4 GR18), so
      *> the first READ through another connector is at end ('10').
           OPEN OUTPUT F-C.
           DISPLAY "C-OUT2=" C-ST.
           CLOSE F-C.
           OPEN INPUT F-A.
           READ F-A AT END DISPLAY "EMPTY=" A-ST END-READ.
           CLOSE F-A.
           GOBACK.
END PROGRAM PB322DSH.
*>--- test
*> id: pb1880_report_file_optional_open_extend
*> rules: [GR-14.9.27.4-7, GR-9.1.13.2-4, GR-9.1.13.6-5]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:9.1.13.2 item 4 a): "For an OPEN statement, it is successfully executed but the file is described as
      *> optional and the physical file is not present at the time the OPEN statement is executed. If the open mode is I-O
      *> or extend, the physical file has been created." - the I-O status is 05. §2023:9.1.13.6 GR5: "I-O status = 35. A
      *> permanent error exists because an OPEN statement with the INPUT, I-O, or EXTEND phrase is attempted on a file that
      *> is not described as optional and the physical file is not present." A report file is a file like any other for
      *> these two rules (its OPEN takes only OUTPUT or EXTEND, §2023:14.9.27.3 SR1), and the OPTIONAL flag is exactly what the
      *> report-file registration hands the runtime (kb/Work PB1880: ReportFileRegistrationEmitterTests pins the emitted
      *> text; this program witnesses the behaviour):
      *>   RPT  not OPTIONAL, the physical file absent, OPEN EXTEND -> '35'; the connector stays closed, so the CLOSE that
      *>        follows is the logic error '42' (§2023:9.1.13.7 GR2) and no file is created.
      *>   RPO  OPTIONAL, absent, OPEN EXTEND -> '05' and the file has been created; the report is written, closed ('00'),
      *>        and a second OPEN EXTEND over the now-present file is a plain '00' (item 1) that appends.
      *> Both are answered with FILE STATUS, so the fatal '35' does not end the program (docs/CONFORMANCE.md DOC-A.1-103).
      *> The OPTIONAL file is read back through a line sequential description of the same file, blank lines skipped (the
      *> vertical placement of a group is a separate question, kb/Work PB484): the first extend wrote "E=1", the second "E=2".
      *> WHY EACH LEG CAN FAIL: an optional argument dropped or inverted in the report-file arm would answer '35' for RPO and
      *> '05' for RPT, and a '05' that did not create the file would lose "E=1" at the second OPEN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1880RO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1880ro-absent.rpt"
               FILE STATUS IS FS.
           SELECT OPTIONAL RPO ASSIGN TO "pb1880ro-opt.rpt"
               FILE STATUS IS FS2.
           SELECT RBACK ASSIGN TO "pb1880ro-opt.rpt"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-X.
       FD RPO REPORT IS R-Y.
       FD RBACK.
       01 RB-REC PIC X(30).
       WORKING-STORAGE SECTION.
       01 FS     PIC XX.
       01 FS2    PIC XX.
       01 WS-N   PIC 9 VALUE 1.
       01 WS-EOF PIC 9 VALUE 0.
       REPORT SECTION.
       RD R-X PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3 LAST DETAIL 15.
       01 DET-X TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "X=".
       RD R-Y PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3 LAST DETAIL 15.
       01 DET-Y TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "E=".
          02 COLUMN 3 PIC 9 SOURCE IS WS-N.
       PROCEDURE DIVISION.
       MAIN.
           OPEN EXTEND RPT.
           DISPLAY "RPT-ABSENT " FS.
           CLOSE RPT.
           DISPLAY "RPT-CLOSE " FS.
           OPEN EXTEND RPO.
           DISPLAY "RPO-ABSENT " FS2.
           INITIATE R-Y.
           GENERATE DET-Y.
           TERMINATE R-Y.
           CLOSE RPO.
           DISPLAY "RPO-CLOSE-1 " FS2.
           MOVE 2 TO WS-N.
           OPEN EXTEND RPO.
           DISPLAY "RPO-PRESENT " FS2.
           INITIATE R-Y.
           GENERATE DET-Y.
           TERMINATE R-Y.
           CLOSE RPO.
           DISPLAY "RPO-CLOSE-2 " FS2.
           OPEN INPUT RBACK.
           PERFORM UNTIL WS-EOF = 1
               READ RBACK
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END
                       IF RB-REC NOT = SPACES
                           DISPLAY RB-REC
                       END-IF
               END-READ
           END-PERFORM.
           CLOSE RBACK.
           GOBACK.
END PROGRAM PB1880RO.
*>--- test
*> id: pb1880_report_file_open_extend
*> rules: [GR-14.9.27.4-7, SR-14.9.27.3-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:14.9.27.3 SR1: "The OPEN statement for a report file shall not contain the INPUT phrase or the I-O
      *> phrase", so OUTPUT and EXTEND are the two modes a report file opens in, and §2023:9.1.13.2 GR1 gives a successful
      *> OPEN the I-O status '00'. A report file has no record description (§2023:13.4.5.3 SR8; §2023:9.1.22): the bytes an earlier run
      *> left in it are print lines with terminators, whose count has no relationship to the connector's width (the widest
      *> report line, here 3 columns), and OPEN EXTEND over them must simply succeed and append. WiseOwl COBOL once treated
      *> that width as a record length and answered every such OPEN with a "not a whole multiple of the record length"
      *> notice (kb/Work PB677); the notice is stderr-only and never changes the status, so what this program can witness
      *> is the standard's half - '00', and the appended report intact after the old one - while the emitter test
      *> ReportFileRegistrationEmitterTests and RecordLayoutNoticeTests pin the registration and the silence.
      *> The exception paths of the same statements, each a status the standard assigns (§2023:9.1.13.7, logic error condition):
      *>   OX2  OPEN EXTEND of the report file that is ALREADY OPEN -> '41' (item 1: "An OPEN statement ... is attempted for
      *>        a file connector in an open mode"); the report in progress is untouched.
      *>   CL2  CLOSE of the report file that is NOT OPEN           -> '42' (item 2: "A CLOSE ... statement is attempted
      *>        for a file connector that is not in an open mode").
      *> Both are answered with FILE STATUS; neither is a fatal exception condition for the program, because the file has a
      *> FILE STATUS clause (docs/CONFORMANCE.md DOC-A.1-103: execution continues if the connector has one).
      *> The report is read back through a line sequential description of the same file, blank lines skipped (the vertical
      *> placement of a group is a separate question, kb/Work PB484): the first run wrote "D=4", the extend run appends "D=5".
      *> WHY EACH LEG CAN FAIL: an OPEN EXTEND that answered '30'/'35' or truncated would lose "D=4"; a missing '41' would
      *> let a second open reposition the report; a missing '42' would report success for a CLOSE of a closed file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1880RX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1880rx.rpt"
               FILE STATUS IS FS.
           SELECT RBACK ASSIGN TO "pb1880rx.rpt"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-X.
       FD RBACK.
       01 RB-REC PIC X(30).
       WORKING-STORAGE SECTION.
       01 FS     PIC XX.
       01 WS-N   PIC 9 VALUE 4.
       01 WS-EOF PIC 9 VALUE 0.
       REPORT SECTION.
       RD R-X PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3 LAST DETAIL 15.
       01 DET-X TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "D=".
          02 COLUMN 3 PIC 9 SOURCE IS WS-N.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           DISPLAY "OPEN-OUTPUT " FS.
           INITIATE R-X.
           GENERATE DET-X.
           TERMINATE R-X.
           CLOSE RPT.
           DISPLAY "CLOSE-1 " FS.
           OPEN EXTEND RPT.
           DISPLAY "OPEN-EXTEND " FS.
           OPEN EXTEND RPT.
           DISPLAY "OX2 " FS.
           MOVE 5 TO WS-N.
           INITIATE R-X.
           GENERATE DET-X.
           TERMINATE R-X.
           CLOSE RPT.
           DISPLAY "CLOSE-2 " FS.
           CLOSE RPT.
           DISPLAY "CL2 " FS.
           OPEN INPUT RBACK.
           PERFORM UNTIL WS-EOF = 1
               READ RBACK
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END
                       IF RB-REC NOT = SPACES
                           DISPLAY RB-REC
                       END-IF
               END-READ
           END-PERFORM.
           CLOSE RBACK.
           GOBACK.
END PROGRAM PB1880RX.
*>--- test
*> id: pb318_open_extend_sequential_access
*> rules: [SR-14.9.27.3-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> OPEN EXTEND KEYS ON THE ACCESS MODE, NOT THE ORGANIZATION (kb/Work PB318).
      *> ISO 14.9.27.3 SR2: "The EXTEND phrase shall be specified only if the access mode of
      *> the file connector referenced by file-name-1 is sequential and the LINAGE clause is not
      *> specified in the file description entry for file-name-1." The screen that now rejects
      *> EXTEND on a RANDOM or DYNAMIC file and on a LINAGE file must still ACCEPT it on a
      *> RELATIVE file whose ACCESS MODE IS SEQUENTIAL.
      *> DERIVATION
      *>  . OPEN OUTPUT + WRITE puts R001 at relative record 1.
      *>  . 14.9.27.4 GR15: EXTEND "positions the file immediately after the last logical record
      *>    for that file", so the WRITE after OPEN EXTEND adds R002 after R001.
      *>  . OPEN INPUT + two sequential READs return R001 then R002; a third READ is AT END.
      *>  . 9.1.13.2 rule 1: '00' for each successful statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB318EXS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "pb318exs.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST1.
       DATA DIVISION.
       FILE SECTION.
       FD RLF.
       01 RL-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST1 PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RLF
           MOVE "R001" TO RL-REC
           WRITE RL-REC
           CLOSE RLF
           OPEN EXTEND RLF
           DISPLAY "EXTEND=" ST1
           MOVE "R002" TO RL-REC
           WRITE RL-REC
           DISPLAY "WRITE=" ST1
           CLOSE RLF
           OPEN INPUT RLF
           READ RLF AT END DISPLAY "EOF1" END-READ
           DISPLAY RL-REC "|" ST1
           READ RLF AT END DISPLAY "EOF2" END-READ
           DISPLAY RL-REC "|" ST1
           READ RLF AT END DISPLAY "EOF3" END-READ
           CLOSE RLF
           GOBACK.
END PROGRAM PB318EXS.
*>--- test
*> id: apply-commit-open-sharing
*> rules: [SR-14.9.27.3-7]
*> portable: unverified
*>---
*> THE WITNESS FOR SR-14.9.27.3-7.
*> THE RULE (ISO 14.9.27.3 SR7): "The sharing phrase shall not be specified for a file subject to an APPLY
*> COMMIT clause."
*> SINCE kb/Work PB3338 THE ANTECEDENT IS REACHABLE: the APPLY COMMIT clause (Annex A.4.3 item 2) is accepted for
*> a RELATIVE or INDEXED file, so this program, written in the rule's OWN forbidden shape over a RELATIVE file, is
*> refused by the rule itself (COBOL2974, DataBinder.ScreenApplyCommitSubject) in the strict lane and under
*> --permissive alike (ApplyCommitSubjectRuleTests). Until PB3338 the row was recorded CONFORMS as vacuously
*> satisfied (kb/Work PB371, owner 2026-09-02) and this fixture pinned the clause's decline. The file here is
*> RELATIVE; the rule is the same for a SEQUENTIAL file, which APPLY COMMIT admits too (kb/Work PB3340).
*> THE PHRASE ORDER IS THE PRINTED ONE: 14.9.27.2 Format 1 is `OPEN { {mode} [ sharing-phrase ] [ retry-phrase ]
*> { file-name-1 [ WITH NO REWIND ] } ... } ...` - the sharing phrase precedes the FILE LIST. The file control
*> entry writes no LOCK MODE clause, so the only refusal this program can draw is SR7's (12.4.5.9.3 SR1 forbids
*> LOCK MODE for such a file and has its own fixture, apply-commit-lock-mode).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APCOPENS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "apcopens.dat"
               ORGANIZATION IS RELATIVE.
       I-O-CONTROL.
           APPLY COMMIT ON F.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       PROCEDURE DIVISION.
           OPEN INPUT SHARING WITH ALL OTHER F.
           CLOSE F.
           STOP RUN.
*>--- test
*> id: pb319_sr8_antecedent
*> rules: [SR-14.9.27.3-8]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB319 - THE COMPLEMENT OF 14.9.27.3 SR8: the rule's
      *> ANTECEDENT, written out and then falsified in each of the two ways
      *> a compilable program can falsify it.
      *> THE RULE (ISO 14.9.27.3 SR8): "When file-name-1 is not subject to
      *> an APPLY COMMIT clause, then if the sharing phrase is omitted from
      *> the OPEN statement and the ALL phrase is specified in the SHARING
      *> clause of the file control entry for file-name-1 or if the ALL
      *> phrase is specified on the OPEN statement, the LOCK MODE clause
      *> shall be specified in the file control entry for file-name-1."
      *> Two disjuncts, and BOTH name an OPEN statement. So:
      *>   (a) F-OVR declares SHARING WITH ALL OTHER and has NO LOCK MODE
      *>       clause, and its OPEN writes its own sharing phrase, NO
      *>       OTHER. Disjunct 1 needs the phrase OMITTED; disjunct 2 needs
      *>       ALL on the OPEN. Neither holds - the program is LEGAL.
      *>   (b) F-NEV declares SHARING WITH ALL OTHER and has NO LOCK MODE
      *>       clause and is NEVER OPENED. SR8 speaks only about an OPEN
      *>       statement's file-name-1, so it never speaks - LEGAL.
      *> THAT THIS PROGRAM COMPILES AT ALL IS THE ASSERTION for both. It
      *> used to be rejected COBOL1512 at the SELECT line, by a second
      *> copy of SR8 in DataBinder.BindFileControl that had to drop the
      *> antecedent because a file control entry cannot see an OPEN.
      *> THE PRINTED STATUSES stop a compiler from passing this by simply
      *> IGNORING the sharing phrase: if NO OTHER did not override the
      *> file control entry's ALL OTHER (14.9.27.4 GR23 sentence 1), the
      *> second connector's open would SUCCEED and print 00 instead of 61.
      *> The complement - SR8 still firing when its antecedent HOLDS - is
      *> negative/sharing-all-no-lockmode (the file control clause arm) and
      *> negative/pb316-open-sharing-all-no-lockmode (the OPEN phrase arm).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB319SR8ANT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
      *> (a) SHARING WITH ALL OTHER, NO LOCK MODE clause - legal because
      *>     every OPEN of it below writes its own non-ALL sharing phrase.
           SELECT F-OVR ASSIGN TO "pb319sr8.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               FILE STATUS IS WS-OVR.
      *> A second connector on the SAME physical file. It has a LOCK MODE
      *> clause, so SR8 is satisfied for it however it is opened; it exists
      *> only to OBSERVE the sharing mode F-OVR's phrase established.
           SELECT F-RIV ASSIGN TO "pb319sr8.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS WS-RIV.
      *> (b) SHARING WITH ALL OTHER, NO LOCK MODE clause, NEVER OPENED.
           SELECT F-NEV ASSIGN TO "pb319nev.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER.
       DATA DIVISION.
       FILE SECTION.
       FD F-OVR.
       01 R-OVR PIC X(5).
       FD F-RIV.
       01 R-RIV PIC X(5).
       FD F-NEV.
       01 R-NEV PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-OVR PIC XX.
       01 WS-RIV PIC XX.
       PROCEDURE DIVISION.
       MAIN.
      *> (a) the phrase is present and is NOT ALL - SR8's antecedent fails.
           OPEN OUTPUT SHARING WITH NO OTHER F-OVR
           DISPLAY "OVR=" WS-OVR
           MOVE "HELLO" TO R-OVR
           WRITE R-OVR
      *> The phrase really took effect: F-OVR holds the file "sharing with
      *> no other", so this request is Table 19 row SHARING WITH ALL OTHER
      *> / INPUT against that column - Unsuccessful open - and 9.1.13.9
      *> item 1 a) makes the I-O status 61.
           OPEN INPUT F-RIV
           DISPLAY "RIV1=" WS-RIV
           CLOSE F-OVR
      *> With the conflicting connector closed, the SAME open succeeds:
      *> Table 18 row INPUT, file available - Normal open - so 00, and the
      *> record written above reads back. That is what proves the 61 was
      *> the sharing conflict and not a standing property of F-RIV.
           OPEN INPUT F-RIV
           DISPLAY "RIV2=" WS-RIV
           READ F-RIV
           DISPLAY "REC=" R-RIV
           CLOSE F-RIV
      *> (b) reached only because the never-opened F-NEV compiled.
           DISPLAY "NEV-DECLARED"
           GOBACK.
END PROGRAM PB319SR8ANT.
*>--- test
*> id: sharing-all-no-lockmode
*> rules: [SR-14.9.27.3-8]
*> portable: unverified
*>---
*> THE FILE CONTROL CLAUSE ARM of ISO 14.9.27.3 SR8 - disjunct 1: "if the sharing phrase is
*> omitted from the OPEN statement and the ALL phrase is specified in the SHARING clause of the
*> file control entry for file-name-1 ... the LOCK MODE clause shall be specified in the file
*> control entry for file-name-1". F declares SHARING WITH ALL OTHER with no LOCK MODE clause,
*> and the OPEN below writes NO sharing phrase, so the disjunct holds and the program is
*> ILLEGAL. (The OPEN phrase arm - disjunct 2 - is negative/pb316-open-sharing-all-no-lockmode.)
*> The diagnostic comes from the OPEN, because SR8 is a syntax rule of the OPEN statement about
*> file-name-1 and that is now its only enforcement site.
*> HISTORY, so the OPEN is never "simplified" away again (kb/Work PB319): this fixture used to
*> have NO PROCEDURE DIVISION statement but STOP RUN, and it passed - because a SECOND copy of
*> SR8 in DataBinder.BindFileControl fired off the SELECT clause alone. That copy rejected legal
*> COBOL (a file whose OPEN supplies its own non-ALL sharing phrase; a file never opened at all)
*> and this green golden is what held the defect open. Deleting the OPEN restores the hole.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGSR8.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "f.dat" ORGANIZATION IS SEQUENTIAL
        SHARING WITH ALL OTHER.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(8).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F
    CLOSE F
    STOP RUN.
*>--- test
*> id: pb316-open-sharing-all-no-lockmode
*> rules: [SR-14.9.27.3-8, GR-14.9.27.4-20]
*> portable: unverified
*>---
      *> kb/Work PB316 - the COMPLEMENT of the per-group relaxation. Making
      *> 14.9.27.3 SR8 per group must not stop it firing on the file whose
      *> OWN group carries the ALL phrase: "if the sharing phrase is
      *> omitted from the OPEN statement and the ALL phrase is specified in
      *> the SHARING clause of the file control entry for file-name-1 or if
      *> the ALL phrase is specified on the OPEN statement, the LOCK MODE
      *> clause shall be specified in the file control entry for
      *> file-name-1". Here the ALL phrase IS on F2's own group and F2 has
      *> no LOCK MODE clause, so SR8 is violated - and the sibling group's
      *> F1, which does have a LOCK MODE clause, must not launder it.
      *> (The file control CLAUSE arm of SR8 is negative/sharing-all-no-lockmode.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB316NEGSR8.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb316n1.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL.
           SELECT F2 ASSIGN TO "pb316n2.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(5).
       FD F2.
       01 R2 PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT SHARING WITH ALL OTHER F1
                OUTPUT SHARING WITH ALL OTHER F2.
           STOP RUN.
