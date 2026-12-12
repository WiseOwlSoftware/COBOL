*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb489-linage-phrases-out-of-order
*> rules: [FMT-13.18.34.2]
*> portable: unverified
*>---
*> ISO §2023:13.18.34.2 prints the LINAGE clause's three optional phrases in ONE order — WITH FOOTING AT, then
*> LINES AT TOP, then LINES AT BOTTOM — as three separate brackets on the page, and the order of a general
*> format's elements is what the format states. Writing `LINES AT TOP 2 WITH FOOTING AT 4` is therefore not a
*> spelling of this clause in any edition. The figure was rendered from the canonical PDF (printed folio 417)
*> when this was adjudicated, so the printed order is the standard's own and not a transcription artifact.
*> ⛔ THE POSITIVE TWIN IS conformance-suite/cases/13.18.34-LINAGE/pb489_linage_qualified_operands.cob, which writes all three
*> phrases in the printed order with every optional word OMITTED from one file and every optional word WRITTEN
*> on the other. Together they pin the format from both sides: the words are optional (§2023:8.3.2.4.3) and the
*> PHRASES are not reorderable — which is the distinction a grammar can silently lose in either direction.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB489N6.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "pb489n6.prt".
       DATA DIVISION.
       FILE SECTION.
       FD LPF LINAGE IS 5 LINES LINES AT TOP 2 WITH FOOTING AT 4.
       01 P-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LPF.
           CLOSE LPF.
           STOP RUN.
*>--- test
*> id: pb523_linage_margins_on_the_medium
*> rules: [GR-13.18.34.4-1, GR-13.18.34.4-4, GR-13.18.34.4-5, GR-13.18.34.4-8, GR-14.9.27.4-18, GR-14.9.51.4-26, DOC-A.1-130]
*> accept: [2023]
*> portable: unverified
*>---
      *> ⛔ THE LINAGE TOP AND BOTTOM MARGINS ARE LINES OF THE LOGICAL
      *> PAGE, ON THE MEDIUM — the byte-asserting fixture kb/Work PB523
      *> owes. Every other LINAGE fixture in this corpus observes only
      *> LINAGE-COUNTER and the END-OF-PAGE branches, and l1_linage_zero_
      *> margins says so in its own words ("Telling a nonzero margin from
      *> a zero one needs a rule that makes the margin observable; that is
      *> not SR4's assertion"). This one makes it observable: each print
      *> file is written, closed, and READ BACK AS LINE SEQUENTIAL, so the
      *> DISPLAYed index of each line IS its physical line number.
      *>
      *> THE RULES.
      *>   python scripts/spec/cite.py --check 13.18.34.4 "The logical
      *>   page size is the sum of the values referenced by each phrase
      *>   except the FOOTING phrase"
      *>   -> OK  §2023:13.18.34.4 GR1  (General rules)
      *>   python scripts/spec/cite.py --check 13.18.34.4 "Integer-3 or
      *>   the value of the data item referenced by data-name-3 specifies
      *>   the number of lines in the top margin on the logical page"
      *>   -> OK  §2023:13.18.34.4 GR4  (General rules)
      *>   python scripts/spec/cite.py --check 13.18.34.4 "Integer-4 or
      *>   the value of the data item referenced by data-name-4 specifies
      *>   the number of lines in the bottom margin on the logical page"
      *>   -> OK  §2023:13.18.34.4 GR5  (General rules)
      *>   python scripts/spec/cite.py --check 13.18.34.4 "Each logical
      *>   page is contiguous to the next with no additional spacing
      *>   provided."   -> OK  §2023:13.18.34.4 GR8  (General rules)
      *>   python scripts/spec/cite.py --check 14.9.51.4 "the device is
      *>   repositioned to the first line that may be written on the next
      *>   logical page"   -> OK  §2023:14.9.51.4 GR26  (General rules)
      *>
      *> THE LOGICAL PAGE BOTH FILES DECLARE. LINAGE IS 2 LINES LINES AT
      *> TOP 3 LINES AT BOTTOM 2. By GR1 the logical page size is the sum
      *> of every phrase but FOOTING: 3 + 2 + 2 = 7 lines. By GR8 the
      *> pages are laid contiguously, so page 1 is physical lines 1-7 and
      *> page 2 begins at physical line 8. Within a page: GR4 gives the
      *> top margin the first 3 lines, GR2 gives the page body the next 2
      *> ("the number of lines that may be written or spaced"), GR5 gives
      *> the bottom margin the last 2. So page-1 body lines 1 and 2 are
      *> physical lines 4 and 5; page-2 body lines 1 and 2 are physical
      *> lines 11 and 12. GR7 d) puts the device on body line 1 at OPEN
      *> OUTPUT (LINAGE-COUNTER = 1).
      *>
      *> FILE A — WRITE ... AFTER ADVANCING 1 LINE, three times.
      *> §2023:14.9.51.4 GR25f presents the line AFTER the advance and GR7
      *> c) 2 adds the advance to the counter, so:
      *>   W1: counter 1 -> 2, AAAA on page-1 body line 2  = A05.
      *>   W2: the counter would reach 3, past the page size, which is
      *>       §2023:14.9.51.4 GR26a's page overflow; with the AFTER phrase
      *>       "the device is repositioned to the first line that may be
      *>       written on the next logical page and the logical record is
      *>       presented on that line" — page-2 body line 1 = A11 — and
      *>       GR7 c) 4 resets the counter to one.
      *>   W3: counter 1 -> 2, CCCC on page-2 body line 2 = A12.
      *> FIVE blank lines therefore separate AAAA from BBBB (A06-A10):
      *> page 1's bottom margin (2, GR5) plus page 2's top margin (3,
      *> GR4). A compiler that keeps the margins in the counter but not
      *> on the medium writes ONE line there and fails at A06.
      *>
      *> FILE B — the LINE SEQUENTIAL arm, plain WRITE, three times. The
      *> page geometry is the same, and so is the file: a WRITE without
      *> the ADVANCING phrase acts "as if the user has specified AFTER
      *> ADVANCING 1 LINE" (§2023:14.9.51.4 GR25; kb/Work PB1027)
      *>   python scripts/spec/cite.py --check 14.9.51.4 "If the ADVANCING
      *>   phrase is not used, automatic advancing shall be provided by
      *>   the implementor to act as if the user has specified AFTER
      *>   ADVANCING 1 LINE"   -> OK  §2023:14.9.51.4 GR25
      *> so file B is file A byte for byte: AAAA on page-1 body line 2 =
      *> B05, BBBB on page-2 body line 1 = B11 (GR26 a) overflow), CCCC on
      *> page-2 body line 2 = B12. (Before PB1027 a plain WRITE presented
      *> where the device stood and advanced after, which put the three
      *> records one line early: B04, B05, B11.) This file exists because
      *> the two WRITE arms are a two-arm dispatch and only the
      *> record-sequential one had been fixed: a line sequential LINAGE
      *> file emitted its record and a bare newline, so no margin ever
      *> reached its medium.
      *>
      *> ⛔ WHY EACH WRITE IS PRECEDED BY ITS OWN MOVE. §2023:14.9.51.4 GR4 —
      *>   python scripts/spec/cite.py --check 14.9.51.4 "The logical
      *>   record released by the successful execution of the WRITE
      *>   statement is no longer available in the record area unless the
      *>   file-name associated with record-name-1 is specified in a SAME
      *>   RECORD AREA clause."   -> OK  §2023:14.9.51.4 GR4  (General rules)
      *> Neither file is named in a SAME RECORD AREA clause, so the record
      *> area is unavailable after each WRITE and a second WRITE of the
      *> same item would release bytes the standard does not define.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB523M.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTA ASSIGN TO "pb523m-a.prt".
           SELECT PRTB ASSIGN TO "pb523m-b.prt"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT RDA ASSIGN TO "pb523m-a.prt"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT RDB ASSIGN TO "pb523m-b.prt"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD PRTA LINAGE IS 2 LINES LINES AT TOP 3 LINES AT BOTTOM 2.
       01 A-REC PIC X(4).
       FD PRTB LINAGE IS 2 LINES LINES AT TOP 3 LINES AT BOTTOM 2.
       01 B-REC PIC X(4).
       FD RDA.
       01 RA-REC PIC X(4).
       FD RDB.
       01 RB-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 IDX PIC 99 VALUE 0.
       01 EOF-SW PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRTA.
           MOVE "AAAA" TO A-REC.
           WRITE A-REC AFTER ADVANCING 1 LINE.
           MOVE "BBBB" TO A-REC.
           WRITE A-REC AFTER ADVANCING 1 LINE.
           MOVE "CCCC" TO A-REC.
           WRITE A-REC AFTER ADVANCING 1 LINE.
           CLOSE PRTA.
           OPEN OUTPUT PRTB.
           MOVE "AAAA" TO B-REC.
           WRITE B-REC.
           MOVE "BBBB" TO B-REC.
           WRITE B-REC.
           MOVE "CCCC" TO B-REC.
           WRITE B-REC.
           CLOSE PRTB.
           MOVE 0 TO IDX.
           MOVE 0 TO EOF-SW.
           OPEN INPUT RDA.
           PERFORM UNTIL EOF-SW = 1
               READ RDA
                   AT END MOVE 1 TO EOF-SW
                   NOT AT END
                       ADD 1 TO IDX
                       DISPLAY "A" IDX "=[" RA-REC "]"
               END-READ
           END-PERFORM.
           CLOSE RDA.
           MOVE 0 TO IDX.
           MOVE 0 TO EOF-SW.
           OPEN INPUT RDB.
           PERFORM UNTIL EOF-SW = 1
               READ RDB
                   AT END MOVE 1 TO EOF-SW
                   NOT AT END
                       ADD 1 TO IDX
                       DISPLAY "B" IDX "=[" RB-REC "]"
               END-READ
           END-PERFORM.
           CLOSE RDB.
           GOBACK.
END PROGRAM PB523M.
*>--- test
*> id: pb489-linage-operand-ambiguous
*> rules: [GR-13.18.34.4-2]
*> portable: unverified
*>---
*> ISO §2023:8.4.2.2.3 SR1 — "For each non unique user-defined name that is explicitly referenced, uniqueness shall
*> be established through a sequence of qualifiers that precludes any ambiguity of reference." §2023:13.18.34.2
*> prints data-name-1, which is a qualified-data-name (§2023:8.4.2.2.2 Format 1), so the LINAGE clause's operand is
*> an explicit reference to a user-defined name and SR1 is in force over it. SZ is declared twice, under two
*> different groups, and the clause writes it unqualified: no sequence of qualifiers precludes the ambiguity
*> because none was written, and the reference identifies no single data item (§2023:8.4.2.1: "a statement shall
*> contain a reference that uniquely identifies that resource").
*> ⛔ THIS COMPILED AND RAN until kb/Work PB489. The resolution was `ByName[n][0]` — the FIRST declaration of
*> that name in source order — so the program silently built its whole logical page on GRP-A's SZ, and moving
*> the same two VALUE clauses between the two groups changed the output with no other edit. The rules are
*> present in all four supported editions, so every edition rejects it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB489N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "pb489n1.prt".
       DATA DIVISION.
       FILE SECTION.
       FD LPF LINAGE IS SZ LINES.
       01 P-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 GRP-A.
          05 SZ PIC 99 VALUE 3.
       01 GRP-B.
          05 SZ PIC 99 VALUE 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LPF.
           CLOSE LPF.
           STOP RUN.
*>--- test
*> id: pb526_linage_ec_checking
*> rules: [GR-13.18.34.4-6]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:13.18.34.4 GR6b 2 with CHECKING FOR EC-I-O-LINAGE ENABLED
      *> — the half of kb/Work PB526 that the format-1 twin
      *> (2023/pb526_linage_ec_condition) cannot reach, and the ONE place
      *> the raised exception-NAME is observable.
      *>
      *> ⛔ WHY THE NAME NEEDS ITS OWN WITNESS. Every other EC-I-O
      *> condition is derived from the I-O status's first digit:
      *>   python scripts/spec/cite.py --check 9.1.13.1 "If the first
      *>   character of the resulting I-O status value is one of the above
      *>   values or the I-O status value starts with a '0' and the second
      *>   character is not '0', the associated exception condition is set
      *>   to exist."   -> OK  §2023:9.1.13.1  (General)
      *> and that list maps a '9x' to EC-I-O-IMP. EC-I-O-LINAGE is not in
      *> the list at all — §2023:13.18.34.4 GR6b 2 NAMES it:
      *>   python scripts/spec/cite.py --check 13.18.34.4 "If the value
      *>   does not conform to these two rules, the EC-I-O-LINAGE
      *>   exception condition is set to exist."
      *>   -> OK  §2023:13.18.34.4 GR6b.2  (General rules)
      *> so the status alone would raise the WRONG condition. The rule
      *> that lets the specific one win is §2023:14.6.13.1.1:
      *>   python scripts/spec/cite.py --check 14.6.13.1.1 "Unless
      *>   otherwise specified, if more than one exception is detected
      *>   during the execution of a statement, the one that is set to
      *>   exist is undefined."   -> OK  §2023:14.6.13.1.1  (General)
      *> — GR6 b) 2 is the "otherwise specified". FUNCTION
      *> EXCEPTION-STATUS is what makes the answer visible:
      *>   python scripts/spec/cite.py --check 15.33.3 "A 31-character,
      *>   left-justified, alphanumeric character string that is the
      *>   exception-name or the value 'EXCEPTION-OBJECT', as applicable,
      *>   associated with the last exception status."
      *>   -> OK  §2023:15.33.3 RV1  (Returned value rule)
      *> so ST=EC-I-O-LINAGE below is the assertion, and ST=EC-I-O-IMP
      *> would be the defect this fixture exists to catch.
      *>
      *> THE DECLARATIVE IS FORMAT 3, SELECTED BY NAME:
      *>   python scripts/spec/cite.py --check 14.9.49.4 "All format 3 USE
      *>   statements in which file-name-2 is specified and
      *>   exception-name-2 is a level-3 exception-name are examined. If
      *>   the exception condition that was raised matches
      *>   exception-name-2 and the exception condition is associated with
      *>   file-name-2, that declarative is executed."
      *>   -> OK  §2023:14.9.49.4 GR3c  (General rules)
      *> and it is reached because EC-I-O-LINAGE is Fatal (Table 13) and
      *> §2023:14.6.13.1.3 GR5 runs an applicable USE for a fatal condition. A
      *> fatal condition whose declarative completes NORMALLY terminates
      *> the run unit, so the declarative ends in RESUME AT NEXT
      *> STATEMENT, which §2023:14.6.13.1.2 GR1 makes a non-normal completion:
      *>   python scripts/spec/cite.py --check 14.9.33.4 "If the NEXT
      *>   STATEMENT phrase is specified, control is transferred to an
      *>   implicit CONTINUE statement that is determined as follows:"
      *>   -> OK  §2023:14.9.33.4 GR2  (General rules)
      *> which is the same continuation §2023:13.18.34.4 GR6b 2 describes.
      *>
      *> EXPECTED VALUES. LPC is `LINAGE IS WS-SZ LINES` with WS-SZ = 0,
      *> so GR6 b) 1's value rule is violated at the completion of the
      *> OPEN OUTPUT (GR6 b) 1 reads the operand there) and again at the
      *> WRITE, which the GR6 b) 2 latch re-raises for. Each raise runs
      *> the declarative once — EC-USE prints the '90' status
      *> (docs/CONFORMANCE.md §7 DOC-A.1-110), the raised name, and the
      *> counter GR6 b) 2 sets to 0 — and each RESUME returns to the
      *> DISPLAY following the interrupted statement. FUNCTION
      *> EXCEPTION-STATUS returns a 31-character alphanumeric value
      *> (§2023:15.33.3 RV1), so the name is space-padded; the trailing spaces are
      *> part of the expected line.
       >>TURN EC-I-O-LINAGE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB526ECK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPC ASSIGN TO "pb526eck.prt"
               FILE STATUS IS FS-C.
       DATA DIVISION.
       FILE SECTION.
       FD LPC LINAGE IS WS-SZ LINES.
       01 C-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-SZ PIC 9(3) VALUE 0.
       01 FS-C  PIC XX  VALUE "??".
       01 LC-C  PIC 9(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       EC-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-LINAGE FILE LPC.
       EC-PARA.
           MOVE LINAGE-COUNTER OF LPC TO LC-C.
           DISPLAY "EC-USE FS=" FS-C " LC=" LC-C
               " ST=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-P.
           OPEN OUTPUT LPC.
           DISPLAY "C-OPEN FS=" FS-C.
           MOVE "AAAA" TO C-REC.
           WRITE C-REC.
           DISPLAY "C-W1 FS=" FS-C.
           CLOSE LPC.
           DISPLAY "C-CLOSE FS=" FS-C.
           GOBACK.
END PROGRAM PB526ECK.
*>--- test
*> id: pb489-linage-counter-receiving
*> rules: [GR-13.18.34.4-7]
*> portable: unverified
*>---
*> ISO §2023:8.4.3.14.3 SR2 — "The LINAGE-COUNTER identifier shall not be referenced as a receiving operand."
*> §2023:13.18.34.4 GR7b gives the reason: "only the input-output control system may change the value of
*> LINAGE-COUNTER". This is a permanent property of the language, so every edition rejects it.
*> ⛔ THE OUTCOME WAS ALREADY RIGHT AND THE SENTENCE WAS WRONG (kb/Work PB489). The receiving chokepoint
*> screened LINE-COUNTER with a rule-citing rejection and PAGE-COUNTER with a correctly-labelled
*> not-yet-implemented, while LINAGE-COUNTER — the only one of the three that is flatly illegal as a receiver —
*> had no arm and inherited the catch-all, so this source was refused as "a reference shape WiseOwl COBOL does not
*> yet implement as a receiver" (COBOL0899). A user reads that as a promise and files a request; a future
*> implementer reads it as a gap to close and would make illegal source compile. The rule that forbids it was
*> named nowhere in the compiler.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB489N5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "pb489n5.prt".
       DATA DIVISION.
       FILE SECTION.
       FD LPF LINAGE IS 9 LINES.
       01 P-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LPF.
           MOVE 3 TO LINAGE-COUNTER.
           CLOSE LPF.
           STOP RUN.
*>--- test
*> id: pb489-linage-operand-under-occurs
*> rules: [SR-13.18.34.3-1]
*> portable: unverified
*>---
*> ISO §2023:13.18.34.3 SR1 — "Data-name-1, data-name-2, data-name-3, and data-name-4 shall not be subject to any
*> OCCURS clauses." T-LINES is an element of a table, so it IS subject to an OCCURS clause however it is
*> written; this fixture writes it WITHOUT a subscript so the rule is tested on the RESOLVED item rather than
*> on the written shape (its subscripted twin is pb489-linage-operand-subscripted).
*> ⛔ THE RULE HAD NO SITE AT ALL until kb/Work PB489 — a grep for a §2023:13.18.34.3 citation over the whole tree
*> returned nothing. This source compiled clean and then died at OPEN OUTPUT with an unhandled runtime
*> "LINAGE operand 'T-LINES' is not resolvable to storage" throw, which is a process kill where §2023:4.2.2
*> requires the implementation to indicate the violation; the message also cited SR2 for what is SR1's
*> obligation. The rule is present in all four supported editions.
*> COBOL-2002 states no OCCURS exclusion for these data-names (§2002:13.16.32.2 SR1): there T-LINES is a table element
*> written without its subscript, refused under "Each table element reference shall be subscripted" (§2002:8.4.1.2.2
*> SR5) with COBOL2270, which cases/13.16.32@2002-LINAGE-CLAUSE/pb5658_linage_table_unsubscripted pins. This program is
*> refused with COBOL2025 at 85, 2014 and 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB489N4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "pb489n4.prt".
       DATA DIVISION.
       FILE SECTION.
       FD LPF LINAGE IS T-LINES LINES.
       01 P-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 T-TAB.
          05 T-LINES PIC 99 OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LPF.
           CLOSE LPF.
           STOP RUN.
*>--- test
*> id: pb489-linage-operand-subscripted
*> rules: [SR-13.18.34.3-1, FMT-13.18.34.2]
*> portable: unverified
*>---
*> ISO §2023:13.18.34.2 prints data-name-1, and a data-name in a general format is a QUALIFIED-DATA-NAME —
*> §2023:8.4.2.2.2 Format 1, `data-name-1 [ data-qualifier ] … [ file-report-qualifier ]` — which carries no
*> subscript. Subscripting belongs to §2023:8.4.2.3's qualified-data-name-WITH-subscripts, an identifier form, and
*> §2023:13.18.34.3 SR1 forecloses the only reason to write one: "Data-name-1, data-name-2, data-name-3, and
*> data-name-4 shall not be subject to any OCCURS clauses." A subscripted operand is therefore not a spelling
*> of this clause in any edition.
*> ⛔ THE SUBSCRIPT USED TO BE DISCARDED SILENTLY (kb/Work PB489): the capture kept the base word alone, so
*> this source compiled and then killed the process at OPEN OUTPUT with a runtime "not resolvable to storage"
*> throw — a crash where §2023:4.2.2 requires a compile-time indication.
*> COBOL-2002 admits the subscript, so this program is refused at 85, 2014 and 2023 only: its LINAGE data-names "may
*> be qualified and shall reference elementary unsigned numeric integer data items" (§2002:13.16.32.2 SR1), with no
*> OCCURS exclusion, and a data-name-n operand is a "User-defined word, including qualification and subscription if
*> needed" (§2002:5.1.3). The 2002 witness is cases/13.16.32@2002-LINAGE-CLAUSE/pb5658_linage_subscripted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB489N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "pb489n3.prt".
       DATA DIVISION.
       FILE SECTION.
       FD LPF LINAGE IS T-LINES (2) LINES.
       01 P-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 T-TAB.
          05 T-LINES PIC 99 OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LPF.
           CLOSE LPF.
           STOP RUN.
*>--- test
*> id: pb524-linage-operand-not-unsigned-integer
*> rules: [SR-13.18.34.3-2]
*> portable: unverified
*>---
*> kb/Work PB524 - ISO 13.18.34.3 SR2: "Data-name-1, data-name-2, data-name-3, and data-name-4 shall reference
*> elementary unsigned numeric integer data items." PG-SIZE is ALPHANUMERIC, so this is not a LINAGE clause of
*> any edition. It used to compile clean and run: the logical page was built from the characters "007" read as
*> the number 7, a silent reinterpretation of illegal source (the emitter ASSUMED SR2 and nothing enforced it).
*> The same screen names the other failing conjuncts - a group, a signed, a fractional, a floating-point or an
*> index operand - each by the word of SR2 it breaks.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB524N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "pb524n1.prt".
       DATA DIVISION.
       FILE SECTION.
       FD LPF LINAGE IS PG-SIZE LINES.
       01 P-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 PG-SIZE PIC X(3) VALUE "007".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LPF.
           CLOSE LPF.
           STOP RUN.
*>--- test
*> id: pb524-linage-footing-beyond-page
*> rules: [SR-13.18.34.3-3]
*> portable: unverified
*>---
*> kb/Work PB524 - ISO 13.18.34.3 SR3: "Integer-2 shall not be greater than integer-1." Both operands are
*> literals, so the relation is known at compile time and is a SYNTAX rule. FOOTING AT 7 on a page of 5 used to
*> compile clean and throw a CLR InvalidOperationException out of the page evaluation at OPEN. The boundary
*> (footing equal to the page size) is legal and is witnessed by conformance-suite/cases/13.18.34-LINAGE/pb524_linage_operand_shapes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB524N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "pb524n2.prt".
       DATA DIVISION.
       FILE SECTION.
       FD LPF LINAGE IS 5 LINES WITH FOOTING AT 7.
       01 P-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LPF.
           CLOSE LPF.
           STOP RUN.
