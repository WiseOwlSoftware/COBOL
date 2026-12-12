*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3246_sort_terminated_after_raising_pickup
*> rules: [GR-14.9.18.4-1, GR-14.9.40.4-17]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB3246 - the order of two effects of ONE activation's return.
      *> ISO 14.9.18.4 GR1 b): "If the RAISING phrase is specified, an
      *> exception condition is raised in the activating runtime element if
      *> checking for that exception condition is enabled in the activating
      *> runtime element, and execution continues in that runtime element as
      *> specified in the rules for the activating statement after the
      *> result, if any, of the activated element is returned". ISO 14.9.40.4
      *> GR17: "If a USE procedure invoked while a format 1 SORT statement is
      *> active does not complete normally, the SORT statement is
      *> terminated." The called program B (and the invoked method MB) has a
      *> USE procedure that ends in GOBACK RAISING EXCEPTION
      *> EC-SIZE-OVERFLOW, which both stages the condition for the activator
      *> and does not complete normally; the activator A runs it from the
      *> INPUT PROCEDURE of a format 1 SORT.
      *> EXPECTED (computed from the rules, not from a run): the condition is
      *> raised in A at the CALL (the INVOKE) - "A-CAUGHT EC-SIZE-OVERFLOW",
      *> A's own USE procedure, whose RESUME NEXT STATEMENT completes it
      *> normally - and THEN the SORT is terminated, so the statement after
      *> the CALL (the INVOKE) in the INPUT PROCEDURE never runs and control
      *> continues after the SORT statement. Nothing is staged afterwards:
      *> the next CALL C (the next INVOKE MC) raises nothing in A, so no
      *> second "A-CAUGHT" line appears. Before the fix the termination
      *> left before the pickup and the condition was raised at the NEXT
      *> activation instead (an "A-CAUGHT" line after "IN-C" / "IN-MC").
      *> Review R1-1: A's USE procedure itself CALLs C and INVOKEs MC. Their
      *> returns carry no request of their own - no USE procedure of C or MC
      *> failed to complete normally (GR17) - so they terminate nothing, and
      *> the declarative runs to its end ("IN-C", "IN-MC", "A-DECL-DONE")
      *> before the SORT, terminated by B's (MB's) return, ends. A pending
      *> request left in a run-unit slot was consumed by the CALL C inside the
      *> declarative and cut the declarative off after "IN-C".
>>TURN EC-ALL CHECKING ON
IDENTIFICATION DIVISION.
CLASS-ID. PB3246K INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY. CLASS BASE CLASS PB3246K.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. MB.
DATA DIVISION.
LOCAL-STORAGE SECTION.
01 Z PIC 9 VALUE 0.
01 X PIC 9 VALUE 0.
PROCEDURE DIVISION.
DECLARATIVES.
DB SECTION.
    USE AFTER EXCEPTION CONDITION EC-SIZE-ZERO-DIVIDE.
DB1.
    DISPLAY "MB-DECL"
    GOBACK RAISING EXCEPTION EC-SIZE-OVERFLOW.
END DECLARATIVES.
BM SECTION.
BM1.
    COMPUTE X = 1 / Z
    DISPLAY "MB-AFTER-COMPUTE (not reached)"
    GOBACK.
END METHOD MB.
IDENTIFICATION DIVISION.
METHOD-ID. MC.
PROCEDURE DIVISION.
    DISPLAY "IN-MC"
    GOBACK.
END METHOD MC.
END OBJECT.
END CLASS PB3246K.

>>TURN EC-ALL CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3246A.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY. CLASS PB3246K.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SF ASSIGN TO "pb3246.srt".
DATA DIVISION.
FILE SECTION.
SD SF.
01 SR PIC X(4).
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE PB3246K.
PROCEDURE DIVISION.
DECLARATIVES.
DA SECTION.
    USE AFTER EXCEPTION CONDITION EC-SIZE-OVERFLOW.
DA1.
    DISPLAY "A-CAUGHT " FUNCTION EXCEPTION-STATUS
    CALL "PB3246C"
    INVOKE O "MC"
    DISPLAY "A-DECL-DONE"
    RESUME NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
M1.
    INVOKE PB3246K "NEW" RETURNING O
    SORT SF ON ASCENDING KEY SR INPUT PROCEDURE IP1 OUTPUT PROCEDURE OP
    DISPLAY "AFTER-SORT-1"
    DISPLAY "CALL-C"
    CALL "PB3246C"
    DISPLAY "AFTER-CALL-C"
    SORT SF ON ASCENDING KEY SR INPUT PROCEDURE IP2 OUTPUT PROCEDURE OP
    DISPLAY "AFTER-SORT-2"
    DISPLAY "INVOKE-MC"
    INVOKE O "MC"
    DISPLAY "AFTER-INVOKE-MC"
    GOBACK.
IP1 SECTION.
IP1A.
    DISPLAY "IP1-CALLING-B"
    CALL "PB3246B"
    DISPLAY "IP1-AFTER-CALL-B (not reached: the SORT is terminated)"
    MOVE "AAAA" TO SR
    RELEASE SR.
IP2 SECTION.
IP2A.
    DISPLAY "IP2-INVOKING-MB"
    INVOKE O "MB"
    DISPLAY "IP2-AFTER-INVOKE-MB (not reached: the SORT is terminated)"
    MOVE "AAAA" TO SR
    RELEASE SR.
OP SECTION.
OP1.
    DISPLAY "OP (not reached)".
END PROGRAM PB3246A.

>>TURN EC-ALL CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3246B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 Z PIC 9 VALUE 0.
01 X PIC 9 VALUE 0.
PROCEDURE DIVISION.
DECLARATIVES.
DB SECTION.
    USE AFTER EXCEPTION CONDITION EC-SIZE-ZERO-DIVIDE.
DB1.
    DISPLAY "B-DECL"
    GOBACK RAISING EXCEPTION EC-SIZE-OVERFLOW.
END DECLARATIVES.
BM SECTION.
BM1.
    COMPUTE X = 1 / Z
    DISPLAY "B-AFTER-COMPUTE (not reached)"
    GOBACK.
END PROGRAM PB3246B.

>>TURN EC-ALL CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3246C.
PROCEDURE DIVISION.
    DISPLAY "IN-C"
    GOBACK.
END PROGRAM PB3246C.
*>--- test
*> id: pb993_sort_merge_transfer_termination
*> rules: [GR-14.9.24.4-1, GR-14.9.24.4-7, GR-14.9.24.4-12, GR-14.9.40.4-12, GR-14.9.40.4-15]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB993STT.
      *> kb/Work PB993 - the TERMINATION rules of the SORT/MERGE implicit
      *> transfers: what an unsuccessful as-if OPEN / READ / WRITE does to
      *> the statement once its USE procedure (if any) has run.
      *>
      *> THE DEFAULT (every cell no specific rule names): 9.1.13.1 - a
      *> status beginning 3, 4 or 7 (or 9) is FATAL, and "If the
      *> implementor chooses to continue execution of the run unit, control
      *> is transferred to the end of the statement that produced the fatal
      *> exception condition unless the rules for that statement define
      *> other behavior".  The statement is the SORT/MERGE - the as-if
      *> statement is not one of the program's.  A nonfatal status
      *> continues.  Checking is off throughout: with EC-I-O checking
      *> enabled the edition's fatal-exception procedure decides, and
      *> that differs by edition (14.6.13.1.3 2) exists only from 2023;
      *> kb/Work PB5612, golden pb5612_sort_io_status_fatal_by_edition).
      *> THE SPECIFIC RULES exercised here:
      *>   14.9.40.4 GR15 - "If a fatal exception condition exists for
      *>     file-name-3 as a result of the implicit OPEN during file
      *>     initiation, the SORT is terminated."             (legs 1, 2)
      *>   14.9.40.4 GR12 b) - "If a fatal exception condition exists for
      *>     file-name-1, the SORT is terminated" (the USING file).  (leg 3)
      *>   14.9.24.4 GR7 a) - "If a nonfatal exception condition exists as a
      *>     result of the execution of the implicit OPEN statement, the
      *>     MERGE statement is terminated unless there is an applicable USE
      *>     procedure that completes normally".              (legs 4, 5)
      *>   14.9.24.4 GR12 a) - "If a fatal exception condition exists as a
      *>     result of this implicit OPEN statement and there is an
      *>     applicable USE procedure that completes normally, processing
      *>     for the file connector that caused the exception condition is
      *>     bypassed" - the OTHER GIVING file is still written. (legs 6, 7)
      *>   14.9.24.4 GR12 b) - "If an exception condition exists as a result
      *>     of this implicit WRITE statement and there is an applicable USE
      *>     procedure that completes normally, the MERGE continues
      *>     execution, otherwise the MERGE statement is terminated". (leg 8)
      *> A terminated statement performs none of its remaining implicit
      *> functions (no as-if CLOSE), so the status each leg displays after
      *> the statement is the one that terminated it.  OUT-G is seeded "OLD"
      *> before every leg that must leave it untouched.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRC-A ASSIGN TO "pb993a.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS SA-ST.
           SELECT SRC-B ASSIGN TO "pb993b.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS SB-ST.
           SELECT MISS-IN ASSIGN TO "pb993-never-written.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS MI-ST.
           SELECT OUT-G ASSIGN TO "pb993g.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS OG-ST.
      *> A GIVING file whose OPEN OUTPUT cannot create the physical file
      *> (its directory does not exist): '30', a permanent error.  BAD-U
      *> has a USE procedure, BAD-N has none.
           SELECT BAD-U ASSIGN TO "pb993-no-such-dir/u.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS BU-ST.
           SELECT BAD-N ASSIGN TO "pb993-no-such-dir/n.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS BN-ST.
      *> A USING file held open EXTEND by another connector: its implicit
      *> OPEN carries SHARING WITH READ ONLY (GR7 a), and Table 19 refuses
      *> it '61' - nonfatal.  SH-N has no USE procedure, SH-U has one.
           SELECT SH-N ASSIGN TO "pb993s.dat"
               ORGANIZATION IS SEQUENTIAL SHARING WITH ALL OTHER
               FILE STATUS IS SN-ST.
           SELECT SH-U ASSIGN TO "pb993s.dat"
               ORGANIZATION IS SEQUENTIAL SHARING WITH ALL OTHER
               FILE STATUS IS SU-ST.
           SELECT SH-OTH ASSIGN TO "pb993s.dat"
               ORGANIZATION IS SEQUENTIAL SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL FILE STATUS IS SO-ST.
      *> A GIVING file whose physical file another connector holds open
      *> INPUT: the implicit OPEN OUTPUT is refused '61' (9.1.13.9 1) e)).
           SELECT GV-OUT ASSIGN TO "pb993v.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS GV-ST.
           SELECT GV-OTH ASSIGN TO "pb993v.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS GO-ST.
           SELECT SRT-FILE ASSIGN TO "pb993w.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD SRC-A.
       01 SA-REC   PIC X(3).
       FD SRC-B.
       01 SB-REC   PIC X(3).
       FD MISS-IN.
       01 MI-REC   PIC X(3).
       FD OUT-G.
       01 OG-REC   PIC X(3).
       FD BAD-U.
       01 BU-REC   PIC X(3).
       FD BAD-N.
       01 BN-REC   PIC X(3).
       FD SH-N.
       01 SN-REC   PIC X(3).
       FD SH-U.
       01 SU-REC   PIC X(3).
       FD SH-OTH.
       01 SO-REC   PIC X(3).
       FD GV-OUT.
       01 GV-REC   PIC X(3).
       FD GV-OTH.
       01 GO-REC   PIC X(3).
       SD SRT-FILE.
       01 SRT-REC  PIC X(3).
       WORKING-STORAGE SECTION.
       01 SA-ST    PIC XX.
       01 SB-ST    PIC XX.
       01 MI-ST    PIC XX.
       01 OG-ST    PIC XX.
       01 BU-ST    PIC XX.
       01 BN-ST    PIC XX.
       01 SN-ST    PIC XX.
       01 SU-ST    PIC XX.
       01 SO-ST    PIC XX.
       01 GV-ST    PIC XX.
       01 GO-ST    PIC XX.
       01 LEG      PIC XX.
       01 EOF-FLAG PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-BADU SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON BAD-U.
       D-BADU-P.
           DISPLAY LEG "-USE-BADU=" BU-ST.
       D-MISS SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON MISS-IN.
       D-MISS-P.
           DISPLAY LEG "-USE-MISS=" MI-ST.
       D-SHU SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON SH-U.
       D-SHU-P.
           DISPLAY LEG "-USE-SHU=" SU-ST.
       END DECLARATIVES.
       MAIN SECTION.
       SEED.
           OPEN OUTPUT SRC-A.
           MOVE "A" TO SA-REC WRITE SA-REC.
           MOVE "C" TO SA-REC WRITE SA-REC.
           CLOSE SRC-A.
           OPEN OUTPUT SRC-B.
           MOVE "B" TO SB-REC WRITE SB-REC.
           MOVE "D" TO SB-REC WRITE SB-REC.
           CLOSE SRC-B.
           OPEN OUTPUT SH-OTH.
           MOVE "S" TO SO-REC WRITE SO-REC.
           CLOSE SH-OTH.
      *> LEG 1 - SORT GIVING, fatal implicit OPEN ('30'), USE procedure:
      *> the USE runs once and the SORT is terminated (GR15) - no WRITE,
      *> no CLOSE, so no '48' and no '42'.
       LEG-1.
           MOVE "L1" TO LEG.
           SORT SRT-FILE ON ASCENDING KEY SRT-REC
               INPUT PROCEDURE IS FEED
               GIVING BAD-U.
           DISPLAY "L1-AFTER=" BU-ST.
      *> LEG 2 - the same with no USE procedure: still terminated, and the
      *> run unit continues (checking is off).
       LEG-2.
           MOVE "L2" TO LEG.
           SORT SRT-FILE ON ASCENDING KEY SRT-REC
               INPUT PROCEDURE IS FEED
               GIVING BAD-N.
           DISPLAY "L2-AFTER=" BN-ST.
      *> LEG 3 - SORT USING a file that does not exist: its implicit OPEN
      *> is '35', FATAL, so the SORT is terminated (GR12 b) before any READ
      *> and before the GIVING phase - OUT-G still holds "OLD".
       LEG-3.
           MOVE "L3" TO LEG.
           PERFORM SEED-OUT.
           SORT SRT-FILE ON ASCENDING KEY SRT-REC
               USING MISS-IN GIVING OUT-G.
           DISPLAY "L3-AFTER=" MI-ST.
           PERFORM SHOW-OUT.
      *> LEG 4 - MERGE USING, nonfatal implicit OPEN ('61'), NO USE
      *> procedure: terminated at once (GR7 a) - SRC-B is never read and
      *> the GIVING file is never opened.
       LEG-4.
           MOVE "L4" TO LEG.
           PERFORM SEED-OUT.
           OPEN EXTEND SH-OTH.
           MERGE SRT-FILE ON ASCENDING KEY SRT-REC
               USING SH-N SRC-B GIVING OUT-G.
           CLOSE SH-OTH.
           DISPLAY "L4-AFTER=" SN-ST.
           PERFORM SHOW-OUT.
      *> LEG 5 - the same with a USE procedure that completes normally:
      *> the MERGE "continues processing as if the exception condition did
      *> not exist" (GR7 a) - and its as-if READ of the connector that did
      *> not open is '47' (14.9.30.4 GR2), fatal: terminated by the
      *> default, after the second USE invocation.
       LEG-5.
           MOVE "L5" TO LEG.
           PERFORM SEED-OUT.
           OPEN EXTEND SH-OTH.
           MERGE SRT-FILE ON ASCENDING KEY SRT-REC
               USING SH-U SRC-B GIVING OUT-G.
           CLOSE SH-OTH.
           DISPLAY "L5-AFTER=" SU-ST.
           PERFORM SHOW-OUT.
      *> LEG 6 - MERGE GIVING two files; the first one's implicit OPEN is
      *> fatal ('30') and its USE procedure completes normally, so that
      *> file is BYPASSED (GR12 a) and the second receives the whole merge.
       LEG-6.
           MOVE "L6" TO LEG.
           PERFORM SEED-OUT.
           MERGE SRT-FILE ON ASCENDING KEY SRT-REC
               USING SRC-A SRC-B GIVING BAD-U OUT-G.
           DISPLAY "L6-AFTER=" BU-ST.
           PERFORM SHOW-OUT.
      *> LEG 7 - the same with no USE procedure for the failed file: GR12
      *> a) bypasses only after a USE that completes normally, so the
      *> default applies - terminated; the second file is never written.
       LEG-7.
           MOVE "L7" TO LEG.
           PERFORM SEED-OUT.
           MERGE SRT-FILE ON ASCENDING KEY SRT-REC
               USING SRC-A SRC-B GIVING BAD-N OUT-G.
           DISPLAY "L7-AFTER=" BN-ST.
           PERFORM SHOW-OUT.
      *> LEG 8 - MERGE GIVING a file whose implicit OPEN is refused '61'
      *> (nonfatal: the file is processed as if the exception did not
      *> exist), so the first as-if WRITE meets a connector that is not
      *> open, '48'.  No USE procedure: "otherwise the MERGE statement is
      *> terminated" (GR12 b) - after ONE write, and with no as-if CLOSE.
       LEG-8.
           MOVE "L8" TO LEG.
           OPEN OUTPUT GV-OTH.
           MOVE "OLD" TO GO-REC WRITE GO-REC.
           CLOSE GV-OTH.
           OPEN INPUT GV-OTH.
           MERGE SRT-FILE ON ASCENDING KEY SRT-REC
               USING SRC-A SRC-B GIVING GV-OUT.
           CLOSE GV-OTH.
           DISPLAY "L8-AFTER=" GV-ST.
           GOBACK.
       FEED-SECT SECTION.
       FEED.
           MOVE "Z" TO SRT-REC RELEASE SRT-REC.
           MOVE "Y" TO SRT-REC RELEASE SRT-REC.
       UTIL-SECT SECTION.
       SEED-OUT.
           OPEN OUTPUT OUT-G.
           MOVE "OLD" TO OG-REC WRITE OG-REC.
           CLOSE OUT-G.
       SHOW-OUT.
           MOVE "N" TO EOF-FLAG.
           OPEN INPUT OUT-G.
           PERFORM UNTIL EOF-FLAG = "Y" OR OG-ST NOT = "00"
               READ OUT-G
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY LEG "-OUT=" OG-REC
               END-READ
           END-PERFORM.
           CLOSE OUT-G.
END PROGRAM PB993STT.
*>--- test
*> id: pb714_sort_using_sharing_read_only
*> rules: [GR-14.9.40.4-12]
*> accept: [2023]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB714SRO.
      *> kb/Work PB714 — the SHARING phrase of SORT's implicit USING OPEN.
      *>
      *> ISO 14.9.40.4 GR12 a): "The processing of the file is initiated.
      *> If the file-control entry for the file has a SHARING clause with
      *> the ALL phrase, the initiation is performed as if an OPEN statement
      *> with the INPUT phrase and the SHARING WITH READ ONLY phrase had
      *> been executed; otherwise, the initiation is performed as if an OPEN
      *> statement with the INPUT phrase and without a SHARING phrase is
      *> executed.  The absence of the SHARING phrase means that the sharing
      *> mode is completely determined by the SHARING clause, if any, in the
      *> file control entry for the file connector referenced by file-name-2."
      *> 14.9.24.4 GR7 a) is the same rule for MERGE — see
      *> pb714_merge_using_sharing_read_only.
      *>
      *> The override is only observable against a connector already
      *> associated with the same physical file, so each leg holds a second
      *> SELECT open across the SORT.  9.1.13.1 makes the refusal readable:
      *> "The value of the I-O status is set during the execution of a
      *> CLOSE, DELETE, OPEN, READ, REWRITE, START, UNLOCK or WRITE
      *> statement and prior to the execution of ... any applicable
      *> exception processing statements", and 12.4.5.8.4 GR1 updates the
      *> FILE STATUS item with it — so the USE procedure GR12 a) invokes
      *> ("If a nonfatal exception condition exists as a result of the
      *> execution of the implicit OPEN statement ... the SORT statement
      *> continues as if the exception condition did not exist") sees the
      *> status THIS open produced.  Each leg's I-ST is seeded "ZZ" first,
      *> so a status that was never stored would be visible as such.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
      *> LEG 1 — the entry HAS the ALL phrase, so the implicit OPEN carries
      *> SHARING WITH READ ONLY.  9.1.15 2): "The sharing with read only
      *> mode restricts concurrent access to a physical file through file
      *> connectors other than this one, to input mode."  The other
      *> connector is open EXTEND, so Table 19 row "SHARING WITH READ ONLY /
      *> INPUT" x column "sharing with all other / extend I-O output" is
      *> Unsuccessful open => 9.1.13.9 item 1 => '61'.  '61' is nonfatal, so
      *> the SORT continues (GR12 a) and the as-if READ of the connector that
      *> did not open is unsuccessful '47' (14.9.30.4 GR2) - FATAL, and GR12
      *> b)'s "If a fatal exception condition exists ... the SORT is
      *> terminated" ends the statement after that USE invocation (kb/Work
      *> PB993): no as-if CLOSE, and the GIVING phase never runs, so F1-OUT
      *> is never created - its OPEN INPUT below answers '35' and the
      *> read-back loop, which stops on any unsuccessful status, counts 0.
           SELECT F1-IN ASSIGN TO "pb714sro1.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               FILE STATUS IS I1-ST.
           SELECT F1-OTH ASSIGN TO "pb714sro1.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS O1-ST.
           SELECT F1-OUT ASSIGN TO "pb714sro1o.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS G1-ST.
      *> LEG 2 — the SAME ALL phrase, but the other connector is open INPUT.
      *> Table 19 row "SHARING WITH READ ONLY / INPUT" x column "sharing
      *> with all other / input" is Normal open, so the sort runs.  This is
      *> what makes the override READ ONLY and not NO OTHER: 9.1.15 2)
      *> refuses only a connector "whose open mode is other than input".
           SELECT F2-IN ASSIGN TO "pb714sro2.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               FILE STATUS IS I2-ST.
           SELECT F2-OTH ASSIGN TO "pb714sro2.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS O2-ST.
           SELECT F2-OUT ASSIGN TO "pb714sro2o.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS G2-ST.
      *> LEG 3 — the "otherwise" arm, and the leg that pins the override as
      *> CONDITIONAL.  It differs from leg 2 in ONE character of source: the
      *> SHARING clause is NO OTHER, not the ALL phrase, so GR12 a)'s
      *> condition is false and the implicit OPEN carries no SHARING phrase
      *> — "the sharing mode is completely determined by the SHARING clause
      *> ... in the file control entry".  9.1.15 1): "The sharing with no
      *> other mode specifies exclusive access to a physical file."  Against
      *> the SAME open-INPUT connector leg 2 tolerates, Table 19 row
      *> "SHARING WITH NO OTHER / EXTEND I-O INPUT OUTPUT" is Unsuccessful
      *> open in every column => '61'.  An implementation that applied READ
      *> ONLY unconditionally would answer '00' here.  From the '61' on, the
      *> leg runs exactly as leg 1: '47', the SORT terminated, no F3-OUT.
           SELECT F3-IN ASSIGN TO "pb714sro3.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH NO OTHER
               FILE STATUS IS I3-ST.
           SELECT F3-OTH ASSIGN TO "pb714sro3.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS O3-ST.
           SELECT F3-OUT ASSIGN TO "pb714sro3o.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS G3-ST.
           SELECT SRT-FILE ASSIGN TO "pb714sros.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F1-IN.
       01 I1-REC   PIC X(5).
       FD F1-OTH.
       01 O1-REC   PIC X(5).
       FD F1-OUT.
       01 G1-REC   PIC X(5).
       FD F2-IN.
       01 I2-REC   PIC X(5).
       FD F2-OTH.
       01 O2-REC   PIC X(5).
       FD F2-OUT.
       01 G2-REC   PIC X(5).
       FD F3-IN.
       01 I3-REC   PIC X(5).
       FD F3-OTH.
       01 O3-REC   PIC X(5).
       FD F3-OUT.
       01 G3-REC   PIC X(5).
       SD SRT-FILE.
       01 SRT-REC  PIC X(5).
       WORKING-STORAGE SECTION.
       01 I1-ST    PIC XX.
       01 O1-ST    PIC XX.
       01 G1-ST    PIC XX.
       01 I2-ST    PIC XX.
       01 O2-ST    PIC XX.
       01 G2-ST    PIC XX.
       01 I3-ST    PIC XX.
       01 O3-ST    PIC XX.
       01 G3-ST    PIC XX.
       01 N        PIC 9 VALUE 0.
       01 EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1-IN.
       D1-PARA.
           DISPLAY "L1-USE=" I1-ST.
       D2-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F2-IN.
       D2-PARA.
           DISPLAY "L2-USE=" I2-ST.
       D3-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F3-IN.
       D3-PARA.
           DISPLAY "L3-USE=" I3-ST.
       END DECLARATIVES.
       MAIN SECTION.
       LEG-1.
           MOVE "ZZ" TO I1-ST.
           OPEN OUTPUT F1-OTH.
           MOVE "CCCCC" TO O1-REC.
           WRITE O1-REC.
           MOVE "AAAAA" TO O1-REC.
           WRITE O1-REC.
           MOVE "BBBBB" TO O1-REC.
           WRITE O1-REC.
           CLOSE F1-OTH.
           OPEN EXTEND F1-OTH.
           SORT SRT-FILE ON ASCENDING KEY SRT-REC
               USING F1-IN GIVING F1-OUT.
           CLOSE F1-OTH.
           MOVE 0 TO N.
           MOVE "N" TO EOF-FLAG.
           OPEN INPUT F1-OUT.
           DISPLAY "L1-OUT-OPEN=" G1-ST.
           PERFORM UNTIL EOF-FLAG = "Y" OR G1-ST NOT = "00"
               READ F1-OUT
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END ADD 1 TO N
               END-READ
           END-PERFORM.
           CLOSE F1-OUT.
           DISPLAY "L1-COUNT=" N " I1=" I1-ST.
       LEG-2.
           MOVE "ZZ" TO I2-ST.
           OPEN OUTPUT F2-OTH.
           MOVE "CCCCC" TO O2-REC.
           WRITE O2-REC.
           MOVE "AAAAA" TO O2-REC.
           WRITE O2-REC.
           MOVE "BBBBB" TO O2-REC.
           WRITE O2-REC.
           CLOSE F2-OTH.
           OPEN INPUT F2-OTH.
           SORT SRT-FILE ON ASCENDING KEY SRT-REC
               USING F2-IN GIVING F2-OUT.
           CLOSE F2-OTH.
           MOVE 0 TO N.
           MOVE "N" TO EOF-FLAG.
           OPEN INPUT F2-OUT.
           PERFORM UNTIL EOF-FLAG = "Y" OR G2-ST NOT = "00"
               READ F2-OUT
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END ADD 1 TO N
                       DISPLAY "L2-REC=" G2-REC
               END-READ
           END-PERFORM.
           CLOSE F2-OUT.
           DISPLAY "L2-COUNT=" N " I2=" I2-ST.
       LEG-3.
           MOVE "ZZ" TO I3-ST.
           OPEN OUTPUT F3-OTH.
           MOVE "CCCCC" TO O3-REC.
           WRITE O3-REC.
           MOVE "AAAAA" TO O3-REC.
           WRITE O3-REC.
           MOVE "BBBBB" TO O3-REC.
           WRITE O3-REC.
           CLOSE F3-OTH.
           OPEN INPUT F3-OTH.
           SORT SRT-FILE ON ASCENDING KEY SRT-REC
               USING F3-IN GIVING F3-OUT.
           CLOSE F3-OTH.
           MOVE 0 TO N.
           MOVE "N" TO EOF-FLAG.
           OPEN INPUT F3-OUT.
           DISPLAY "L3-OUT-OPEN=" G3-ST.
           PERFORM UNTIL EOF-FLAG = "Y" OR G3-ST NOT = "00"
               READ F3-OUT
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END ADD 1 TO N
                       DISPLAY "L3-REC=" G3-REC
               END-READ
           END-PERFORM.
           CLOSE F3-OUT.
           DISPLAY "L3-COUNT=" N " I3=" I3-ST.
           GOBACK.
END PROGRAM PB714SRO.
*>--- test
*> id: pb993-sort-merge-transfer-termination-below-2002
*> rules: [GR-14.9.40.4-12]
*> portable: unverified
*>---
      *> The REJECT half of conformance:cases/14.9.40-SORT/pb993_sort_merge_transfer_termination
      *> (kb/Work PB993). The golden's nonfatal-OPEN legs (14.9.24.4 GR7 a),
      *> GR12 a)/b)) are reachable only through a '61' sharing refusal, and the
      *> SHARING clause that produces it (12.4.5.15; Table 19) is an ISO/IEC
      *> 1989:2002 introduction. At COBOL-85 this source does not describe a
      *> program, so the compiler refuses the clause with COBOL0900 rather
      *> than merging over a sharing mode the edition does not have.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB993N85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SH-N ASSIGN TO "pb993n85s.dat"
               ORGANIZATION IS SEQUENTIAL SHARING WITH ALL OTHER.
           SELECT SRC-B ASSIGN TO "pb993n85b.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT OUT-G ASSIGN TO "pb993n85g.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SRT-FILE ASSIGN TO "pb993n85w.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD SH-N.
       01 SN-REC   PIC X(3).
       FD SRC-B.
       01 SB-REC   PIC X(3).
       FD OUT-G.
       01 OG-REC   PIC X(3).
       SD SRT-FILE.
       01 SRT-REC  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MERGE SRT-FILE ON ASCENDING KEY SRT-REC
               USING SH-N SRC-B GIVING OUT-G.
           STOP RUN.
*>--- test
*> id: pb5612_sort_fatal_io_propagates_by_edition
*> rules: [GR-14.9.40.4-15]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB5612, VCR row 7.133 (DialectBehavior.SortMergeStatementDisposesItsFatalConditions).
      *> 2023 -- §2023:14.6.13.1.3 GR2 (cite.py --check): "If the executed statement is a MERGE or SORT
      *> statement, then the rules for those statements apply."  The verb's rule here says the statement
      *> terminates, so after the declarative the run unit CONTINUES after the statement.
      *> 2014 and 2002 -- §2014:14.6.12.1.2 item 2 and §2002:14.5.12.1.2 GR2 (cite.py --check): "If execution of the
      *> declarative completes normally the execution of the run unit is terminated abnormally"; neither edition
      *> has an item for a MERGE or SORT statement, so the statement is not a special case.
      *> Per edition: .out is the 2023 output; .2014.out ends at the declarative (the run unit is
      *> terminated abnormally; its stderr and exit status are not compared).
      *> SSUB's SORT USING a missing file leaves the implicit OPEN's I-O status '35' (a permanent error,
      *> the fatal EC-I-O-PERMANENT-ERROR); EC-I-O checking is on and >>PROPAGATE ON is in effect.
      *> 2014 and 2002: §2014:14.6.12.1.2 item 3 and §2002:14.5.12.1.2 GR3 (cite.py --check): "the exception
      *>       condition is propagated as if a GOBACK statement with the RAISING LAST EXCEPTION phrase were
      *>       executed", so SMAIN's declarative runs and, completing normally, ends the run unit
      *>       (item 2): "MAIN CAUGHT" and nothing after.
      *> 2023: item 2) of §2023:14.6.13.1.3 sends the condition to the SORT's rules first; the SORT is terminated, the
      *>       condition is not propagated, and SSUB continues: "SSUB CONTINUED FS=35", "MAIN AFTER".
      >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5612PM.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-PERMANENT-ERROR.
       D1P.
           DISPLAY "MAIN CAUGHT " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       M SECTION.
       M1.
           DISPLAY "MAIN START"
           CALL "PB5612PS"
           DISPLAY "MAIN AFTER"
           GOBACK.
       END PROGRAM PB5612PM.
      >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5612PS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INF ASSIGN TO "pb5612-nosuch-in.dat"
               ORGANIZATION SEQUENTIAL
               FILE STATUS IS FS.
           SELECT OUTF ASSIGN TO "pb5612-sort-out.dat"
               ORGANIZATION SEQUENTIAL.
           SELECT SF ASSIGN TO "pb5612-sortwk".
       DATA DIVISION.
       FILE SECTION.
       FD INF.
       01 IR PIC X(4).
       FD OUTF.
       01 OR1 PIC X(4).
       SD SF.
       01 SR.
          05 SK PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
           SORT SF ON ASCENDING KEY SK USING INF GIVING OUTF
           DISPLAY "SSUB CONTINUED FS=" FS
           GOBACK.
       END PROGRAM PB5612PS.
*>--- test
*> id: pb5612_sort_io_status_fatal_by_edition
*> rules: [GR-14.9.40.4-15]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB5612, VCR row 7.133 (DialectBehavior.SortMergeStatementDisposesItsFatalConditions).
      *> 2023 -- §2023:14.6.13.1.3 GR2 (cite.py --check): "If the executed statement is a MERGE or SORT
      *> statement, then the rules for those statements apply."  The verb's rule here says the statement
      *> terminates, so after the declarative the run unit CONTINUES after the statement.
      *> 2014 and 2002 have no item for a MERGE or SORT statement, so the statement is not a special case.
      *> Per edition: .out is the 2023 output; .2014.out and .2002.out are empty (the run unit is terminated
      *> abnormally before any DISPLAY; its stderr and exit status are not compared).
      *> The SORT's GIVING file cannot be created (its directory does not exist): the implicit OPEN
      *> leaves I-O status '30', a permanent error and so the fatal EC-I-O-PERMANENT-ERROR.
      *> §2023:14.9.40.4 GR15 (cite.py --check): "If a fatal exception condition exists for file-name-3 as a
      *> result of the implicit OPEN during file initiation, the SORT is terminated".  EC-I-O checking is
      *> ON and no declarative applies.
      *> 2023: item 2) hands the condition to the SORT, which terminates; the run unit continues, so
      *>       "AFTER BN-ST=30" is displayed.
      *> 2014 and 2002: no applicable declarative, so §2014:14.6.12.1.2 item 4 and §2002:14.5.12.1.2 GR4 (cite.py
      *>       --check): "If checking for the exception condition is enabled, execution of the run unit is
      *>       terminated abnormally" -- nothing is displayed.
      >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5612SIO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT BAD-N ASSIGN TO "pb5612-no-such-dir/n.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS BN-ST.
           SELECT SRT-FILE ASSIGN TO "pb5612sio-f.srt".
       DATA DIVISION.
       FILE SECTION.
       FD BAD-N.
       01 BN-REC PIC X(3).
       SD SRT-FILE.
       01 SRT-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01 BN-ST    PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           SORT SRT-FILE ON ASCENDING KEY SRT-REC
               INPUT PROCEDURE IS FEED
               GIVING BAD-N.
           DISPLAY "AFTER BN-ST=" BN-ST.
           GOBACK.
       FEED.
           MOVE "Z" TO SRT-REC RELEASE SRT-REC.
           MOVE "Y" TO SRT-REC RELEASE SRT-REC.
END PROGRAM PB5612SIO.
*>--- test
*> id: pb714_sort_giving_open_status
*> rules: [GR-14.9.40.4-15]
*> accept: [2023]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB714SGO.
      *> kb/Work PB714 — SORT's implicit GIVING OPEN.
      *>
      *> ISO 14.9.40.4 GR15 a): "The processing of the file is initiated.
      *> The initiation is performed as if an OPEN statement with the OUTPUT
      *> and SHARING WITH NO OTHER phrases had been executed.  This
      *> initiation is performed after the execution of any input
      *> procedure."  9.1.15 1) is what the phrase buys: "The sharing with
      *> no other mode specifies exclusive access to a physical file."
      *>
      *> The exclusive half of that mode — refusing OTHER connectors while
      *> the GIVING file is open — is not reachable from a single-threaded
      *> COBOL program, because no statement of the program's runs between
      *> the implicit OPEN and the implicit CLOSE; CobolFileLockTests
      *> pins it at the registry, where the emitted call lands.  What IS
      *> reachable, and what this golden pins, is the other half: the
      *> as-if OPEN's own I-O status.  9.1.13.1 — "The value of the I-O
      *> status is set during the execution of a CLOSE, DELETE, OPEN, READ,
      *> REWRITE, START, UNLOCK or WRITE statement and prior to the
      *> execution of ... any applicable exception processing statements" —
      *> with 12.4.5.8.4 GR1 puts it in the FILE STATUS item before the USE
      *> procedure GR15's closing paragraph invokes ("If a nonfatal
      *> exception condition exists for file-name-3 as a result of the
      *> implicit OPEN during file initiation, and there is an applicable
      *> USE procedure that completes normally, or no applicable USE
      *> procedure is available, the SORT statement continues").  D-ST is
      *> seeded "ZZ", so an implicit OPEN that stored no status shows as
      *> "ZZ".
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-SRC ASSIGN TO "pb714sgos.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS S-ST.
           SELECT F-DST ASSIGN TO "pb714sgod.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS D-ST.
           SELECT F-OTH ASSIGN TO "pb714sgod.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS O-ST.
           SELECT SRT-FILE ASSIGN TO "pb714sgot.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F-SRC.
       01 S-REC    PIC X(5).
       FD F-DST.
       01 D-REC    PIC X(5).
       FD F-OTH.
       01 O-REC    PIC X(5).
       SD SRT-FILE.
       01 SRT-REC  PIC X(5).
       WORKING-STORAGE SECTION.
       01 S-ST     PIC XX.
       01 D-ST     PIC XX.
       01 O-ST     PIC XX.
       01 N        PIC 9 VALUE 0.
       01 EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       DD-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F-DST.
       DD-PARA.
           DISPLAY "USE-DST=" D-ST.
       END DECLARATIVES.
       MAIN SECTION.
       SEED.
           MOVE "ZZ" TO D-ST.
           OPEN OUTPUT F-SRC.
           MOVE "CCCCC" TO S-REC.
           WRITE S-REC.
           MOVE "AAAAA" TO S-REC.
           WRITE S-REC.
           CLOSE F-SRC.
           OPEN OUTPUT F-OTH.
           MOVE "OLDIE" TO O-REC.
           WRITE O-REC.
           CLOSE F-OTH.
      *> LEG 1 — a second connector holds the GIVING file's physical file
      *> open across the SORT.  Every "Open request" row of Table 19 whose
      *> open mode is OUTPUT is Unsuccessful open in all five columns —
      *> 9.1.13.9 1) e), "An attempt is made to open a physical file in the
      *> output mode and the physical file is currently open by another file
      *> connector" — so the implicit OPEN OUTPUT is refused '61'.  '61' is
      *> nonfatal, so the SORT continues (GR15, above) and its first as-if
      *> WRITE meets a connector that is not open: 14.9.51.4 => '48'.  '48'
      *> is FATAL (9.1.13.1: "any that begin with the digit 3, 4, or 7"),
      *> and SORT has no rule of its own for a failed implicit WRITE other
      *> than the boundary one, so 9.1.13.1's own disposition governs:
      *> "control is transferred to the end of the statement that produced
      *> the fatal exception condition" - the SORT is terminated after that
      *> one USE invocation (kb/Work PB993; 14.6.13.1.3 2): "If the
      *> executed statement is a MERGE or SORT statement, then the rules
      *> for those statements apply").  No further WRITE, no as-if CLOSE:
      *> the last status stored is the WRITE's '48'.
       LEG-1.
           OPEN INPUT F-OTH.
           SORT SRT-FILE ON ASCENDING KEY SRT-REC
               USING F-SRC GIVING F-DST.
           CLOSE F-OTH.
           DISPLAY "L1-DST=" D-ST.
      *> 14.9.27.4 GR25 — "If the execution of the OPEN statement is
      *> unsuccessful, the file is not affected": the refused implicit OPEN
      *> OUTPUT truncated nothing, so the pre-existing record survives.
           PERFORM COUNT-DST.
           DISPLAY "L1-COUNT=" N.
      *> LEG 2 — nothing else is open, so the same SORT runs: OPEN OUTPUT
      *> truncates the GIVING file (14.9.27.4 GR18) and the sorted records
      *> replace it (GR15 b, "The sorted logical records are returned and
      *> written onto the file").
       LEG-2.
           MOVE "ZZ" TO D-ST.
           SORT SRT-FILE ON ASCENDING KEY SRT-REC
               USING F-SRC GIVING F-DST.
           DISPLAY "L2-DST=" D-ST.
           PERFORM COUNT-DST.
           DISPLAY "L2-COUNT=" N.
           GOBACK.
       COUNT-DST.
           MOVE 0 TO N.
           MOVE "N" TO EOF-FLAG.
           OPEN INPUT F-DST.
           PERFORM UNTIL EOF-FLAG = "Y"
               READ F-DST
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END ADD 1 TO N
                       DISPLAY "REC=" D-REC
               END-READ
           END-PERFORM.
           CLOSE F-DST.
END PROGRAM PB714SGO.
*>--- test
*> id: pb994_sort_giving_indexed_io_warning
*> rules: [GR-14.9.40.4-15]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB994 - THE EXECUTED WITNESS FOR THE SUCCESSFUL AS-IF WRITE'S EC-I-O-WARNING HOOK OF A SORT GIVING
      *> FILE (kb/Work PB749 emitted the hook; no sequential GIVING file can produce a nonzero successful status).
      *>   cite.py --check 14.9.40.4 "Each record is written as if a WRITE statement without any optional phrases had
      *>     been executed." -> OK §2023:14.9.40.4 GR15b
      *> 9.1.13.1: "Any I-O status associated with an unsuccessful completion or a nonzero successful completion is
      *> associated with an exception condition" - for a successful completion that is EC-I-O-WARNING - and 14.9.40.4
      *> GR15's closing paragraph performs the implicit functions "such that any associated USE AFTER EXCEPTION/ERROR
      *> procedures are executed". The GIVING file IXG is INDEXED with an ALTERNATE RECORD KEY WITH DUPLICATES, so the
      *> as-if WRITE of a record whose alternate key already exists succeeds with status 02.
      *> WHY THE LEG CAN FAIL (expected values derived from the rules): the records A1x, B2x, C3y reach IXG in prime-key
      *> order (SR9: the first key SK is ASCENDING over the prime key's bytes). Only B2x repeats an alternate key
      *> (AK 'x' after A1x), so exactly ONE write has status 02 and the declarative runs ONCE, DURING the SORT, with
      *> the FILE STATUS item holding 02. A1x and C3y are 00 and run nothing. After the statement the implicit CLOSE has
      *> set the status back to 00. An implementation whose hook was never reached prints no DECL line.
       >>TURN EC-I-O-WARNING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB994IOW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT ASSIGN TO "pb994iow.tmp".
           SELECT IXG ASSIGN TO "pb994iow.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK
               ALTERNATE RECORD KEY IS AK WITH DUPLICATES
               FILE STATUS IS GS.
       DATA DIVISION.
       FILE SECTION.
       SD SRT.
       01 SRT-REC.
          05 SK PIC XX.
          05 SA PIC X.
       FD IXG.
       01 IXG-REC.
          05 IK PIC XX.
          05 AK PIC X.
       WORKING-STORAGE SECTION.
       01 GS PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-WARNING.
       H-P.
           DISPLAY "DECL G=" GS " " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SORT SRT ON ASCENDING KEY SK
               INPUT PROCEDURE FEED
               GIVING IXG.
           DISPLAY "AFTER G=" GS
           GOBACK.
       FEED SECTION.
       FEED-P.
           MOVE "C3y" TO SRT-REC
           RELEASE SRT-REC
           MOVE "A1x" TO SRT-REC
           RELEASE SRT-REC
           MOVE "B2x" TO SRT-REC
           RELEASE SRT-REC.
END PROGRAM PB994IOW.
*>--- test
*> id: w70c_pb1174_table_sort_dynamic_capacity
*> rules: [GR-14.9.40.4-18, GR-14.9.40.4-20]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1174 (sibling sweep) — THE FORMAT-2 TABLE SORT OF A DYNAMIC-CAPACITY TABLE.
      *>
      *> THE RULES, --check validated:
      *>   cite.py --check 14.9.40.3 "Data-name-2 shall have an OCCURS clause in its data description entry"
      *>     -> OK §2023:14.9.40.3 SR13 — an OCCURS DYNAMIC clause (§2023:13.18.38 Format 4) IS an OCCURS clause, so the
      *>     table is a legal data-name-2. The pre-PB1174 binder asked for a FIXED integer and refused it
      *>     (COBOL1757 "neither a SELECTed/SD file nor an OCCURS table").
      *>   cite.py --check 14.9.40.4 "The number of occurrences of table elements referenced by data-name-2 is
      *>     determined by the rules in the OCCURS clause" -> OK §2023:14.9.40.4 GR20 — for a dynamic-capacity table
      *>     that is its CURRENT capacity (§2023:8.5.1.9.1), never the store behind it.
      *> Dynamic-capacity tables are a COBOL-2023 introduction, so the construct has no earlier-edition copy.
      *>
      *> WHY EACH LEG CAN FAIL:
      *>   1  Capacity 3 after three receiving references -> 10 20 30 (ascending), CAPACITY still 3: the sort
      *>      neither grows nor shrinks the table.
      *>   2  DESCENDING over the same three               -> 30 20 10.
      *>   3  A fourth occurrence created by R(4) = 25 and sorted ASCENDING -> 10 20 25 30, capacity 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W70CDYNSRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 R PIC 99 OCCURS DYNAMIC CAPACITY IN RCAP FROM 1 TO 9.
       PROCEDURE DIVISION.
           MOVE 30 TO R(1) MOVE 10 TO R(2) MOVE 20 TO R(3)
           SORT R ASCENDING
           DISPLAY "1 " RCAP " " R(1) " " R(2) " " R(3)
           SORT R DESCENDING
           DISPLAY "2 " R(1) " " R(2) " " R(3)
           MOVE 25 TO R(4)
           SORT R ASCENDING
           DISPLAY "3 " RCAP " " R(1) " " R(2) " " R(3) " " R(4)
           GOBACK.
END PROGRAM W70CDYNSRT.
*>--- test
*> id: w70c_pb1174_table_sort_odo_count
*> rules: [GR-14.9.40.4-18, GR-14.9.40.4-20, GR-14.9.40.4-24]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1174 — THE FORMAT-2 TABLE SORT SORTS THE TABLE'S CURRENT OCCURRENCES, NOT ITS PHYSICAL ARRAY.
      *>
      *> THE RULES, --check validated:
      *>   cite.py --check 14.9.40.4 "The number of occurrences of table elements referenced by data-name-2 is
      *>     determined by the rules in the OCCURS clause" -> OK §2023:14.9.40.4 GR20
      *>   cite.py --check 13.18.38.4 "The value of the data item referenced by data-name-1 represents the current
      *>     number of occurrences of the subject of the entry" -> OK §2023:13.18.38.4 GR7
      *> So with N = 3 the table ITM has three occurrences, and only {30, 10, 50} are sorted; occurrences 4..5 are
      *> not elements of the table at all, so they can never enter occurrences 1..3. (Their content after the
      *> statement is not an occurrence of the sorted table; this implementation leaves it untouched, which the
      *> DISPLAY of 4..5 pins so a change to that choice is seen, not silent.)
      *> The Format-2 SORT is a COBOL-2002 introduction; negative/w70c-pb1174-table-sort-below-2002 pins its
      *> refusal at 85.
      *>
      *> WHY EACH LEG CAN FAIL (the pre-PB1174 build sorted all five physical elements):
      *>   1  N = 3, ASCENDING        -> 10 30 50 | 05 01   (pre-fix: 01 05 10 | 30 50 — two stale values pulled
      *>                                                    into the table, the real 50 pushed out of it)
      *>   2  N = 4, DESCENDING       -> 50 30 10 05 | 01   (the count is read at the statement, not fixed)
      *>   3  N = 1                   -> 50 | 30 10 05 01   (one occurrence is already in order; nothing past it
      *>                                                    moves — pre-fix: 01 05 10 30 50)
      *>   4  N = 7 (above integer-2) under EC-BOUND-ODO checking -> RAISED EC-BOUND-ODO (§2023:13.18.38.4 GR7), and
      *>      the declarative's RESUME NEXT STATEMENT abandons the SORT: 50 30 10 05 01 unchanged.
       >>TURN EC-BOUND-ODO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W70CPB1174.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 5.
       01 TBL.
          05 ITM PIC 9(2) OCCURS 1 TO 5 TIMES DEPENDING ON N.
       01 I PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-ODO.
       D1P.
           DISPLAY "RAISED " FUNCTION EXCEPTION-STATUS.
           RESUME NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           MOVE 30 TO ITM(1) MOVE 10 TO ITM(2) MOVE 50 TO ITM(3)
           MOVE 05 TO ITM(4) MOVE 01 TO ITM(5)
           MOVE 3 TO N
           SORT ITM ASCENDING
           PERFORM SHOW
           MOVE 4 TO N
           SORT ITM DESCENDING
           PERFORM SHOW
           MOVE 1 TO N
           SORT ITM ASCENDING
           PERFORM SHOW
           MOVE 7 TO N
           SORT ITM ASCENDING
           PERFORM SHOW
           GOBACK.
       SHOW.
           MOVE 5 TO N
           DISPLAY ITM(1) " " ITM(2) " " ITM(3) " " ITM(4) " " ITM(5).
END PROGRAM W70CPB1174.
*>--- test
*> id: pb2849_table_sort_carrier_odo_subject
*> rules: [GR-14.9.40.4-18, GR-14.9.40.4-20, GR-14.9.40.4-24, GR-13.18.38.4-7]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB2849 - THE FORMAT-2 TABLE SORT OF AN OCCURS DEPENDING TABLE WHOSE ELEMENTS ARE VARIABLE-LENGTH
      *> CARRIERS, ON ITS SUCCESS PATH AND ON ITS EC-BOUND-ODO EXCEPTION PATH.
      *>
      *> THE RULES, --check validated:
      *>   cite.py --check 14.9.40.4 "The sorted table elements of the table referenced by data-name-2 are placed in
      *>     the table referenced by data-name-2." -> OK §2023:14.9.40.4 GR24
      *>   cite.py --check 14.9.40.4 "The number of occurrences of table elements referenced by data-name-2 is
      *>     determined by the rules in the OCCURS clause" -> OK §2023:14.9.40.4 GR20
      *>   cite.py --check 13.18.38.4 "the value of the data item referenced by data-name-1 shall fall within the
      *>     bounds from integer-1 through integer-2. If the value of the data item does not fall within the
      *>     specified bounds, the EC-BOUND-ODO exception condition is set to exist." -> OK §2023:13.18.38.4 GR7
      *>   cite.py --check 14.9.33.4 "If the NEXT STATEMENT phrase is specified, control is transferred to an
      *>     implicit CONTINUE statement" -> OK §2023:14.9.33.4 GR2
      *>   cite.py --check 8.5.1.11.2 "behaves in all respects as though it were in fact contiguous with its
      *>     neighbors" -> OK §2023:8.5.1.11.2
      *>   cite.py --check 15.50.4 "the returned value is an integer equal to the length of argument-1 in
      *>     alphanumeric character positions" -> OK §2023:15.50.4 RV3
      *> E is an OCCURS DEPENDING table (N, EXTERNAL) and each element holds two dynamic-length items and a
      *> dynamic-capacity table: a variable-length element (§2023:8.5.1.11.2), which the statement moves whole as its
      *> component carrier. An element cannot hold an OCCURS DEPENDING table of its own (§2023:13.18.38.3 SR1 b: the OCCURS
      *> clause shall not be specified in an entry that has an occurs-depending table subordinate to it), so the
      *> table SORT meets a depending table only as the SUBJECT, as here.
      *>
      *> THE OBSERVER. A dynamic-capacity table nested in E has its capacity register inside E (§2023:13.18.38.3 SR30),
      *> which SR31 forbids to subscript, so no reference names ECAP. The capacity shows in the element's own length:
      *> LENGTH of a variable-length element is its contiguous current extent (§2023:8.5.1.11.2; §2023:15.50.4 RV3 counts
      *> alphanumeric positions) = 1 (EK) + the two dynamic-length items + the table's current capacity, and the
      *> element DISPLAYs as that same contiguous image.
      *>
      *> WHY EACH LEG CAN FAIL (expected values derived from the rules, not copied from a run):
      *>   N = 3. Keys 3, 1, 2. Before: 3THREE3ZY (9; capacity 2), 1ONE1Q (6; capacity 1), 2TWO2 (5; capacity 0).
      *>   SORT E ASCENDING KEY EK places the elements, each with its own items and capacity, in key order:
      *>     1ONE1Q (6), 2TWO2 (5), 3THREE3ZY (9)
      *>   a capacity that stayed in its POSITION (2, 1, 0) while the items moved would give the key-1 element
      *>   1+3+1+2 = 7, the key-2 element 1+3+1+1 = 6 and the key-3 element 1+5+1+0 = 7: lengths 7 6 7.
      *>   EXCEPTION PATH. N = 7 is above integer-2 (4): under EC-BOUND-ODO checking the condition is set to exist
      *>   when the subject is referenced (GR7), the declarative displays it and RESUME NEXT STATEMENT continues
      *>   after the SORT (§2023:14.9.33.4 GR2): the statement placed nothing, so the descending order that would have
      *>   reversed the three elements never appears.
       >>TURN EC-BOUND-ODO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2849OD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 EXTERNAL.
       01 BR EXTERNAL.
          05 E OCCURS 1 TO 4 DEPENDING ON N.
             10 EK PIC 9.
             10 ED1 PIC X DYNAMIC LENGTH.
             10 ED2 PIC X DYNAMIC LENGTH.
             10 EP PIC X OCCURS DYNAMIC CAPACITY IN ECAP.
       01 I PIC 9.
       01 SAVED-N PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-ODO.
       D1P.
           DISPLAY "RAISED " FUNCTION EXCEPTION-STATUS.
           RESUME NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           MOVE 3 TO N
           MOVE 3 TO EK OF E(1)
           MOVE 1 TO EK OF E(2)
           MOVE 2 TO EK OF E(3)
           MOVE "THREE" TO ED1(1)
           MOVE "3" TO ED2(1)
           MOVE "Z" TO EP(1, 1)
           MOVE "Y" TO EP(1, 2)
           MOVE "ONE" TO ED1(2)
           MOVE "1" TO ED2(2)
           MOVE "Q" TO EP(2, 1)
           MOVE "TWO" TO ED1(3)
           MOVE "2" TO ED2(3)
           DISPLAY "before"
           PERFORM SHOW
           SORT E ASCENDING KEY EK
           DISPLAY "after N=3"
           PERFORM SHOW
           MOVE 7 TO N
           SORT E DESCENDING KEY EK
           DISPLAY "after N=7"
           PERFORM SHOW
           GOBACK.
       SHOW.
           MOVE N TO SAVED-N
           MOVE 3 TO N
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               DISPLAY "E(" I ") len " FUNCTION LENGTH(E(I)) " " E(I)
           END-PERFORM
           MOVE SAVED-N TO N.
END PROGRAM PB2849OD.
*>--- test
*> id: pb1055_table_sort_nested_dynamic
*> rules: [GR-14.9.40.4-18, GR-14.9.40.4-24]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1055 — A FORMAT-2 TABLE SORT OF A DYNAMIC-CAPACITY TABLE THAT LIES INSIDE ANOTHER TABLE.
      *>
      *> THE RULES, --check validated:
      *>   cite.py --check 14.9.40.4 "The number of occurrences of table elements referenced by data-name-2 is
      *>     determined by the rules in the OCCURS clause." -> OK §2023:14.9.40.4 GR20
      *>   cite.py --check 8.4.2.3.3 "as the rightmost or only subscript of a table in the table format of a SORT
      *>     statement. This is equivalent to omitting the rightmost or only subscript in this context." -> OK
      *>     §2023:8.4.2.3.3 SR6
      *> OCCURS DYNAMIC is a COBOL-2014 construct. The subject DX lies in DROW OCCURS 2, so SORT DX(2) sorts DROW(2)'s
      *> table, whose current number of occurrences is that occurrence's OWN capacity (each outer occurrence holds its
      *> own dynamic table) and nothing past it.
      *> WHY THE LEG CAN FAIL (expected value derived from the rules): DROW(2) is filled to its capacity FROM 3 with
      *> 5, 3, 4, and SORT DX(2) ASCENDING leaves 3 4 5. A sort that took the capacity of the wrong outer occurrence,
      *> or none, would sort a different table or nothing at all.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1055DY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DT.
          05 DROW OCCURS 2.
             10 DX PIC 9 OCCURS DYNAMIC CAPACITY IN DCAP FROM 3 TO 6.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 5 TO DX(2, 1)
           MOVE 3 TO DX(2, 2)
           MOVE 4 TO DX(2, 3)
           SORT DX(2) ASCENDING
           DISPLAY "A " DX(2, 1) DX(2, 2) DX(2, 3)
           GOBACK.
END PROGRAM PB1055DY.
