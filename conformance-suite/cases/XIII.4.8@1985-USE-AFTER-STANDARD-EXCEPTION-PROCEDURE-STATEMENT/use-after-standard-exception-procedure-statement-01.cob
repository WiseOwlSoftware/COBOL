      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XIII_4_8_2
      *> rules: [1985-FMT-XIII.4.8.2]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:XIII.4.8.2 (THE USE AFTER STANDARD EXCEPTION PROCEDURE
      *> STATEMENT). An output test: the program must translate and run
      *> at 85 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from the confirmation pass's redraft
      *> (WEAK original) by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USERW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-ONE ASSIGN TO "RPTONE"
               FILE STATUS IS ST-ONE.
           SELECT RPT-TWO ASSIGN TO "RPTTWO"
               FILE STATUS IS ST-TWO.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-ONE
           REPORT IS RPT-A.
       FD  RPT-TWO
           REPORT IS RPT-B.
       WORKING-STORAGE SECTION.
       01  ST-ONE PIC XX.
       01  ST-TWO PIC XX.
       REPORT SECTION.
       RD  RPT-A.
       01  LINE-A TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       RD  RPT-B.
       01  LINE-B TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "AGAIN".
       PROCEDURE DIVISION.
       DECLARATIVES.
       FILE-SECT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RPT-ONE.
       FILE-PARA.
           DISPLAY "USE RPT-ONE " ST-ONE.
           STOP RUN.
       OUT-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       OUT-PARA.
           DISPLAY "USE OUTPUT".
           STOP RUN.
       EXT-SECT SECTION.
           USE AFTER ERROR PROCEDURE ON EXTEND.
       EXT-PARA.
           DISPLAY "USE EXTEND " ST-TWO.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-ONE.
           INITIATE RPT-A.
           GENERATE LINE-A.
           TERMINATE RPT-A.
           CLOSE RPT-ONE.
           DISPLAY "OUTPUT " ST-ONE.
           OPEN EXTEND RPT-TWO.
           DISPLAY "NO USE PROCEDURE RAN".
           STOP RUN.
      *>--- test
      *> id: 1985-GR-XIII_4_8_4-1
      *> rules: [1985-GR-XIII.4.8.4-1]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:XIII.4.8.4 GR1 (THE USE AFTER STANDARD EXCEPTION
      *> PROCEDURE STATEMENT). An output test: the program must
      *> translate and run at 85 and DISPLAY exactly the lines its .out
      *> holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USETEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWNONE"
               FILE STATUS IS FS.
           SELECT OK-FILE ASSIGN TO "RWOUT"
               FILE STATUS IS FS-OK.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  OK-FILE
           REPORT IS RPT-OK.
       WORKING-STORAGE SECTION.
       01  FS    PIC XX.
       01  FS-OK PIC XX.
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       RD  RPT-OK.
       01  DTL-OK TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "WORLD".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RPT-FILE OK-FILE.
       D1P.
           DISPLAY "DECLARATIVE " FS-OK " " FS.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT OK-FILE.
           DISPLAY "OUTPUT OPENED " FS-OK.
           CLOSE OK-FILE.
           DISPLAY "OUTPUT CLOSED " FS-OK.
           OPEN EXTEND RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: g85_bf10_14
      *> rules: [1985-GR-XIII.4.8.4-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:XIII.4.8.4 GR1 - "Declarative procedures may be included in any
      *> COBOL source program irrespective of whether the program contains or is
      *> contained within another program. A declarative is invoked when any of
      *> the conditions described in the USE statement which prefaces the
      *> declarative occurs while the program is being executed. Only a
      *> declarative within the separately compiled program that contains the
      *> statement which caused the qualifying condition is invoked ..."
      *> G85BF1014 (with a declarative) contains G85BF1014I (with its own
      *> declarative); G85BF1014S is a second separately compiled program in the
      *> same source, with its own declarative. Each opens its own sequential
      *> file, reads the one record it wrote, then causes the at end condition (I-O status 10) with no
      *> AT END phrase (legal because an applicable USE exists).
      *>   MAIN-DECL / INNER-DECL / SEP-DECL 10 : each program's own
      *>     declarative runs for its own statement, in the containing program,
      *>     the contained one and the separately compiled one.
      *>   L=D=M001DATA : the main program is a Report Writer program (RD R1);
      *>     the detail it GENERATEd after the successful READ is read back.
      *>   ... RESUMED : control returns to the next executable statement
      *>     after the input-output statement (§1985:XIII.4.8.4 GR6: 10 is not a
      *>     critical status, which only 3x and 4x are).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1014.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MF ASSIGN TO "bf1014m.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS MF-ST.
           SELECT RPT-FILE ASSIGN TO "bf1014.rpt".
           SELECT CHK-FILE ASSIGN TO "bf1014.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  MF
           LABEL RECORDS ARE STANDARD.
       01  MF-REC                 PIC X(8).
       FD  RPT-FILE
           LABEL RECORDS ARE OMITTED
           REPORT IS R1.
       FD  CHK-FILE
           LABEL RECORDS ARE OMITTED
           RECORD CONTAINS 1 CHARACTERS.
       01  CHK-CH                  PIC X.
       WORKING-STORAGE SECTION.
       01  MF-ST                  PIC XX.
       01  WS-EOF                  PIC X VALUE "N".
       01  WS-LINE                 PIC X(20) VALUE SPACES.
       01  WS-LEN                  PIC 99 VALUE 0.
       REPORT SECTION.
       RD  R1.
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1            PIC X(2) VALUE "D=".
           05  COLUMN 3            PIC X(8) SOURCE MF-REC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       M-D SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON MF.
       M-D-P.
           DISPLAY "MAIN-DECL " MF-ST.
       END DECLARATIVES.
       M-MAIN SECTION.
       M-1.
           OPEN OUTPUT RPT-FILE.
           INITIATE R1.
           OPEN OUTPUT MF.
           MOVE "M001DATA" TO MF-REC.
           WRITE MF-REC.
           CLOSE MF.
           OPEN INPUT MF.
           READ MF.
           DISPLAY "MAIN READ " MF-REC.
           GENERATE DL.
           READ MF.
           DISPLAY "MAIN RESUMED".
           CLOSE MF.
           TERMINATE R1.
           CLOSE RPT-FILE.
           OPEN INPUT CHK-FILE.
           PERFORM M-2 UNTIL WS-EOF = "Y".
           PERFORM M-3.
           CLOSE CHK-FILE.
           CALL "G85BF1014I".
           CALL "G85BF1014S".
           DISPLAY "MAIN END".
           EXIT PROGRAM.
       M-2.
           READ CHK-FILE AT END MOVE "Y" TO WS-EOF.
           IF WS-EOF = "N"
               IF CHK-CH < SPACE
                   PERFORM M-3
               ELSE
                   ADD 1 TO WS-LEN
                   MOVE CHK-CH TO WS-LINE (WS-LEN:1).
       M-3.
           IF WS-LEN > 0
               DISPLAY "L=" WS-LINE (1:10)
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-LEN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1014I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IF1 ASSIGN TO "bf1014i.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS IF1-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  IF1
           LABEL RECORDS ARE STANDARD.
       01  IF1-REC                PIC X(8).
       WORKING-STORAGE SECTION.
       01  IF1-ST                 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       I-D SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IF1.
       I-D-P.
           DISPLAY "INNER-DECL " IF1-ST.
       END DECLARATIVES.
       I-MAIN SECTION.
       I-1.
           OPEN OUTPUT IF1.
           MOVE "I001DATA" TO IF1-REC.
           WRITE IF1-REC.
           CLOSE IF1.
           OPEN INPUT IF1.
           READ IF1.
           DISPLAY "INNER READ " IF1-REC.
           READ IF1.
           DISPLAY "INNER RESUMED".
           CLOSE IF1.
           EXIT PROGRAM.
       END PROGRAM G85BF1014I.
       END PROGRAM G85BF1014.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1014S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "bf1014s.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SF-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  SF
           LABEL RECORDS ARE STANDARD.
       01  SF-REC                 PIC X(8).
       WORKING-STORAGE SECTION.
       01  SF-ST                  PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       S-D SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SF.
       S-D-P.
           DISPLAY "SEP-DECL " SF-ST.
       END DECLARATIVES.
       S-MAIN SECTION.
       S-1.
           OPEN OUTPUT SF.
           MOVE "S001DATA" TO SF-REC.
           WRITE SF-REC.
           CLOSE SF.
           OPEN INPUT SF.
           READ SF.
           DISPLAY "SEP READ " SF-REC.
           READ SF.
           DISPLAY "SEP RESUMED".
           CLOSE SF.
           EXIT PROGRAM.
       END PROGRAM G85BF1014S.
      *>--- test
      *> id: 1985-GR-XIII_4_8_4-2
      *> rules: [1985-GR-XIII.4.8.4-2]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:XIII.4.8.4 GR2: "Within a declarative procedure, there
      *> must be no reference to any nondeclarative procedures." The
      *> legal form: the USE procedure references only declarative
      *> procedures (a PERFORM of RW-ERR-NOTE and a GO TO RW-ERR-END).
      *> OPEN EXTEND of a report file that is not present fails with
      *> I-O status 35 (§1985:VII.1.3.5), so the USE procedure runs
      *> (GR5). After a critical error the implementor determines what
      *> follows (GR6), so the procedure ends the run itself. WiseOwl
      *> warns (COBOL2375) on the violating form, a reference to a
      *> nondeclarative procedure (docs/CONFORMANCE.md D-DECLREF;
      *> kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DREFRW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RW-FILE ASSIGN TO "drefrw.dat"
               FILE STATUS IS RW-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  RW-FILE
           REPORT IS RW-RPT.
       WORKING-STORAGE SECTION.
       01  RW-STATUS PIC XX VALUE SPACES.
       REPORT SECTION.
       RD  RW-RPT.
       01  RW-DTL TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       DECLARATIVES.
       RW-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RW-FILE.
       RW-ERR-1.
           DISPLAY "USE PROCEDURE STATUS " RW-STATUS.
           PERFORM RW-ERR-NOTE.
           GO TO RW-ERR-END.
       RW-ERR-NOTE.
           DISPLAY "DECLARATIVE PARAGRAPH PERFORMED".
       RW-ERR-SKIPPED.
           DISPLAY "GO TO DID NOT TRANSFER".
       RW-ERR-END.
           STOP RUN.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           DISPLAY "OPEN EXTEND OF A FILE NOT PRESENT".
           OPEN EXTEND RW-FILE.
           DISPLAY "RETURNED TO THE MAIN PROCEDURE".
           STOP RUN.
      *>--- test
      *> id: 1985-GR-XIII_4_8_4-2-nondeclarative-reference
      *> rules: [1985-GR-XIII.4.8.4-2]
      *> flag: {kind: syntax, at: [85], why: "the reference to a nondeclarative procedure is found from the names of the program alone"}
      *> control: 1985-GR-XIII_4_8_4-2
      *> portable: unverified
      *>---
      *> §1985:XIII.4.8.4 GR2: "Within a declarative procedure, there must be no
      *> reference to any nondeclarative procedures." The line whose
      *> sequence number area reads << PERFORMs P-1, a procedure of the
      *> nondeclarative part: the violation. Its control 1985-GR-XIII_4_8_4-2
      *> performs a declarative paragraph there. WiseOwl compiles it and
      *> warns (COBOL2375, docs/CONFORMANCE.md D-DECLREF; kb/Work PB4995,
      *> PB5461).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DREFRWF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RW-FILE ASSIGN TO "drefrw.dat"
               FILE STATUS IS RW-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  RW-FILE
           REPORT IS RW-RPT.
       WORKING-STORAGE SECTION.
       01  RW-STATUS PIC XX VALUE SPACES.
       REPORT SECTION.
       RD  RW-RPT.
       01  RW-DTL TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       DECLARATIVES.
       RW-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RW-FILE.
       RW-ERR-1.
           DISPLAY "USE PROCEDURE STATUS " RW-STATUS.
<<         PERFORM P-1.
           GO TO RW-ERR-END.
       RW-ERR-NOTE.
           DISPLAY "DECLARATIVE PARAGRAPH PERFORMED".
       RW-ERR-SKIPPED.
           DISPLAY "GO TO DID NOT TRANSFER".
       RW-ERR-END.
           STOP RUN.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           DISPLAY "OPEN EXTEND OF A FILE NOT PRESENT".
           OPEN EXTEND RW-FILE.
           DISPLAY "RETURNED TO THE MAIN PROCEDURE".
           STOP RUN.
      *>--- test
      *> id: g85_bf26_09
      *> rules: [1985-GR-XIII.4.8.4-5]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:XIII.4.8.4 GR5 - which USE procedure runs for a report
      *> file. b: RPT-C is open OUTPUT, so its second OPEN OUTPUT (41,
      *> "An OPEN statement is attempted for a file in the open mode")
      *> runs USE-OUTPUT. c: OPEN EXTEND of the absent RPT-B (35) runs
      *> USE-EXTEND. a: RPT-A and RPT-D are named, so the same two
      *> failures on them run USE-FILE and neither mode procedure (the
      *> "except those files referenced by file-name-1" clause). A leg
      *> fails if the wrong procedure, or none, displays its name.
      *> WiseOwl COBOL continues after a critical 3x or 4x status
      *> (docs/conformance/3.5, kb/Work PB5591). RPT-C's report is
      *> initiated, generated and terminated between its two OPENs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2609.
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
       D-OUT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON OUTPUT.
       D-OUT-1.
           DISPLAY "USE-OUTPUT".
       D-EXT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON EXTEND.
       D-EXT-1.
           DISPLAY "USE-EXTEND".
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN EXTEND RPT-B.
           DISPLAY "OPEN-B " FS-B.
           OPEN EXTEND RPT-D.
           DISPLAY "OPEN-D " FS-D.
           OPEN OUTPUT RPT-C.
           DISPLAY "OPEN-C1 " FS-C.
           INITIATE REP-C.
           GENERATE DTL-C.
           TERMINATE REP-C.
           OPEN OUTPUT RPT-C.
           DISPLAY "OPEN-C2 " FS-C.
           CLOSE RPT-C.
           OPEN OUTPUT RPT-A.
           DISPLAY "OPEN-A1 " FS-A.
           OPEN OUTPUT RPT-A.
           DISPLAY "OPEN-A2 " FS-A.
           CLOSE RPT-A.
           EXIT PROGRAM.
       END PROGRAM G85BF2609.
      *>--- test
      *> id: g85_bf26_09-use-85
      *> rules: [1985-GR-XIII.4.8.4-5]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB6888. The portable form of g85_bf26_09, the EXTEND leg (c: OPEN EXTEND of the absent RPT-B, 35). §1985:XIII.4.8.4 GR5: the procedures of a USE statement "are executed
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
       PROGRAM-ID. G85B2609U.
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
           STOP RUN.
       D-OUT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON OUTPUT.
       D-OUT-1.
           DISPLAY "USE-OUTPUT".
           STOP RUN.
       D-EXT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON EXTEND.
       D-EXT-1.
           DISPLAY "USE-EXTEND".
           STOP RUN.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN EXTEND RPT-B.
           DISPLAY "NOT REACHED".
           STOP RUN.
      *>--- test
      *> id: g85_bf26_09-use2-85
      *> rules: [1985-GR-XIII.4.8.4-5]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB6888. The portable form of g85_bf26_09, the OUTPUT leg (b: the second OPEN OUTPUT of RPT-C, 41). §1985:XIII.4.8.4 GR5: the procedures of a USE statement "are executed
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
       PROGRAM-ID. G85B2609V.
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
           STOP RUN.
       D-OUT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON OUTPUT.
       D-OUT-1.
           DISPLAY "USE-OUTPUT".
           STOP RUN.
       D-EXT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON EXTEND.
       D-EXT-1.
           DISPLAY "USE-EXTEND".
           STOP RUN.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT RPT-C.
           DISPLAY "OPEN-C1 " FS-C.
           INITIATE REP-C.
           GENERATE DTL-C.
           TERMINATE REP-C.
           OPEN OUTPUT RPT-C.
           DISPLAY "NOT REACHED".
           STOP RUN.
      *>--- test
      *> id: g85_bf26_09-use3-85
      *> rules: [1985-GR-XIII.4.8.4-5]
      *> accept: [85]
      *> main: yes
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
           STOP RUN.
       D-OUT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON OUTPUT.
       D-OUT-1.
           DISPLAY "USE-OUTPUT".
           STOP RUN.
       D-EXT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON EXTEND.
       D-EXT-1.
           DISPLAY "USE-EXTEND".
           STOP RUN.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT RPT-A.
           DISPLAY "OPEN-A1 " FS-A.
           OPEN OUTPUT RPT-A.
           DISPLAY "NOT REACHED".
           STOP RUN.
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
      *> main: yes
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
           STOP RUN.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           OPEN EXTEND RPT-A.
           STOP RUN.
      *>--- test
      *> id: g85_bf27_07
      *> rules: [1985-SR-XIII.4.8.3-4]
      *> accept: [85]
      *> main: yes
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
           STOP RUN.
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
           STOP RUN.
