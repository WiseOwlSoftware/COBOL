      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1_close_multi_file
      *> rules: [GR-14.9.6.4-10]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO 14.9.6.4 GR10 - a multi-file CLOSE is N separate CLOSE
      *> statements in written order, and a declarative's RESUME NEXT
      *> STATEMENT resumes at the NEXT implicit CLOSE.
      *> Sentence 1 is pinned twice. (i) CLOSE F1 F2 F3 with F2 never
      *> opened: each file-name gets its OWN I-O status update -
      *> 00 / 42 / 00 - because GR1 makes only the F2 leg unsuccessful
      *> ("If the file connector is not open, the CLOSE statement is
      *> unsuccessful and the I-O status indicator for the file
      *> connector is set to '42'"), and F1 and F3 really were closed,
      *> proven by re-OPENing them ('00', not the already-open '41').
      *> (ii) CLOSE F1 F1 names ONE file twice: written as two separate
      *> statements the first is '00' and the second finds the connector
      *> no longer open, '42' - the order-sensitive form.
      *> Sentence 2: a USE AFTER STANDARD ERROR declarative fires on the
      *> SECOND of the three implicit CLOSEs and executes RESUME AT NEXT
      *> STATEMENT (AT is an optional word, 14.9.33.2); processing must
      *> resume at the THIRD implicit CLOSE, so F3 closes ('00' plus the
      *> successful re-OPEN) instead of control leaving the statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1CLS01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "l1cls01a.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST1.
           SELECT F2 ASSIGN TO "l1cls01b.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST2.
           SELECT F3 ASSIGN TO "l1cls01c.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST3.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(5).
       FD F2.
       01 R2 PIC X(5).
       FD F3.
       01 R3 PIC X(5).
       WORKING-STORAGE SECTION.
       01 ST1 PIC XX.
       01 ST2 PIC XX.
       01 ST3 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-F1-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       ERR-F1-PARA.
           DISPLAY "D1=" ST1
           RESUME AT NEXT STATEMENT.
       ERR-F2-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F2.
       ERR-F2-PARA.
           DISPLAY "D2=" ST2
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN.
           OPEN OUTPUT F1
           MOVE "AAAAA" TO R1
           WRITE R1
           OPEN OUTPUT F3
           MOVE "CCCCC" TO R3
           WRITE R3
      *> F2 is never opened: its implicit CLOSE is the failing one.
           CLOSE F1 F2 F3
           DISPLAY "ST1=" ST1
           DISPLAY "ST2=" ST2
           DISPLAY "ST3=" ST3
      *> Both surviving names really were closed: a re-OPEN reports
      *> '00', never the '41' of a connector still in an open mode.
           OPEN INPUT F1
           DISPLAY "RE1=" ST1
           OPEN INPUT F3
           DISPLAY "RE3=" ST3
           READ F3 AT END CONTINUE END-READ
           DISPLAY "R3=" R3
           CLOSE F3
      *> One file-name written twice = two separate CLOSE statements in
      *> that order: '00' then '42'.
           CLOSE F1 F1
           DISPLAY "TWICE=" ST1
           GOBACK.
       END PROGRAM L1CLS01.
      *>--- test
      *> id: pb893_close_report_completes
      *> rules: [GR-14.9.6.4-5, GR-14.9.6.4-10]
      *> accept: [2002]
      *> portable: unverified
      *>---
       >>TURN EC-REPORT-NOT-TERMINATED CHECKING ON
      *> kb/Work PB893 - ISO 14.9.6.4 GR5: "If any report is in the
      *> active state, the CLOSE statement for that file is completed
      *> and the EC-REPORT-NOT-TERMINATED exception condition is set to
      *> exist." GR4 updates the I-O status; GR10 makes CLOSE RPT OTH
      *> two implicit CLOSE statements, and a RESUME NEXT STATEMENT
      *> "resumes at the next implicit CLOSE statement, if any".
      *> 1st CLOSE: RPT is closed (status 00) BEFORE the declarative
      *>   runs; RESUME AT P2 (14.9.33.4 GR3, as if GO TO P2) skips the
      *>   implicit CLOSE OTH, so OTH stays open - but RPT is closed,
      *>   and re-opening it succeeds (00). Before the fix the raise
      *>   preceded the close, the transfer abandoned it, and the
      *>   re-OPEN answered 41 (already open).
      *> 2nd CLOSE: the declarative sees RPT's updated status 00 and
      *>   RESUME AT NEXT STATEMENT runs the next implicit CLOSE (OTH).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB893CR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb893cr.rpt"
               FILE STATUS IS WS-ST.
           SELECT OTH ASSIGN TO "pb893cr.dat"
               FILE STATUS IS WS-OS.
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       FD OTH.
       01 OTH-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       01 WS-OS PIC XX.
       01 WS-SRC PIC 99 VALUE 7.
       01 N PIC 9 VALUE 0.
       REPORT SECTION.
       RD R-1
           PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 2.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 99 SOURCE IS WS-SRC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-NOT-TERMINATED.
       D-P.
           ADD 1 TO N
           DISPLAY "DECL " N " ST=" WS-ST " OS=" WS-OS
           IF N = 1
              RESUME AT P2
           END-IF
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           OPEN OUTPUT RPT OTH
           INITIATE R-1
           CLOSE RPT OTH
           DISPLAY "NOT REACHED".
       P2.
           DISPLAY "P2 ST=" WS-ST " OS=" WS-OS
           OPEN OUTPUT RPT
           DISPLAY "REOPEN RPT=" WS-ST
           CLOSE RPT OTH
           DISPLAY "END ST=" WS-ST " OS=" WS-OS
           GOBACK.
       END PROGRAM PB893CR.
      *>--- test
      *> id: pb1154-close-multi-in-f3
      *> rules: [SR-14.9.6.3-3]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.6.3 SR3 — "A CLOSE statement that specifies more than one
      *> file-name shall not be specified in imperative-statement-1 in an
      *> exception-checking PERFORM statement."
      *>   cite.py: OK  §2023:14.9.6.3 SR3  (Syntax rules)
      *> The statement is the only violation; the program is otherwise legal.
      *> Expected: COBOL1612, positioned at the offending statement (kb/Work PB1154).
      *> ONLY 2023 is named: the exception-checking PERFORM is new in
      *> COBOL-2023 (Annex E.3.3 item 36).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1154G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb1154g1.dat"
               ORGANIZATION LINE SEQUENTIAL.
           SELECT F2 ASSIGN TO "pb1154g2.dat"
               ORGANIZATION LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2.
           PERFORM
               CLOSE F1 F2
           WHEN EC-I-O
               DISPLAY "A"
           END-PERFORM.
           STOP RUN.
