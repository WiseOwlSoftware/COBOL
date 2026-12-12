      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_bf26_09-use3-85
      *> rules: [1985-GR-XIII.4.8.4-5]
      *> accept: [85]
      *>---
      *> kb/Work PB6888. The portable form of g85_bf26_09, the file-name leg (a: the second OPEN OUTPUT of RPT-A, 41, runs the USE procedure that names RPT-A, not the OUTPUT one). §1985:XIII.4.8.4 GR5: the procedures of a USE statement "are executed
      *> by the input-output control system after completion of the standard input-output exception routine upon the unsuccessful
      *> execution of an input-output operation unless an AT END phrase takes precedence"; a. file-name-1: for that file; b. OUTPUT:
      *> for a file open in the output mode; c. EXTEND: likewise. The one critical status of the run is the last statement's, and
      *> the procedure that runs ends the run unit with STOP RUN (§1985:VII.1.3.5 p3 leaves what follows it to the implementor),
      *> so the line it displays names it.
      *> §1985:XIII.4.8.4 GR5 - which USE procedure runs for a report
      *> file. b: RPT-C is open OUTPUT, so its second OPEN OUTPUT (41,
      *> "An OPEN statement is attempted for a file in the open mode")
      *> runs USE-OUTPUT. c: OPEN EXTEND of the absent RPT-B (35) runs
      *> USE-EXTEND. a: RPT-A and RPT-D are named, so the same two
      *> failures on them run USE-FILE and neither mode procedure (the
      *> "except those files referenced by file-name-1" clause). A leg
      *> fails if the wrong procedure, or none, displays its name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85B2609W.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-A ASSIGN TO "bf2609a.dat"
               FILE STATUS IS FS-A.
           SELECT RPT-B ASSIGN TO "bf2609b.dat"
               FILE STATUS IS FS-B.
           SELECT RPT-C ASSIGN TO "bf2609c.dat"
               FILE STATUS IS FS-C.
           SELECT RPT-D ASSIGN TO "bf2609d.dat"
               FILE STATUS IS FS-D.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-A
           REPORT IS REP-A.
       FD  RPT-B
           REPORT IS REP-B.
       FD  RPT-C
           REPORT IS REP-C.
       FD  RPT-D
           REPORT IS REP-D.
       WORKING-STORAGE SECTION.
       01  FS-A PIC XX VALUE "??".
       01  FS-B PIC XX VALUE "??".
       01  FS-C PIC XX VALUE "??".
       01  FS-D PIC XX VALUE "??".
       REPORT SECTION.
       RD  REP-A.
       01  DTL-A TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "AAAAA".
       RD  REP-B.
       01  DTL-B TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "BBBBB".
       RD  REP-C.
       01  DTL-C TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "CCCCC".
       RD  REP-D.
       01  DTL-D TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "DDDDD".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FILE SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RPT-A RPT-D.
       D-FILE-1.
           DISPLAY "USE-FILE".
           EXIT PROGRAM.
       D-OUT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON OUTPUT.
       D-OUT-1.
           DISPLAY "USE-OUTPUT".
           EXIT PROGRAM.
       D-EXT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON EXTEND.
       D-EXT-1.
           DISPLAY "USE-EXTEND".
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT RPT-A.
           DISPLAY "OPEN-A1 " FS-A.
           OPEN OUTPUT RPT-A.
           DISPLAY "NOT REACHED".
           EXIT PROGRAM.
       END PROGRAM G85B2609W.
      *>--- test
      *> id: pb5878-report-file-both-modes-85
      *> rules: [1985-GR-XIII.4.8.4-5]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB5878. §1985:XIII.4.8.4 GR5b runs the OUTPUT procedure
      *>   "for any file open in the output mode or in the process of being
      *>   opened in the output mode", and GR5c says the same of the extend
      *>   mode. An OPEN EXTEND that fails 41 on a report file open in the
      *>   output mode meets both sentences, and the text orders neither:
      *>   WiseOwl runs the procedure of the mode the file is open in, as
      *>   GnuCOBOL does (CLAUDE.md rule 1; docs/conformance entry
      *>   D-USE-OPEN-MODE-BOTH). A compiler that runs the attempted mode's
      *>   procedure, or both, fails.
      *> DERIVATION. OPEN EXTEND of RPT-E open OUTPUT fails 41 and runs
      *>   USE-OUTPUT; after CLOSE, OPEN EXTEND succeeds and OPEN OUTPUT of
      *>   RPT-E open EXTEND fails 41 and runs USE-EXTEND. Each procedure
      *>   runs before the DISPLAY that follows its statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5878RW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-E ASSIGN TO "pb5878re.dat"
               FILE STATUS IS FS-E.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-E
           REPORT IS REP-E.
       WORKING-STORAGE SECTION.
       01  FS-E PIC XX VALUE "??".
       REPORT SECTION.
       RD  REP-E.
       01  DTL-E TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "EEEEE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-OUT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON OUTPUT.
       D-OUT-1.
           DISPLAY "USE-OUTPUT " FS-E.
       D-EXT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON EXTEND.
       D-EXT-1.
           DISPLAY "USE-EXTEND " FS-E.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT RPT-E.
           DISPLAY "OPEN-E1 " FS-E.
           OPEN EXTEND RPT-E.
           DISPLAY "OPEN-E2 " FS-E.
           CLOSE RPT-E.
           OPEN EXTEND RPT-E.
           DISPLAY "OPEN-E3 " FS-E.
           OPEN OUTPUT RPT-E.
           DISPLAY "OPEN-E4 " FS-E.
           CLOSE RPT-E.
           EXIT PROGRAM.
       END PROGRAM PB5878RW.
      *>--- test
      *> id: 1985-GR-XIII_4_8_4-7
      *> rules: [1985-GR-XIII.4.8.4-7]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.8.4 GR7 (THE USE AFTER STANDARD EXCEPTION
      *> PROCEDURE STATEMENT). An output test: the program must
      *> translate and run at 85 and DISPLAY exactly the lines its .out
      *> holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USENEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-A ASSIGN TO "RWNONEA"
               FILE STATUS IS FS-A.
           SELECT RPT-B ASSIGN TO "RWNONEB"
               FILE STATUS IS FS-B.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-A
           REPORT IS REP-A.
       FD  RPT-B
           REPORT IS REP-B.
       WORKING-STORAGE SECTION.
       01  FS-A PIC XX.
       01  FS-B PIC XX.
       REPORT SECTION.
       RD  REP-A.
       01  DTL-A TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       RD  REP-B.
       01  DTL-B TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "WORLD".
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-A SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RPT-A.
       ERR-A-PARA.
           DISPLAY "USE A " FS-A.
           OPEN EXTEND RPT-B.
       ERR-B SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RPT-B.
       ERR-B-PARA.
           DISPLAY "USE B " FS-B.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           OPEN EXTEND RPT-A.
           EXIT PROGRAM.
       END PROGRAM USENEST.
      *>--- test
      *> id: g85_bf27_07
      *> rules: [1985-SR-XIII.4.8.3-4]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.8.3 SR4 - "The words ERROR and EXCEPTION are
      *> synonymous and may be used interchangeably." The Report Writer
      *> module's USE AFTER STANDARD EXCEPTION PROCEDURE statement
      *> (XIII.4.8.1), once spelled EXCEPTION (on a sequential file)
      *> and once spelled ERROR (on the report file of RD RPT-A).
      *> DERIVATION.
      *>  EXCEPTION leg: SEQ-IN holds one record; the second READ has no
      *>  AT END phrase, so VII.4.4.4 GR10 a/c set I-O status 10 and run
      *>  the file's USE procedure (XIII.4.8.4 GR5a):
      *>  HANDLER-VIA-EXCEPTION=10. 10 is not critical, so XIII.4.8.4
      *>  GR6 returns to the statement after the READ: AFTER-SEQ=10.
      *>  ERROR leg: RPT-FILE is opened OUTPUT (00), the report is
      *>  initiated, a detail generated and the report terminated; a
      *>  second OPEN OUTPUT of the still-open file is "I-O Status =
      *>  41" (VII.1.3.5), so the USE procedure spelled ERROR runs
      *>  (XIII.4.8.4 GR5a): HANDLER-VIA-ERROR=41. 41 IS critical, so
      *>  what follows a return is the implementor's (XIII.4.8.4 GR6);
      *>  the procedure therefore ends the run itself with STOP RUN and
      *>  the NOT-REACHED line must not appear.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2707.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-IN ASSIGN TO "g85bf2707s.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-SEQ.
           SELECT RPT-FILE ASSIGN TO "g85bf2707r.dat"
               FILE STATUS IS ST-RPT.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-IN.
       01  SEQ-REC PIC X(4).
       FD  RPT-FILE
           REPORT IS RPT-A.
       WORKING-STORAGE SECTION.
       01  ST-SEQ PIC XX VALUE "??".
       01  ST-RPT PIC XX VALUE "??".
       REPORT SECTION.
       RD  RPT-A.
       01  LINE-A TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       DECLARATIVES.
       SPELLED-EXCEPTION-SECT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SEQ-IN.
       SPELLED-EXCEPTION-PARA.
           DISPLAY "HANDLER-VIA-EXCEPTION=" ST-SEQ.
       SPELLED-ERROR-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RPT-FILE.
       SPELLED-ERROR-PARA.
           DISPLAY "HANDLER-VIA-ERROR=" ST-RPT.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P-SEQ.
           OPEN OUTPUT SEQ-IN.
           MOVE "AAAA" TO SEQ-REC.
           WRITE SEQ-REC.
           CLOSE SEQ-IN.
           OPEN INPUT SEQ-IN.
           READ SEQ-IN.
           DISPLAY "SEQ-REC=" SEQ-REC.
           READ SEQ-IN.
           DISPLAY "AFTER-SEQ=" ST-SEQ.
           CLOSE SEQ-IN.
       P-RPT.
           OPEN OUTPUT RPT-FILE.
           DISPLAY "RPT-OPEN=" ST-RPT.
           INITIATE RPT-A.
           GENERATE LINE-A.
           TERMINATE RPT-A.
           OPEN OUTPUT RPT-FILE.
           DISPLAY "NOT-REACHED".
           EXIT PROGRAM.
       END PROGRAM G85BF2707.
      *>--- test
      *> id: g85_bf28_04
      *> rules: [1985-SR-XIII.4.8.3-5, 1985-SR-XIII.4.8.3-6, 1985-GR-XIII.4.8.4-4]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.8.3 SR5 - mixed organization in one USE
      *> §1985:XIII.4.8.3 SR6 - each mode phrase once in DECLARATIVES
      *> §1985:XIII.4.8.4 GR4 - an explicit file-name excludes other USEs
      * SR5: the explicit USE names RPT-F (a report file, sequential)
      *   and IX-A (indexed); fails if refused or the handler misses
      *   either.
      * SR6: OUTPUT and EXTEND are each specified once; accepted, and
      *   each fires once (step 2 IX-O, step 3 IX-X: WRITE out of key
      *   order, IX.4.9.4 GR17a, status 21, not critical, so GR6 returns
      *   control to the next statement).
      * GR4: IX-A (step 1, status 21) and RPT-F (step 4) are open in
      *   output mode while an OUTPUT USE exists; only USE-FILES may run
      *   for them. Step 4 writes the report (INITIATE, GENERATE,
      *   TERMINATE), then a second OPEN OUTPUT of the open report file
      *   gives status 41 (VII.1.3.5, the I-O status GR6 points to). 41
      *   is critical, so what follows a returning USE is the
      *   implementor's; the handler ends the run itself with STOP RUN,
      *   and NOT REACHED must not appear. A USE-OUTPUT line at step 1
      *   or 4, or COUNTS OUTPUT other than 1, fails GR4.
      * §1985:XIII.4.8.4 GR6: after a critical 41 the action is the
      *   implementor's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2804.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-F ASSIGN TO "bf2804r.txt"
               FILE STATUS IS ST-R.
           SELECT IX-A ASSIGN TO "bf2804a.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS KY-A
               FILE STATUS IS ST-A.
           SELECT IX-O ASSIGN TO "bf2804o.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS KY-O
               FILE STATUS IS ST-O.
           SELECT IX-X ASSIGN TO "bf2804x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS KY-X
               FILE STATUS IS ST-X.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-F
           REPORT IS RPT.
       FD  IX-A.
       01  RC-A.
           05 KY-A PIC X(4).
           05 DT-A PIC X(4).
       FD  IX-O.
       01  RC-O.
           05 KY-O PIC X(4).
           05 DT-O PIC X(4).
       FD  IX-X.
       01  RC-X.
           05 KY-X PIC X(4).
           05 DT-X PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST-R PIC XX.
       01  ST-A PIC XX.
       01  ST-O PIC XX.
       01  ST-X PIC XX.
       01  WS-STEP PIC 9 VALUE 0.
       01  N-FILES PIC 9 VALUE 0.
       01  N-OUT PIC 9 VALUE 0.
       01  N-EXT PIC 9 VALUE 0.
       01  WS-STEP-E PIC X.
       01  N-FILES-E PIC X.
       01  N-OUT-E PIC X.
       01  N-EXT-E PIC X.
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(6) VALUE "LINE-1".
       PROCEDURE DIVISION.
       DECLARATIVES.
       USE-FILES SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RPT-F IX-A.
       USE-FILES-P.
           ADD 1 TO N-FILES.
           MOVE WS-STEP TO WS-STEP-E
           DISPLAY "USE-FILES STEP " WS-STEP-E.
           IF WS-STEP = 4
               DISPLAY "STEP 4 RPT-F STATUS " ST-R
               MOVE N-FILES TO N-FILES-E
               MOVE N-OUT TO N-OUT-E
               MOVE N-EXT TO N-EXT-E
               DISPLAY "COUNTS FILES " N-FILES-E " OUTPUT " N-OUT-E
                   " EXTEND " N-EXT-E
               EXIT PROGRAM.
       USE-OUT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON OUTPUT.
       USE-OUT-P.
           ADD 1 TO N-OUT.
           MOVE WS-STEP TO WS-STEP-E
           DISPLAY "USE-OUTPUT STEP " WS-STEP-E.
       USE-EXT SECTION.
           USE AFTER EXCEPTION PROCEDURE ON EXTEND.
       USE-EXT-P.
           ADD 1 TO N-EXT.
           MOVE WS-STEP TO WS-STEP-E
           DISPLAY "USE-EXTEND STEP " WS-STEP-E.
       END DECLARATIVES.
       MAIN-S SECTION.
       SETUP-P.
           OPEN OUTPUT IX-X.
           MOVE "0005X-01" TO RC-X.
           WRITE RC-X.
           CLOSE IX-X.
           DISPLAY "SETUP " ST-X.
       STEP-1.
           MOVE 1 TO WS-STEP.
           OPEN OUTPUT IX-A.
           MOVE "0002A-01" TO RC-A.
           WRITE RC-A.
           MOVE "0001A-02" TO RC-A.
           WRITE RC-A.
           DISPLAY "STEP 1 IX-A STATUS " ST-A.
           CLOSE IX-A.
       STEP-2.
           MOVE 2 TO WS-STEP.
           OPEN OUTPUT IX-O.
           MOVE "0002O-01" TO RC-O.
           WRITE RC-O.
           MOVE "0001O-02" TO RC-O.
           WRITE RC-O.
           DISPLAY "STEP 2 IX-O STATUS " ST-O.
           CLOSE IX-O.
       STEP-3.
           MOVE 3 TO WS-STEP.
           OPEN EXTEND IX-X.
           MOVE "0007X-02" TO RC-X.
           WRITE RC-X.
           MOVE "0006X-03" TO RC-X.
           WRITE RC-X.
           DISPLAY "STEP 3 IX-X STATUS " ST-X.
           CLOSE IX-X.
       STEP-4.
           MOVE 4 TO WS-STEP.
           OPEN OUTPUT RPT-F.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           DISPLAY "REPORT WRITTEN " ST-R.
           OPEN OUTPUT RPT-F.
           DISPLAY "NOT REACHED AFTER SECOND OPEN".
           EXIT PROGRAM.
       END PROGRAM G85BF2804.
