      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1_initiate_resume_next_implicit
      *> rules: [GR-14.9.21.4-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.21.4 GR5 — multi-name INITIATE order, RESUME NEXT
      *> GR5: "The results of executing an INITIATE statement in which
      *> more than one report-name-1 is specified is the same as if a
      *> separate INITIATE statement had been executed for each
      *> report-name-1 in the same order as specified in the
      *> statement. If an implicit INITIATE statement results in the
      *> execution of a declarative procedure that executes a RESUME
      *> statement with the NEXT STATEMENT phrase, processing resumes
      *> at the next implicit INITIATE statement, if any."
      *>   cite.py: OK  §2023:14.9.21.4 GR5  (General rules)
      *> Supporting (each cite.py --check OK):
      *>  §2023:14.9.21.4 GR1c "PAGE-COUNTER is set to 1"
      *>  §2023:14.9.21.4 GR2 "If it is in the active state, the
      *>    EC-REPORT-ACTIVE exception condition is set to exist and
      *>    the execution of the INITIATE statement has no other
      *>    effect."
      *>  §2023:14.9.21.4 GR4 "A successful INITIATE statement places the
      *>    report in the active state."
      *>  §2023:8.4.3.15.3 SR1 "In the procedure division, PAGE-COUNTER and
      *>    LINE-COUNTER may be referenced in any context where an
      *>    integer data item may appear"; 3) bars only LINE-COUNTER
      *>    as a receiving operand - so MOVE ... TO PAGE-COUNTER is
      *>    legal and is the probe that shows WHEN each report was
      *>    initiated.
      *>  §2023:14.9.33.4 GR2a - without §2023:14.9.21.4 GR5 the implicit
      *>    CONTINUE
      *>    "immediately follows the end of the statement that was
      *>    executing ... unless general rules associated with the
      *>    applicable statement specify otherwise"; GR5 sentence 2
      *>    is that "otherwise".
      *>  §2023:14.9.46.4 GR2 - a TERMINATE with no GENERATE since the
      *>    INITIATE "causes no processing of any kind to take place
      *>    for any report groups" (so it prints nothing).
      *>  §2023:15.33.3 RV1 - EXCEPTION-STATUS is the 31-character
      *>    left-justified exception-name.
      *> DERIVATION.
      *>  INITIATE R-B: inactive, file open OUTPUT -> PC-B = 1, active.
      *>  MOVEs: PC-A = 5, PC-B = 7, PC-C = 5.
      *>  INITIATE R-A R-B R-C = INITIATE R-A; R-B; R-C (sentence 1):
      *>   R-A: inactive -> PC-A = 1, active.
      *>   R-B: ACTIVE -> EC-REPORT-ACTIVE, no other effect (PC-B
      *>        stays 7); checking is ON, so the declarative runs:
      *>          "ACTIVE EC-REPORT-ACTIVE"
      *>          "IN-HANDLER A=1 B=7 C=5"
      *>        A=1 pins R-A initiated BEFORE R-B; C=5 pins R-C not
      *>        yet initiated (written order). RESUME AT NEXT STATEMENT
      *>        resumes at the next implicit INITIATE (sentence 2):
      *>   R-C: inactive -> PC-C = 1, active.
      *>  "AFTER A=1 B=7 C=1" - C=1 pins sentence 2: resuming after
      *>  the whole INITIATE statement would leave C=5.
      *>  TERMINATE R-A R-B R-C: all active, no GENERATE -> nothing.
      *> The fatal EC is handled by the declarative, so the run unit
      *> continues.
      *> EDITION: >>TURN, USE AFTER EXCEPTION CONDITION, RESUME and
      *> FUNCTION EXCEPTION-STATUS are COBOL-2002. At 1985 GR5 has
      *> no observable separable from GR1 (the order cannot be seen);
      *> conformance:cases/_unassigned/l1_initiate_multi_each_report_85 is a GR1 c)
      *> witness only, not a GR5 one.
       >>TURN EC-REPORT-ACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1INIR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTA ASSIGN TO "L1INIRA.RPT".
           SELECT RPTB ASSIGN TO "L1INIRB.RPT".
           SELECT RPTC ASSIGN TO "L1INIRC.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD RPTA REPORT IS R-A.
       FD RPTB REPORT IS R-B.
       FD RPTC REPORT IS R-C.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9.
       01 W-B PIC 9.
       01 W-C PIC 9.
       REPORT SECTION.
       RD R-A.
       01 DA TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "DA".
       RD R-B.
       01 DB TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "DB".
       RD R-C.
       01 DC TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "DC".
       PROCEDURE DIVISION.
       DECLARATIVES.
       UA SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-ACTIVE.
       UA-P.
           DISPLAY "ACTIVE " FUNCTION EXCEPTION-STATUS.
           MOVE PAGE-COUNTER OF R-A TO W-A.
           MOVE PAGE-COUNTER OF R-B TO W-B.
           MOVE PAGE-COUNTER OF R-C TO W-C.
           DISPLAY "IN-HANDLER A=" W-A " B=" W-B " C=" W-C.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT RPTA RPTB RPTC.
           INITIATE R-B.
           MOVE 5 TO PAGE-COUNTER OF R-A.
           MOVE 7 TO PAGE-COUNTER OF R-B.
           MOVE 5 TO PAGE-COUNTER OF R-C.
           INITIATE R-A R-B R-C.
           MOVE PAGE-COUNTER OF R-A TO W-A.
           MOVE PAGE-COUNTER OF R-B TO W-B.
           MOVE PAGE-COUNTER OF R-C TO W-C.
           DISPLAY "AFTER A=" W-A " B=" W-B " C=" W-C.
           TERMINATE R-A R-B R-C.
           CLOSE RPTA RPTB RPTC.
           GOBACK.
       END PROGRAM L1INIR.
      *>--- test
      *> id: pb5080-contained-report-local-fd-85
      *> rules: [SR-14.9.21.3-1]
      *> accept: [85]
      *>---
      *> §1985:X.4.6.4 GR2: "A statement in a program contained directly or indirectly within a program
      *> which describes a global name may reference that name without describing it again." RPT1 is a
      *> report-name described with GLOBAL (§1985:X.4.4.4 GR2 sends the report description entry's GLOBAL
      *> clause to X.4.6.4), so the contained program PB5080B may INITIATE, GENERATE and TERMINATE it. The only
      *> syntax rule of INITIATE and TERMINATE is "Report-name-1 must be defined by a report description entry
      *> in the Report Section of the Data Division" (§1985:XIII.4.4.3 SR1, §1985:XIII.4.7.3 SR1): 1985 asks
      *> nothing of the FD that names the report, which here is NOT GLOBAL. The rule that it be GLOBAL too begins
      *> at §2002:14.8.20.2 SR2 (INITIATE), §2002:14.8.42.2 SR2 (TERMINATE) and §2002:14.8.15.2 SR3/SR4 (GENERATE),
      *> so the same program is refused from 2002 on (wiseowl/diagnostics/pb5080-contained-report-local-fd-2002.json).
      *> Each cite.py --check of the clauses above printed OK (kb/Work PB5080).
      *> EXPECTED OUTPUT (derived from the program text): the contained program runs its three statements and
      *> returns, then the containing program closes the file.
      *>   INNER DONE
      *>   REPORT DONE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5080A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "pb5080a.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT1.
       REPORT SECTION.
       RD  RPT1 IS GLOBAL
           PAGE LIMIT IS 10 LINES FIRST DETAIL 3.
       01  DET-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "BODY".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           CALL "PB5080B".
           CLOSE RPT-FILE.
           DISPLAY "REPORT DONE".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5080B.
       PROCEDURE DIVISION.
       INNER-PARA.
           INITIATE RPT1.
           GENERATE DET-LINE.
           TERMINATE RPT1.
           DISPLAY "INNER DONE".
           EXIT PROGRAM.
       END PROGRAM PB5080B.
       END PROGRAM PB5080A.
      *>--- test
      *> id: pb5080-contained-report-local-fd-2002
      *> rules: [SR-14.9.21.3-2, SR-14.9.46.3-2, SR-14.9.16.3-4]
      *> portable: unverified
      *>---
      *> §2002:14.8.20.2 SR2 (INITIATE), §2002:14.8.42.2 SR2 (TERMINATE) and §2002:14.8.15.2 SR4 (GENERATE),
      *> restated at §2023:14.9.21.3 SR2, §2023:14.9.46.3 SR2 and §2023:14.9.16.3 SR4: "If report-name-1 is defined
      *> in a containing program, the file description entry associated with report-name-1 shall contain a GLOBAL
      *> clause." RPT1 is GLOBAL but FD RPT-FILE is not, so the contained program's three statements are refused
      *> from 2002 on (COBOL2392). At 85 the same program is accepted: conformance:cases/14.9.21-INITIATE/
      *> pb5080-contained-report-local-fd-85 (kb/Work PB5080).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5080C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "pb5080c.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT1.
       REPORT SECTION.
       RD  RPT1 IS GLOBAL
           PAGE LIMIT IS 10 LINES FIRST DETAIL 3.
       01  DET-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "BODY".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           CALL "PB5080D".
           CLOSE RPT-FILE.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5080D.
       PROCEDURE DIVISION.
       INNER-PARA.
           INITIATE RPT1.
           GENERATE DET-LINE.
           TERMINATE RPT1.
           EXIT PROGRAM.
       END PROGRAM PB5080D.
       END PROGRAM PB5080C.
      *>--- test
      *> id: l1c13-initiate-multi-in-exception-perform
      *> rules: [SR-14.9.21.3-3]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.21.3 SR3 — "An INITIATE statement that specifies
      *> more than one report-name-1 shall not be specified in an
      *> exception checking PERFORM statement."
      *>   cite.py: OK  §2023:14.9.21.3 SR3  (Syntax rules)
      *> INITIATE R-A R-B names two report-names inside the
      *> imperative-statement-1 of an exception-checking PERFORM
      *> (Format 3), which is exactly the forbidden placement.  The same
      *> program with the two names written as two INITIATE statements
      *> would be legal; nothing else in it is questionable.
      *> ONLY 2023: the exception-checking PERFORM is new in COBOL-2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C13D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-A ASSIGN TO "L1C13D-A.RPT".
           SELECT F-B ASSIGN TO "L1C13D-B.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD F-A REPORT IS R-A.
       FD F-B REPORT IS R-B.
       REPORT SECTION.
       RD R-A.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(8) VALUE "A-DETAIL".
       RD R-B.
       01 DET-B TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(8) VALUE "B-DETAIL".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F-A F-B.
           PERFORM
               INITIATE R-A R-B
           WHEN EC-REPORT-ACTIVE
               CONTINUE
           END-PERFORM.
           TERMINATE R-A.
           TERMINATE R-B.
           CLOSE F-A F-B.
           STOP RUN.
