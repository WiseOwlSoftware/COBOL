      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5775-generate-homonym
      *> rules: [FMT-14.9.16.2, SR-14.9.16.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5775. §2023:8.4.2.2.3 SR1 (cite.py: OK): "uniqueness shall be
      *> established through a sequence of qualifiers that precludes any
      *> ambiguity of reference". Working-Storage DA and report group DA are two
      *> declarations of one user-defined name, and GENERATE DA
      *> names it unqualified: refused; DA OF R1 is the report entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5775E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "m4.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 DA PIC X VALUE "W".
       REPORT SECTION.
       RD R-1.
       01 DA TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "DET".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DA.
           TERMINATE R-1.
           CLOSE RPT.
           DISPLAY "RAN".
           STOP RUN.
      *>--- test
      *> id: l1c12_generate_detail_and_summary
      *> rules: [GR-14.9.16.4-2, FMT-14.9.16.2]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:14.9.16.2 / §2023:14.9.16.4 GR2 — GENERATE data-name-1 and
      *>   GENERATE report-name-1 (summary reporting)
      *>
      *> FORMAT (§2023:14.9.16.2): GENERATE { data-name-1 | report-name-1 } —
      *>   both alternatives are written below:
      *> GENERATE DE1 (a detail report group, SR1) and GENERATE R-1 (a
      *>   report-name whose RD has a CONTROL
      *> clause, SR2).
      *>   cite.py --check 14.9.16.2 "GENERATE"
      *>     -> OK  §2023:14.9.16.2   (General format)
      *>   cite.py --check 14.9.16.3 "Data-name-1 shall name a detail
      *>     report group."
      *>     -> OK  §2023:14.9.16.3 SR1  (Syntax rules)
      *>   cite.py --check 14.9.16.3 "Report-name-1 may be used only if
      *>     the referenced report description
      *>     entry contains a CONTROL clause."  -> OK  §2023:14.9.16.3 SR2
      *>       (Syntax rules)
      *> GR2: "Execution of a GENERATE report-name-1 statement results
      *>   in the same processing as for a
      *> GENERATE data-name statement for the same report, except that
      *>   no detail is printed."
      *>   cite.py --check 14.9.16.4 "Execution of a GENERATE
      *>     report-name-1 statement results in the same
      *>     processing as for a GENERATE data-name statement for the
      *>       same report, except that no detail is
      *>     printed."  -> OK  §2023:14.9.16.4 GR2  (General rules)
      *> GR4 c)/d) (first GENERATE after INITIATE): "each control
      *>   heading is printed, wherever defined, in
      *> order from major to minor" ... "The specified detail is
      *>   printed, unless summary reporting is
      *> specified."  (cite.py prints these sub-items under the label
      *>   "4) a)")
      *>   cite.py --check 14.9.16.4 "each control heading is printed,
      *>     wherever defined, in order from major
      *>     to minor"  -> OK  §2023:14.9.16.4 GR4a  (General rules)
      *>   cite.py --check 14.9.16.4 "The specified detail is printed,
      *>     unless summary reporting is
      *>     specified."  -> OK  §2023:14.9.16.4 GR4a  (General rules)
      *> GR5 a)/b) (subsequent GENERATEs): "each control footing and
      *>   control heading is printed, if defined,
      *> up to the level of the control break" and the detail unless
      *>   summary reporting.
      *>   cite.py --check 14.9.16.4 "each control footing and control
      *>     heading is printed, if defined, up to
      *>     the level of the control break"  -> OK  §2023:14.9.16.4 GR5a
      *>       (General rules)
      *>
      *> The report is not divided into pages (no PAGE clause), so no
      *>   page heading/footing/fit test applies
      *> (GR6).  Every group is LINE PLUS 1, so each printed group is
      *>   one line.  The report file is read back
      *> byte by byte and each non-empty line is DISPLAYed.
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT (K1 is the only control):
      *>   K1=1, GENERATE R-1  : the chronologically first GENERATE ->
      *>     GR4 c) prints CH1 ("CH1"), GR4 d)
      *>                         prints NO detail (summary reporting).
      *>                           => CH1
      *>   K1=1, GENERATE DE1  : no break; GR5 b) prints the detail.
      *>     => DE1
      *>   K1=2, GENERATE R-1  : break on K1 -> GR5 a) CF1 then CH1 (now
      *>     K1=2);
      *>                         GR5 b) NO detail.
      *>                           => CF, CH2
      *>   K1=2, GENERATE DE1  : no break; detail.
      *>     => DE2
      *>   K1=2, GENERATE R-1  : no break, summary -> nothing at all (a
      *>     wrong implementation that printed the
      *>                         detail would add a second DE2 here).
      *>   TERMINATE           : final control footing CF1 (§2023:14.9.46.4).
      *>     => CF
      *> The CF line carries only a literal so it does not depend on the
      *>   §2023:13.18.16 prior-value rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C12A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D SYM-X0C
               ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "L1C12A.RPT".
           SELECT CHK ASSIGN TO "L1C12A.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  K1      PIC 9     VALUE 1.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R-1 CONTROL IS K1.
       01  CH1 TYPE CONTROL HEADING K1 LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "CH".
           02  COLUMN 3 PIC 9 SOURCE K1.
       01  DE1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "DE".
           02  COLUMN 3 PIC 9 SOURCE K1.
       01  CF1 TYPE CONTROL FOOTING K1 LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "CF".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE R-1.
           GENERATE DE1.
           MOVE 2 TO K1.
           GENERATE R-1.
           GENERATE DE1.
           GENERATE R-1.
           TERMINATE R-1.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
           EXIT PROGRAM.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-X0D AND CHK-REC NOT = SYM-X0C
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
       END PROGRAM L1C12A.
      *>--- test
      *> id: pb1131_control_break_collating_85
      *> rules: [GR-14.9.16.4-3]
      *> accept: [85, 2002]
      *>---
      *> kb/Work PB1131 - a CONTROL break is sensed by the program's own
      *> comparison: under a PROGRAM COLLATING SEQUENCE whose alphabet
      *> ranks two characters equal (ALSO), a change between them is
      *> NOT a control break.
      *>
      *> "Subsequent executions of any GENERATE statement for that report
      *> automatically test the current value of each control data item,
      *> in order major to minor, for equality with the corresponding
      *> prior control."
      *>   cite.py: OK  §2023:13.18.16.4 GR3  (General rules)
      *> "The alphanumeric program collating sequence and national program
      *> collating sequence are used to determine the truth value of any
      *> alphanumeric comparisons and national comparisons, respectively,
      *> that are: ... c) Implicitly specified by the presence of a
      *> CONTROL clause in a report description entry."
      *>   cite.py: OK  §2023:12.3.6.4 GR11c  (General rules)
      *>
      *> DERIVATION. Alphabet SEQ-AB gives "A" and "B" ONE ordinal
      *> position (ALSO), so the relation WS-K = "B" is true when WS-K
      *> holds "A" (the IF leg below shows it). The control item takes
      *> the values A, B, C, C across four GENERATEs:
      *>   GENERATE 1 (A) saves the prior;           -> "DE A"
      *>   GENERATE 2 (B) compares EQUAL: no break;  -> "DE B"
      *>   GENERATE 3 (C) differs: CF with the prior value, the running
      *>     count of the ended group (2), then the detail;
      *>                                   -> "CF A 2", "DE C"
      *>   GENERATE 4 (C) no break;                  -> "DE C"
      *>   TERMINATE: the final control footing.     -> "CF C 2"
      *> The CF's COLUMN 4 SOURCE WS-K prints the prior control (GR4 a)).
      *> Fails if the break is sensed by a code-unit compare of the two
      *> images (the defect: an extra "CF A 1" after the first detail).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1131C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE IS SEQ-AB.
       SPECIAL-NAMES.
           ALPHABET SEQ-AB IS "A" ALSO "B", "C", "D"
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D SYM-X0C
               ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1131c.txt".
           SELECT CHK ASSIGN TO "pb1131c.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-K    PIC X     VALUE "A".
       01  WS-CNT  PIC 9     VALUE 0.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(10) VALUE SPACES.
       REPORT SECTION.
       RD  R-1 CONTROL IS WS-K.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DE".
           02  COLUMN 4 PIC X SOURCE WS-K.
       01  TYPE CF WS-K LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "CF".
           02  COLUMN 4 PIC X SOURCE WS-K.
           02  COLUMN 6 PIC 9 SUM WS-CNT.
       PROCEDURE DIVISION.
       MAIN-P.
           IF WS-K = "B"
               DISPLAY "A = B UNDER SEQ-AB"
           ELSE
               DISPLAY "A NOT = B"
           END-IF.
           MOVE 1 TO WS-CNT.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DE-1.
           MOVE "B" TO WS-K.
           GENERATE DE-1.
           MOVE "C" TO WS-K.
           GENERATE DE-1.
           GENERATE DE-1.
           TERMINATE R-1.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           EXIT PROGRAM.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-X0D AND CHK-REC NOT = SYM-X0C
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           DISPLAY "[" WS-LINE(1:6) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB1131C.
      *>--- test
      *> id: pb5078-generate-report-two-details
      *> rules: [SR-14.9.16.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5078 - 1985:XIII.3.20.3 SR6: "When a GENERATE report-name statement is specified in the Procedure Division, the
      *> corresponding report description entry must include no more than one detail report group." (cite.py: OK). The report holds two
      *> details. COBOL-2002 and later keep only the CONTROL-clause condition (2023:14.9.16.3 SR2), so GENERATE RPT is legal there.
      *> conformance:pb5078-generate-report-two-details-legal is the legal side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5078FN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5078FN.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       01  DET2 TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "MORE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE RPT.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: pb5078-generate-report-two-details-legal
      *> rules: [SR-14.9.16.3-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5078 - 1985:XIII.3.20.3 SR6: "When a GENERATE report-name statement is specified in the Procedure Division, the
      *> corresponding report description entry must include no more than one detail report group." (cite.py: OK). The report holds two
      *> details. COBOL-2002 and later keep only the CONTROL-clause condition (2023:14.9.16.3 SR2), so GENERATE RPT is legal there.
      *> conformance:pb5078-generate-report-two-details is the refused side at COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5078FL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5078FL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       01  DET2 TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "MORE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE RPT.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "OK"
           GOBACK.
       END PROGRAM PB5078FL.
