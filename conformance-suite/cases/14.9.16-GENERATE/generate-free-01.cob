*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb326_ec_report_active_inactive
*> rules: [GR-14.9.16.4-7, GR-14.9.21.4-2, GR-14.9.21.4-4, GR-14.9.46.4-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> The two report-state preconditions of the RWCS verbs, both catalogued names with no raise site before
      *> kb/Work PB326 (the same shape as EC-REPORT-FILE-MODE — one funnel now serves all four).
      *>
      *> §2023:14.9.21.4 GR2: "An INITIATE statement shall not be executed if report-name-1 is in the active state.
      *> If it is in the active state, the EC-REPORT-ACTIVE exception condition is set to exist and the
      *> execution of the INITIATE statement has no other effect."
      *> §2023:14.9.16.4 GR7: "The report associated with data-name-1 or report-name-1 shall be in the active state.
      *> If it is not, the EC-REPORT-INACTIVE exception condition is set to exist, if it is enabled."
      *> §2023:14.9.46.4 GR1: "The TERMINATE statement may be executed only for a report that is in the active state.
      *> If the report is not in the active state, the EC-REPORT-INACTIVE exception condition is set to exist
      *> and the execution of the statement is unsuccessful."
      *>
      *> Both are Fatal in Table 13, so each declarative runs and RESUME AT NEXT STATEMENT (§2023:14.9.33) continues.
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT, statement by statement.  OPEN OUTPUT then INITIATE succeeds
      *> (§2023:14.9.21.4 GR4 — the report becomes active).  The SECOND INITIATE hits GR2: EC-REPORT-ACTIVE, and "no
      *> other effect" — in particular GR1a-c do NOT re-run, so the sum counter keeps the 4 it accumulated and
      *> the second GENERATE's control footing prints S=008, not S=004.  GENERATE then TERMINATE run normally.
      *> The SECOND TERMINATE hits §2023:14.9.46.4 GR1 (EC-REPORT-INACTIVE, unsuccessful) and the GENERATE after it
      *> hits §2023:14.9.16.4 GR7 (EC-REPORT-INACTIVE) — neither adds a line.  Expected, in execution order:
      *> HANDLED-A, HANDLED-I, HANDLED-I, DONE, then the two detail lines and the one control footing.
      >>TURN EC-REPORT-ACTIVE EC-REPORT-INACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB326ACTINACT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb326-act.rpt".
           SELECT RBACK ASSIGN TO "pb326-act.rpt"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-ACT.
       FD RBACK.
       01 RB-REC PIC X(30).
       WORKING-STORAGE SECTION.
       01 WS-G   PIC 9 VALUE 1.
       01 WS-N   PIC 9 VALUE 4.
       01 WS-EOF PIC 9 VALUE 0.
       REPORT SECTION.
       RD R-ACT CONTROL IS WS-G
           PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "D=".
          02 COLUMN 3 PIC 9 SOURCE IS WS-N.
       01 TYPE CF WS-G LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "S=".
          02 COLUMN 3 PIC 999 SUM WS-N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       HA SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-ACTIVE.
       HA-P.
           DISPLAY "HANDLED-A=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       HI SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-INACTIVE.
       HI-P.
           DISPLAY "HANDLED-I=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R-ACT.
           GENERATE DET-A.
           INITIATE R-ACT.
           GENERATE DET-A.
           TERMINATE R-ACT.
           TERMINATE R-ACT.
           GENERATE DET-A.
           CLOSE RPT.
           DISPLAY "DONE".
      *> The report content, blank lines skipped — the vertical placement of a report group is a separate
      *> question (kb/Work PB484) and this program deliberately does not depend on it.
       READ-BACK.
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
END PROGRAM PB326ACTINACT.
*>--- test
*> id: l1-generate-report-name-no-control
*> rules: [SR-14.9.16.3-2]
*> portable: unverified
*>---
*> ISO §2023:14.9.16.3 SR2 (cite.py OK): "Report-name-1 may be used only if the referenced report description entry
*> contains a CONTROL clause." RD L1GNR has NO CONTROL clause, so the report-name form GENERATE L1GNR (summary
*> reporting, §2023:14.9.16.4) is a syntax-rule violation and must be rejected at compile time. The data-name form
*> GENERATE L1GNR-D on the same report is legal (SR1) and is included so the ONLY violation is SR2's.
*> Report Writer and both GENERATE forms exist in every edition, so every edition rejects.
*> The .err pins the clause citation the diagnostic carries, not its code: the code is COBOL0899 today and
*> kb/Work PB1028 owes it a syntax-rule code of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1GNRNC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "L1GNRNC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS L1GNR.
       REPORT SECTION.
       RD  L1GNR PAGE LIMIT 20 LINES.
       01  L1GNR-D TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "DLINE".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE L1GNR.
           GENERATE L1GNR-D.
           GENERATE L1GNR.
           TERMINATE L1GNR.
           CLOSE PRT.
           STOP RUN.
*>--- test
*> id: pb369-contained-generate-non-global-report
*> rules: [SR-14.9.16.3-3]
*> portable: unverified
*>---
*> ISO §2023:13.18.27.4 GR2: only "a program contained directly or indirectly within a program that describes a
*> global name may reference that name without describing it again". R-1 has NO GLOBAL clause, so its
*> detail group DET-1 is not a name the contained program PB369NGB can reference, and its GENERATE names
*> neither a detail report group nor a report-name it can see (ISO §2023:14.9.16.3 SR1/SR2). kb/Work PB369;
*> the legal shape - RD ... IS GLOBAL - is conformance:cases/13.18.27-GLOBAL/pb369_global_report_use_selection.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB369NGA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb369nga.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       REPORT SECTION.
       RD R-1 PAGE LIMIT IS 10 LINES.
       01 DET-1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC XX VALUE "DE".
       PROCEDURE DIVISION.
       A-1.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           CALL "PB369NGB".
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB369NGB.
       PROCEDURE DIVISION.
       B-1.
           GENERATE DET-1.
           EXIT PROGRAM.
       END PROGRAM PB369NGB.
       END PROGRAM PB369NGA.
*>--- test
*> id: pb369-contained-report-file-not-global
*> rules: [SR-14.9.16.3-3]
*> portable: unverified
*>---
*> ISO §2023:14.9.16.3 SR3: "If data-name-1 is defined in a containing program, the report description entry in
*> which data-name-1 is specified and the file description entry associated with that report description
*> entry shall contain a GLOBAL clause." R-1 is GLOBAL, so the contained program PB369FNB can see DET-1
*> (§2023:13.18.27.4 GR2), but the FD RPT is not, so its GENERATE is refused (kb/Work PB369). INITIATE and
*> TERMINATE restate the rule (§2023:14.9.21.3 SR2, §2023:14.9.46.3 SR2) and share the one check.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB369FNA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb369fna.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       REPORT SECTION.
       RD R-1 IS GLOBAL PAGE LIMIT IS 10 LINES.
       01 DET-1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC XX VALUE "DE".
       PROCEDURE DIVISION.
       A-1.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           CALL "PB369FNB".
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB369FNB.
       PROCEDURE DIVISION.
       B-1.
           GENERATE DET-1.
           EXIT PROGRAM.
       END PROGRAM PB369FNB.
       END PROGRAM PB369FNA.
