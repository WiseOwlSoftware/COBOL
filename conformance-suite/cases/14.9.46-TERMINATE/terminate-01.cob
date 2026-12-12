      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c33_terminate_resume_next_implicit
      *> rules: [GR-14.9.46.4-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.46.4 GR4 — RESUME NEXT: next implicit TERMINATE
      *> GR4 sentence 2: "If an implicit TERMINATE statement results in
      *> the execution of a declarative procedure that executes a RESUME
      *> statement with the NEXT STATEMENT phrase, processing resumes at
      *> the next implicit TERMINATE statement, if any."
      *>   cite.py: OK  §2023:14.9.46.4 GR4  (General rules)
      *> Supporting: §2023:14.9.46.4 GR1 "If the report is not in the active
      *> state, the EC-REPORT-INACTIVE exception condition is set to
      *> exist" (cite.py: OK  §2023:14.9.46.4 GR1); §2023:14.9.33.4 GR2a - without
      *> GR4 the implicit CONTINUE "immediately follows the end of the
      *> statement that was executing when control was transferred to
      *> the exception processing procedure unless general rules
      *> associated with the applicable statement specify otherwise"
      *> (cite.py: OK  §2023:14.9.33.4 GR2a).
      *> §2023:14.9.46.4 GR4 is that "otherwise".
      *> §2023:14.9.49.4 GR8 (cite.py: OK  §2023:14.9.49.4 GR8) makes each report
      *> footing's production visible through USE BEFORE REPORTING.
      *> DERIVATION. R-A and R-C are active and have had a GENERATE;
      *> R-B was never initiated. TERMINATE R-C R-B R-A is three
      *> implicit TERMINATEs in written order (GR4 sentence 1):
      *>   R-C: its RF is produced              -> "RF-C"
      *>   R-B: inactive, EC-REPORT-INACTIVE raised (checking is ON);
      *>        the declarative runs            -> "INACTIVE EC-REPORT-
      *>        INACTIVE" and RESUMEs AT NEXT STATEMENT, which per GR4
      *>        is the next implicit TERMINATE, R-A -> "RF-A"
      *>   then the statement ends              -> "AFTER"
      *> An implementation that resumed after the whole TERMINATE
      *> statement would omit "RF-A". The fatal EC is handled by the
      *> declarative, so the run unit continues.
      *> EDITION: >>TURN, USE AFTER EXCEPTION CONDITION, RESUME and
      *> FUNCTION EXCEPTION-STATUS are COBOL-2002.
       >>TURN EC-REPORT-INACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C33B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTA ASSIGN TO "L1C33BA.RPT".
           SELECT RPTB ASSIGN TO "L1C33BB.RPT".
           SELECT RPTC ASSIGN TO "L1C33BC.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD RPTA REPORT IS R-A.
       FD RPTB REPORT IS R-B.
       FD RPTC REPORT IS R-C.
       REPORT SECTION.
       RD R-A.
       01 DA TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "DA".
       01 FA TYPE RF LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "RFA".
       RD R-B.
       01 DB TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "DB".
       01 FB TYPE RF LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "RFB".
       RD R-C.
       01 DC TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "DC".
       01 FC TYPE RF LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "RFC".
       PROCEDURE DIVISION.
       DECLARATIVES.
       UI SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-INACTIVE.
       UI-P.
           DISPLAY "INACTIVE " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       UA SECTION.
           USE BEFORE REPORTING FA.
       UA-P.
           DISPLAY "RF-A".
       UB SECTION.
           USE BEFORE REPORTING FB.
       UB-P.
           DISPLAY "RF-B".
       UC SECTION.
           USE BEFORE REPORTING FC.
       UC-P.
           DISPLAY "RF-C".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT RPTA RPTB RPTC.
           INITIATE R-A R-C.
           GENERATE DA.
           GENERATE DC.
           TERMINATE R-C R-B R-A.
           DISPLAY "AFTER".
           CLOSE RPTA RPTB RPTC.
           GOBACK.
       END PROGRAM L1C33B.
      *>--- test
      *> id: l1c33_terminate_multi_order_no_close
      *> rules: [GR-14.9.46.4-4, GR-14.9.46.4-6, FMT-14.9.46.2]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:14.9.46.4 GR4/GR6 — multi-name TERMINATE order; no CLOSE
      *> General format §2023:14.9.46.2: TERMINATE { report-name-1 } ...
      *>   cite.py: OK  §2023:14.9.46.2   (General format)
      *> GR4 sentence 1: "The result of executing a TERMINATE statement
      *> in which more than one report-name-1 is specified is as though
      *> a separate TERMINATE statement had been executed for each
      *> report-name-1 in the same order as specified in the statement."
      *>   cite.py: OK  §2023:14.9.46.4 GR4  (General rules)
      *> GR6: "The TERMINATE statement does not close the file
      *> associated with report-name-1."
      *>   cite.py: OK  §2023:14.9.46.4 GR6  (General rules)
      *> Supporting: §2023:14.9.46.4 GR3c "The report footing is printed,
      *> if defined." (cite.py: OK  §2023:14.9.46.4 GR3c) - each report
      *> had a GENERATE, so each TERMINATE prints its RF; §2023:14.9.49.4
      *> GR8 "The declarative is invoked just before the named report
      *> group is produced" (cite.py: OK  §2023:14.9.49.4 GR8) - the USE
      *> BEFORE REPORTING declaratives make each RF's production order
      *> visible on DISPLAY.
      *> DERIVATION. R-A is declared first, R-B second; the statement
      *> names them R-B R-A. GR4: TERMINATE R-B runs first, so RF-B's
      *> declarative prints "RF-B" before "RF-A". (An implementation
      *> terminating in declaration order, or in reverse written order,
      *> prints RF-A first.) GR6: both files are still open, so the
      *> later INITIATE R-A / GENERATE / TERMINATE R-A works and prints
      *> "RF-A" again, and CLOSE of each file succeeds with status 00
      *> (a CLOSE of a file that TERMINATE had closed would give 42).
      *> EDITION: Report Writer, USE BEFORE REPORTING and FILE STATUS
      *> are all COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C33A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTA ASSIGN TO "L1C33AA.RPT" FILE STATUS IS FSA.
           SELECT RPTB ASSIGN TO "L1C33AB.RPT" FILE STATUS IS FSB.
       DATA DIVISION.
       FILE SECTION.
       FD RPTA REPORT IS R-A.
       FD RPTB REPORT IS R-B.
       WORKING-STORAGE SECTION.
       01 FSA PIC XX.
       01 FSB PIC XX.
       REPORT SECTION.
       RD R-A.
       01 DA TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "DA".
       01 FA TYPE RF LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "RFA".
       RD R-B.
       01 DB TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "DB".
       01 FB TYPE RF LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "RFB".
       PROCEDURE DIVISION.
       DECLARATIVES.
       UA SECTION.
           USE BEFORE REPORTING FA.
       UA-P.
           DISPLAY "RF-A".
       UB SECTION.
           USE BEFORE REPORTING FB.
       UB-P.
           DISPLAY "RF-B".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT RPTA RPTB.
           INITIATE R-A R-B.
           GENERATE DA.
           GENERATE DB.
           TERMINATE R-B R-A.
           DISPLAY "TERMINATED".
           INITIATE R-A.
           GENERATE DA.
           TERMINATE R-A.
           CLOSE RPTA.
           DISPLAY "CLOSE A FS=" FSA.
           CLOSE RPTB.
           DISPLAY "CLOSE B FS=" FSB.
           EXIT PROGRAM.
       END PROGRAM L1C33A.
      *>--- test
      *> id: l1c33-terminate-multi-in-exc-perform
      *> rules: [SR-14.9.46.3-3]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.46.3 SR3 — multi-name TERMINATE in exception PERFORM
      *> "A TERMINATE statement that specifies more than one report-name
      *> shall not be specified in an exception checking PERFORM
      *> statement."
      *>   cite.py: OK  §2023:14.9.46.3 SR3  (Syntax rules)
      *> The TERMINATE R-A R-B in imperative-statement-1 names two
      *> reports; everything else is legal (the single-name companion
      *> conformance:cases/14.9.46-TERMINATE/l1c33_terminate_single_in_exc_perform compiles
      *> and runs with the same PERFORM shape). Expected: COBOL1606.
      *> EDITION: the exception-checking PERFORM is COBOL-2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C33N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTA ASSIGN TO "L1C33NA.RPT".
           SELECT RPTB ASSIGN TO "L1C33NB.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD RPTA REPORT IS R-A.
       FD RPTB REPORT IS R-B.
       REPORT SECTION.
       RD R-A.
       01 DA TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "DA".
       RD R-B.
       01 DB TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "DB".
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT RPTA RPTB.
           INITIATE R-A.
           INITIATE R-B.
           PERFORM
               TERMINATE R-A R-B
             WHEN EC-REPORT
               DISPLAY "EX"
           END-PERFORM.
           CLOSE RPTA RPTB.
           STOP RUN.
      *>--- test
      *> id: l1c33_terminate_single_in_exc_perform
      *> rules: [SR-14.9.46.3-3]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.46.3 SR3 — single-name TERMINATEs, exception PERFORM
      *> "A TERMINATE statement that specifies more than one report-name
      *> shall not be specified in an exception checking PERFORM
      *> statement."
      *>   cite.py: OK  §2023:14.9.46.3 SR3  (Syntax rules)
      *> The companion of conformance:negative/l1c33-terminate-multi-in-
      *> exc-perform: SR3 bans only the MULTI-name form, so two
      *> single-name TERMINATEs in the same PERFORM shape are legal and
      *> must compile and run (an implementation banning TERMINATE in
      *> the PERFORM altogether fails here).
      *> DERIVATION. Both reports are active, so neither TERMINATE
      *> raises EC-REPORT-INACTIVE (§2023:14.9.46.4 GR1, cite.py:
      *> OK  §2023:14.9.46.4 GR1);
      *> the WHEN EC-REPORT handler does not run -> no "EX"; each report
      *> had one GENERATE, so each RF is produced (§2023:14.9.46.4 GR3c,
      *> cite.py: OK  §2023:14.9.46.4 GR3c) in statement order -> "RF-A",
      *> "RF-B" via USE BEFORE REPORTING (§2023:14.9.49.4 GR8, cite.py:
      *> OK  §2023:14.9.49.4 GR8); then "OK".
      *> EDITION: the exception-checking PERFORM is COBOL-2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C33C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTA ASSIGN TO "L1C33CA.RPT".
           SELECT RPTB ASSIGN TO "L1C33CB.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD RPTA REPORT IS R-A.
       FD RPTB REPORT IS R-B.
       REPORT SECTION.
       RD R-A.
       01 DA TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "DA".
       01 FA TYPE RF LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "RFA".
       RD R-B.
       01 DB TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "DB".
       01 FB TYPE RF LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "RFB".
       PROCEDURE DIVISION.
       DECLARATIVES.
       UA SECTION.
           USE BEFORE REPORTING FA.
       UA-P.
           DISPLAY "RF-A".
       UB SECTION.
           USE BEFORE REPORTING FB.
       UB-P.
           DISPLAY "RF-B".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT RPTA RPTB.
           INITIATE R-A.
           INITIATE R-B.
           GENERATE DA.
           GENERATE DB.
           PERFORM
               TERMINATE R-A
               TERMINATE R-B
             WHEN EC-REPORT
               DISPLAY "EX"
           END-PERFORM.
           CLOSE RPTA RPTB.
           DISPLAY "OK".
           GOBACK.
       END PROGRAM L1C33C.
