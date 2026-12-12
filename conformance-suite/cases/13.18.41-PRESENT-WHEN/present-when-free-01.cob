*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4517-present-when-function-at-85
*> rules: [FMT-13.18.41.2]
*> portable: unverified
*>---
      *> kb/Work PB4517 - a PRESENT WHEN condition-1 that references an
      *> intrinsic function. ISO 13.18.41 Format 1 is a COBOL-2002
      *> introduction (the report-present-when-2002 gate), so below 2002
      *> the program is refused by that gate (COBOL0900) - not by the
      *> function, which the clause's condition-1 admits at every edition
      *> that has the clause (pb4517-report-clause-functions, at 2002).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4517P85.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPT ASSIGN TO "pb4517-85.txt".
DATA DIVISION.
FILE SECTION.
FD RPT REPORT IS R.
WORKING-STORAGE SECTION.
01 WS-N PIC 9 VALUE 0.
REPORT SECTION.
RD R.
01 D TYPE IS DETAIL LINE PLUS 1.
   05 COLUMN 1 PIC 9 SOURCE WS-N.
   05 COLUMN 3 PIC X(3) VALUE "ODD" PRESENT WHEN FUNCTION MOD (WS-N, 2) = 1.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT RPT
    INITIATE R
    MOVE 1 TO WS-N
    GENERATE D
    TERMINATE R
    CLOSE RPT
    STOP RUN.
*>--- test
*> id: present-when-at-85
*> rules: [FMT-13.18.41.2]
*> portable: unverified
*>---
      *> ISO §2023:13.18.41 Format 1 — the report-group PRESENT WHEN clause is a
      *> COBOL-2002 introduction (the 2002 RW modernization; PRESENT itself is
      *> §2023:8.9-reserved "added 2002"). Below 2002 the recognition gate rejects
      *> (COBOL0900, VersionConformancePass ParseArm).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWPW85P10RP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "rwpw85-p10rp.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 W-F PIC 9 VALUE 1.
       REPORT SECTION.
       RD R-1.
       01 D-1 TYPE DE.
          03 LINE PLUS 1.
             05 COLUMN 1 PIC X(2) VALUE "OK"
                PRESENT WHEN W-F = 1.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE D-1.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb4517-report-clause-functions
*> rules: [FMT-13.18.41.2, GR-13.18.41.4-2, GR-13.18.53.4-1, GR-13.18.53.4-2, GR-13.18.54.4-6, GR-13.18.64.4-3, GR-13.18.12.4-3, GR-8.4.3.2.4-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB4517 - a function-identifier in a report clause
      *> operand is evaluated at EACH evaluation of the clause: in a
      *> PRESENT WHEN condition (an intrinsic and a user function), in
      *> a SOURCE operand and in its subscript, in a SUM operand, in the
      *> SOURCE of an entry a SUM rolls up, in a VARYING FROM / BY, and
      *> in the subscript of the CODE clause's identifier-1.
      *>
      *> condition-1 is any condition (13.18.41.2 Format 1), and
      *> "condition-1 of each PRESENT WHEN clause is evaluated before
      *> the processing of any LINE clauses for the report group"
      *>   cite.py: OK  13.18.41.4 2)  (General rules)
      *> "it specifies the sending operand of an implicit MOVE statement
      *> in which the data item referenced by identifier-1 is moved to
      *> the printable item"
      *>   cite.py: OK  13.18.53.4 1)  (General rules)
      *> "Arithmetic-expression-1 specifies the operand of an implicit
      *> COMPUTE statement that is executed implicitly whenever the
      *> associated item is printed."
      *>   cite.py: OK  13.18.53.4 2)  (General rules)
      *> "the value added is that of the operand of the SOURCE or VALUE
      *> clause"
      *>   cite.py: OK  13.18.54.4 6)  (General rules)
      *> "the value of arithmetic-expression-2 is added to data-name-1"
      *>   cite.py: OK  13.18.64.4 3)  (General rules)
      *> "If identifier-1 is specified, it is evaluated at the start of
      *> the processing for each body group"
      *>   cite.py: OK  13.18.12.4 3)  (General rules)
      *> "A function-identifier references a temporary data item whose
      *> value is determined when the function is referenced at runtime."
      *>   cite.py: OK  8.4.3.2.4 1)  (General rules)
      *>
      *> DERIVATION. PB4517TW returns twice its argument. R-A's detail is
      *> generated for WS-N = 1, 2, 3:
      *>   col 1  WS-N                                 01 02 03
      *>   col 4  WS-T (MOD (WS-N, 2) + 1) of EVNODD   ODD EVN ODD
      *>   col 8  PB4517TW (WS-N)                      02 04 06
      *>   col 11 "ODD" present when MOD (WS-N, 2) = 1 yes no yes
      *>   col 15 "BIG" present when PB4517TW (WS-N) > 4  no no yes
      *>   col 19 DT = PB4517TW (WS-N)                 02 04 06
      *> TERMINATE prints CF FINAL two lines down, with WS-N = 4 (the
      *> PERFORM's last augment): SUM PB4517TW (WS-N) added at each
      *> GENERATE is 2 + 4 + 6 = 012; SUM DT rolls DT's 2 + 4 + 6 = 012;
      *> V FROM PB4517TW (WS-N) = 8 BY PB4517TW (1) = 2 is 08 10 12.
      *> R-B's CODE is WS-C (MOD (WS-N, 2) + 1) of "AB" at each detail:
      *> B, A, B ahead of 01, 02, 03.
      *> WHY EACH LEG FAILS. Before PB4517 PRESENT WHEN FUNCTION was
      *> refused COBOL0899, and the other operands bound outside every
      *> statement, so their steps (the activation, the subscript store)
      *> were hoisted into the FIRST procedure statement and never ran
      *> at a presentation: a SOURCE WS-T (FUNCTION MOD ...) printed
      *> spaces and a SOURCE FUNCTION user-function printed 0 on every
      *> line. A leg that evaluates its function once, or before the
      *> PERFORM, prints a value the derivation above does not give.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB4517TW.
DATA DIVISION.
LINKAGE SECTION.
01 N PIC 99.
01 R PIC 99.
PROCEDURE DIVISION USING N RETURNING R.
P0.
    COMPUTE R = N * 2
    GOBACK.
END FUNCTION PB4517TW.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4517PW.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION PB4517TW.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRA ASSIGN TO "pb4517a.txt".
    SELECT PRB ASSIGN TO "pb4517b.txt".
    SELECT CHA ASSIGN TO "pb4517a.txt".
    SELECT CHB ASSIGN TO "pb4517b.txt".
DATA DIVISION.
FILE SECTION.
FD PRA REPORT IS R-A.
FD PRB REPORT IS R-B.
FD CHA.
01 CHA-REC PIC X.
FD CHB.
01 CHB-REC PIC X.
WORKING-STORAGE SECTION.
01 WS-N    PIC 99 VALUE 0.
01 WS-TT   VALUE "EVNODD".
   05 WS-T PIC X(3) OCCURS 2.
01 WS-CC   VALUE "AB".
   05 WS-C PIC X OCCURS 2.
01 WS-EOF  PIC X VALUE "N".
01 WS-B    PIC X.
01 WS-I    PIC 99 VALUE 0.
01 WS-LN   PIC 99 VALUE 0.
01 WS-LINE PIC X(24) VALUE SPACES.
REPORT SECTION.
RD R-A CONTROL FINAL.
01 DE-A TYPE DE LINE PLUS 1.
   03 COLUMN 1 PIC 99 SOURCE WS-N.
   03 COLUMN 4 PIC X(3) SOURCE WS-T (FUNCTION MOD (WS-N, 2) + 1).
   03 COLUMN 8 PIC 99 SOURCE FUNCTION PB4517TW (WS-N).
   03 COLUMN 11 PIC X(3) VALUE "ODD" PRESENT WHEN FUNCTION MOD (WS-N, 2) = 1.
   03 COLUMN 15 PIC X(3) VALUE "BIG" PRESENT WHEN FUNCTION PB4517TW (WS-N) > 4.
   03 DT COLUMN 19 PIC 99 SOURCE FUNCTION PB4517TW (WS-N).
01 TYPE CF FINAL LINE PLUS 2.
   03 COLUMN 1 PIC X(3) VALUE "TOT".
   03 COLUMN 5 PIC 999 SUM FUNCTION PB4517TW (WS-N).
   03 COLUMN 9 PIC 999 SUM DT.
   03 COLUMN 13 PIC 99 OCCURS 3 STEP 3
      VARYING V FROM FUNCTION PB4517TW (WS-N) BY FUNCTION PB4517TW (1)
      SOURCE V.
RD R-B CODE WS-C (FUNCTION MOD (WS-N, 2) + 1).
01 DE-B TYPE DE LINE PLUS 1.
   03 COLUMN 1 PIC 99 SOURCE WS-N.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT PRA PRB
    INITIATE R-A R-B
    PERFORM VARYING WS-N FROM 1 BY 1 UNTIL WS-N > 3
        GENERATE DE-A
        GENERATE DE-B
    END-PERFORM
    TERMINATE R-A R-B
    CLOSE PRA PRB
    DISPLAY "R-A"
    OPEN INPUT CHA
    PERFORM UNTIL WS-EOF = "Y"
        READ CHA
            AT END MOVE "Y" TO WS-EOF
            NOT AT END MOVE CHA-REC TO WS-B PERFORM TAKE-BYTE
        END-READ
    END-PERFORM
    CLOSE CHA
    PERFORM END-FILE
    DISPLAY "R-B"
    MOVE "N" TO WS-EOF
    OPEN INPUT CHB
    PERFORM UNTIL WS-EOF = "Y"
        READ CHB
            AT END MOVE "Y" TO WS-EOF
            NOT AT END MOVE CHB-REC TO WS-B PERFORM TAKE-BYTE
        END-READ
    END-PERFORM
    CLOSE CHB
    PERFORM END-FILE
    GOBACK.
TAKE-BYTE.
    IF WS-B = X"0A"
        PERFORM SHOW-LINE
    ELSE
        IF WS-B NOT = X"0D"
            ADD 1 TO WS-I
            MOVE WS-B TO WS-LINE (WS-I:1)
        END-IF
    END-IF.
SHOW-LINE.
    ADD 1 TO WS-LN
    IF WS-LINE NOT = SPACES
        DISPLAY "LINE " WS-LN " [" WS-LINE (1:20) "]"
    END-IF
    MOVE SPACES TO WS-LINE
    MOVE 0 TO WS-I.
END-FILE.
    IF WS-I > 0
        PERFORM SHOW-LINE
    END-IF
    MOVE 0 TO WS-LN.
END PROGRAM PB4517PW.
*>--- test
*> id: pb1272_present_when_snapshot
*> rules: [GR-13.18.41.1-1, GR-13.18.41.4-2, GR-13.18.41.4-3, GR-13.18.54.4-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1272 - PRESENT WHEN is ONE presence snapshot per
      *> report group presentation, taken before any LINE clause is
      *> processed, and a report group whose every LINE is absent is
      *> still PROCESSED (its own sum counters reset) when its level-01
      *> entry is present.
      *>
      *> "If a report group contains any entries that have a PRESENT
      *> WHEN clause, condition-1 of each PRESENT WHEN clause is
      *> evaluated before the processing of any LINE clauses for the
      *> report group"
      *>   cite.py: OK  §2023:13.18.41.4 GR2  (General rules)
      *> "Furthermore, if the entry is a level-01 entry, the effect on
      *> processing is as though the entire report group description
      *> were omitted."
      *>   cite.py: OK  §2023:13.18.41.4 GR2b  (General rules)
      *> "the sum counter is reset to zero and the size error indicator
      *> is unset at the end of the processing of the report group in
      *> which it is printed"
      *>   cite.py: OK  §2023:13.18.54.4 GR2  (General rules)
      *>
      *> DERIVATION, report R-A (PAGE LIMIT 6, FIRST DETAIL 2, LAST
      *> DETAIL 4). The page heading's USE BEFORE REPORTING declarative
      *> sets WS-F to 1; every GENERATE is preceded by MOVE 0 TO WS-F.
      *> GENERATE 1 prints the page heading first (WS-F = 1), so detail
      *> 1 has no OPT. Details 2 and 3 print OPT on lines 3 and 4. The
      *> 4th detail's condition is evaluated with WS-F = 0 BEFORE its
      *> page fit test (4 + 1 > LAST DETAIL 4) advances the page and
      *> runs the page heading's declarative, so it still prints OPT;
      *> the 5th too. Fails with "4" (no OPT) if the item's condition is
      *> evaluated after the page advance.
      *> DERIVATION, report R-B. CF WS-K's 01 entry is present; its one
      *> LINE is absent while WS-SHOW = 0. CNT (a sum counter with no
      *> COLUMN, printed nowhere, so it resets at the end of CF WS-K)
      *> totals WS-AMT: K=1 AMT 1 -> 1, K=1 AMT 2 -> 3, K=2 AMT 4: the
      *> break processes CF WS-K (nothing prints), CNT resets, then the
      *> GENERATE adds 4 -> 4. WS-SHOW = 1, K=3 AMT 1: BRK prints, CNT
      *> resets, +1 -> 1. Fails with "CNT=07" if a control footing whose
      *> every line is absent skips its end-of-group processing.
      *> Only non-blank lines are displayed, with their page line.
      *> A sum counter is a signed USAGE DISPLAY item (docs/CONFORMANCE.md A.4.11, kb/Work PB1943: 13.18.54.4 GR1
      *> gives it no usage and a sign), so DISPLAY CNT shows the digits with the operational sign on the last one,
      *> as for any signed DISPLAY item: positive 1, 3, 4 are "0A", "0C", "0D" in the default IBM overpunch
      *> convention (--sign-encoding ibm); the values are the derivation's 1, 3, 4, 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1272T.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRA ASSIGN TO "pb1272a.txt".
           SELECT PRB ASSIGN TO "pb1272b.txt".
           SELECT CHA ASSIGN TO "pb1272a.txt".
           SELECT CHB ASSIGN TO "pb1272b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRA REPORT IS R-A.
       FD  PRB REPORT IS R-B.
       FD  CHA.
       01  CHA-REC PIC X.
       FD  CHB.
       01  CHB-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-F    PIC 9     VALUE 0.
       01  WS-N    PIC 9     VALUE 0.
       01  WS-K    PIC 9     VALUE 1.
       01  WS-AMT  PIC 9     VALUE 0.
       01  WS-SHOW PIC 9     VALUE 0.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-B    PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       REPORT SECTION.
       RD  R-A PAGE LIMIT IS 6 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 4.
       01  PH-A TYPE PH.
           02  LINE 1.
               03  COLUMN 1 PIC X(2) VALUE "PH".
       01  DE-A TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9 SOURCE WS-N.
               03  COLUMN 3 PIC X(3) VALUE "OPT"
                   PRESENT WHEN WS-F = 0.
       RD  R-B CONTROL IS WS-K PAGE LIMIT IS 20 LINES.
       01  DE-B TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 9 SOURCE WS-K.
       01  CF-B TYPE CF WS-K.
           03  CNT PIC 99 SUM WS-AMT.
           03  LINE PLUS 1 PRESENT WHEN WS-SHOW = 1.
               04  COLUMN 1 PIC X(3) VALUE "BRK".
       PROCEDURE DIVISION.
       DECLARATIVES.
       BR-PH SECTION.
           USE BEFORE REPORTING PH-A.
       BR-PH-P.
           MOVE 1 TO WS-F.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT PRA.
           INITIATE R-A.
           MOVE 1 TO WS-N MOVE 0 TO WS-F GENERATE DE-A.
           MOVE 2 TO WS-N MOVE 0 TO WS-F GENERATE DE-A.
           MOVE 3 TO WS-N MOVE 0 TO WS-F GENERATE DE-A.
           MOVE 4 TO WS-N MOVE 0 TO WS-F GENERATE DE-A.
           MOVE 5 TO WS-N MOVE 0 TO WS-F GENERATE DE-A.
           TERMINATE R-A.
           CLOSE PRA.
           OPEN OUTPUT PRB.
           INITIATE R-B.
           MOVE 1 TO WS-K MOVE 1 TO WS-AMT GENERATE DE-B.
           DISPLAY "CNT=" CNT.
           MOVE 1 TO WS-K MOVE 2 TO WS-AMT GENERATE DE-B.
           DISPLAY "CNT=" CNT.
           MOVE 2 TO WS-K MOVE 4 TO WS-AMT GENERATE DE-B.
           DISPLAY "CNT=" CNT.
           MOVE 1 TO WS-SHOW.
           MOVE 3 TO WS-K MOVE 1 TO WS-AMT GENERATE DE-B.
           DISPLAY "CNT=" CNT.
           TERMINATE R-B.
           CLOSE PRB.
           DISPLAY "R-A".
           OPEN INPUT CHA.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHA
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END MOVE CHA-REC TO WS-B PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHA.
           PERFORM END-FILE.
           DISPLAY "R-B".
           MOVE "N" TO WS-EOF.
           OPEN INPUT CHB.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHB
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END MOVE CHB-REC TO WS-B PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHB.
           PERFORM END-FILE.
           GOBACK.
       TAKE-BYTE.
           IF WS-B = X"0A"
               PERFORM SHOW-LINE
           ELSE
               IF WS-B = X"0C"
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   DISPLAY "(page)"
                   MOVE 0 TO WS-LN
               ELSE
                   IF WS-B NOT = X"0D"
                       ADD 1 TO WS-I
                       MOVE WS-B TO WS-LINE(WS-I:1)
                   END-IF
               END-IF
           END-IF.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               DISPLAY "LINE " WS-LN " [" WS-LINE(1:6) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END-FILE.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           MOVE 0 TO WS-LN.
END PROGRAM PB1272T.
*>--- test
*> id: declined-validate-present-when
*> rules: [GR-13.18.41.1-2, SR-13.18.41.3-1, GR-13.18.41.4-1, GR-13.18.41.4-4, GR-13.18.41.4-5, GR-13.18.41.4-6, FMT-13.18.41.2]
*> portable: unverified
*>---
*> ISO 13.18.41 PRESENT WHEN, FORMAT 2 (validation) - Annex A.4.14 item 5. The SHARED-CLAUSE half of the
*> pair: format 1 (report-writer) has the SAME spelling and IS supported (A.4.11 item 14; CONFORMANCE.md 5
*> records report writer as Partial with it implemented). The two are told apart by WHERE the clause is
*> written, and this entry is in WORKING-STORAGE. The other half is pinned by the POSITIVE control
*> conformance-suite/cases/_unassigned/declined_rw_present_varying_control.cob, which must keep compiling and running.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DCLPRES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-F PIC 9.
       01 WS-REC.
          05 WS-A PIC X(4) PRESENT WHEN WS-F = 1.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
