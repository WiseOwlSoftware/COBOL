      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VII_4_3_2
      *> rules: [1985-FMT-VII.4.3.2]
      *> accept: [85]
      *>---
      *> §1985:VII.4.3.2 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPENT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "OPENF1"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "OPENF2"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F3 ASSIGN TO "OPENF3"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  R1 PIC X(5).
       FD  F2
           LABEL RECORDS ARE STANDARD.
       01  R2 PIC X(5).
       FD  F3
           LABEL RECORDS ARE STANDARD.
       01  R3 PIC X(5).
       WORKING-STORAGE SECTION.
       01  SW PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2.
           MOVE "ONE-1" TO R1.
           WRITE R1.
           MOVE "TWO-1" TO R2.
           WRITE R2.
           CLOSE F1 F2.
           OPEN EXTEND F1.
           MOVE "ONE-2" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN I-O F2.
           READ F2 AT END DISPLAY "EOF2".
           MOVE "TWO-X" TO R2.
           REWRITE R2.
           CLOSE F2.
           OPEN INPUT F1 F2 OUTPUT F3.
           READ F1 AT END DISPLAY "EOF1".
           DISPLAY R1.
           READ F1 AT END DISPLAY "EOF1".
           DISPLAY R1.
           READ F1 AT END DISPLAY "EOF1".
           READ F2 AT END DISPLAY "EOF2".
           DISPLAY R2.
           MOVE "THREE" TO R3.
           WRITE R3.
           CLOSE F1 F2 F3.
           OPEN INPUT F3.
           READ F3 AT END DISPLAY "EOF3".
           DISPLAY R3.
           CLOSE F3.
           IF SW = 1
               OPEN INPUT F1 REVERSED F2 WITH NO REWIND
                    OUTPUT F3 WITH NO REWIND.
           EXIT PROGRAM.
       END PROGRAM OPENT.
      *>--- test
      *> id: pb5845_linage_open_refused_85
      *> rules: [1985-GR-VII.1.3.5-5, 1985-GR-VII.1.3.5-L2.5, 1985-GR-VII.4.3.4-1, 1985-GR-VII.4.3.4-4]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The run unit's status reading
      *> (wiseowl/status-reads/85.json) is `continues`: the program
      *> goes on past a critical I-O status (90 on pb5845a-1.prt), and
      *> its expected lines hold only where the run unit does. "Certain
      *> classes of I-O status values indicate critical error
      *> conditions" and "the implementor determines what action is
      *> taken after the execution of any applicable USE AFTER STANDARD
      *> EXCEPTION procedure" (§1985:VII.1.3.5; §1985:C.2 item 43), so
      *> no portable program observes those lines. The test stays out
      *> of the portable suite and WiseOwl alone runs it.
      *> kb/Work PB5845. An OPEN OUTPUT whose LINAGE values violate the
      *> value rules is refused with the implementor-defined status 90
      *> (docs/conformance/7/DOC-A.1-110.md), and at COBOL-85 that
      *> leaves the file NOT open. Every derivation below is from the
      *> 1985 text, checked with scripts/spec/cite.py --check:
      *>  - 1985 VII.3.7.4 GR2 "The value must be greater than zero"
      *>    (the page body) and GR3 "The value must be greater than zero
      *>    and not greater than integer-1" (the footing start).
      *>  - 1985 VII.1.3.5 GR5 (status 9x): "The input-output statement
      *>    was unsuccessfully executed as a result of a condition that
      *>    is specified by the implementor". So the refused OPEN is an
      *>    unsuccessful OPEN.
      *>  - 1985 VII.4.3.4 GR1: "The successful execution of an OPEN
      *>    statement determines the availability of the file and
      *>    results in the file being in an open mode", and GR4: "An OPEN
      *>    statement must be successfully executed prior to the
      *>    execution of any of the permissible input-output
      *>    statements". After the 90 the file is not in an open mode.
      *>  - 1985 VII.1.3.5 GRL2.4: a WRITE attempted on a file not open
      *>    in the output or extend mode is status 48 (g), a CLOSE
      *>    attempted for a file not in the open mode is 42 (b), an OPEN
      *>    attempted for a file in the open mode is 41 (a).
      *>  - 1985 VII.1.3.5 GRL2.5: a 9x condition must not duplicate a
      *>    4x one, so a WRITE of the not-open file is 48, never 90.
      *> Expected values by statement (the USE procedure runs for each
      *> unsuccessful statement and shows the status it was given):
      *>  OPEN OUTPUT F1, W-N 0: 90, USE. A second OPEN OUTPUT of the
      *>    file that is still not open meets the same zero: 90 again,
      *>    never 41 (the file is not in the open mode, GRL2.4 a).
      *>  WRITE R1: 48, USE. CLOSE F1: 42, USE.
      *>  W-N 3: OPEN OUTPUT 00 and WRITE 00 (the zero was the cause).
      *>  W-N 0 with F1 now open: OPEN OUTPUT is 41, USE: GRL2.4 a) is
      *>    the condition that applies to a file in the open mode, and
      *>    the file stays open (its CLOSE is 00).
      *>  OPEN INPUT F1 with W-N 0: 37, not 90. VII.3.7.4 GR6 reads the
      *>    LINAGE values only "at the time the file is opened by the
      *>    execution of an OPEN statement with the OUTPUT phrase". The
      *>    OPEN INPUT of a LINAGE file answers 37 since kb/Work PB5815:
      *>    such a file does not support read operations
      *>    (docs/conformance/7/DOC-A.1-146.md (c')), and 1985 VII.1.3.5
      *>    GRL2.3 makes that 37: "The INPUT phrase is specified but
      *>    the file will not support read operations". The file is not
      *>    open after it, so CLOSE-3 is 42.
      *>  F2, footing 0 and then 6 (body 5): 90 both times, WRITE 48,
      *>    CLOSE 42 for the first; footing 5 (not greater than the body)
      *>    is accepted, 00.
      *> Why each leg can fail: a runtime that keeps the connector open
      *> after the 90 answers OPEN-2 41, WRITE 90 and CLOSE-1 00 (the
      *> COBOL-2002 and later continuation, VCR row 7.84).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5845A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5845a-1.prt"
               ORGANIZATION SEQUENTIAL
               FILE STATUS IS FS1.
           SELECT F2 ASSIGN TO "pb5845a-2.prt"
               ORGANIZATION SEQUENTIAL
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD F1
           LINAGE IS W-N LINES.
       01 R1 PIC X(10).
       FD F2
           LINAGE IS 5 LINES WITH FOOTING AT W-F.
       01 R2 PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS1 PIC XX VALUE "??".
       01 FS2 PIC XX VALUE "??".
       01 W-N PIC 99 VALUE 0.
       01 W-F PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       USE-F1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       USE-F1-P.
           DISPLAY "USE-1 FS=" FS1.
       USE-F2 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F2.
       USE-F2-P.
           DISPLAY "USE-2 FS=" FS2.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P0.
           OPEN OUTPUT F1.
           DISPLAY "OPEN-1 FS=" FS1.
           OPEN OUTPUT F1.
           DISPLAY "OPEN-2 FS=" FS1.
           MOVE "LINE" TO R1.
           WRITE R1.
           DISPLAY "WRITE-1 FS=" FS1.
           CLOSE F1.
           DISPLAY "CLOSE-1 FS=" FS1.
           MOVE 3 TO W-N.
           OPEN OUTPUT F1.
           DISPLAY "OPEN-3 FS=" FS1.
           WRITE R1.
           DISPLAY "WRITE-2 FS=" FS1.
           MOVE 0 TO W-N.
           OPEN OUTPUT F1.
           DISPLAY "OPEN-4 FS=" FS1.
           CLOSE F1.
           DISPLAY "CLOSE-2 FS=" FS1.
           OPEN INPUT F1.
           DISPLAY "OPEN-5 FS=" FS1.
           CLOSE F1.
           DISPLAY "CLOSE-3 FS=" FS1.
           OPEN OUTPUT F2.
           DISPLAY "F-OPEN-1 FS=" FS2.
           MOVE "LINE" TO R2.
           WRITE R2.
           DISPLAY "F-WRITE FS=" FS2.
           CLOSE F2.
           DISPLAY "F-CLOSE FS=" FS2.
           MOVE 6 TO W-F.
           OPEN OUTPUT F2.
           DISPLAY "F-OPEN-2 FS=" FS2.
           MOVE 5 TO W-F.
           OPEN OUTPUT F2.
           DISPLAY "F-OPEN-3 FS=" FS2.
           CLOSE F2.
           DISPLAY "F-CLOSE-2 FS=" FS2.
           EXIT PROGRAM.
       END PROGRAM PB5845A.
      *>--- test
      *> id: pb5815_print_file_not_read_back_85
      *> rules: [1985-GR-VII.2.6.3-2, 1985-GR-VII.4.3.4-17, 1985-GR-VII.4.7.4-12]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB5815 - a record sequential PRINT file is not read
      *> back. §1985:VII.2.6.3 GR2: "a record is identified by a
      *> predecessor-successor relationship established when the
      *> record is placed into the file". A file written with the
      *> ADVANCING phrase (and every plain WRITE of it, which acts
      *> "as if the user had specified AFTER ADVANCING 1 LINE",
      *> §1985:VII.4.7.4 GR16), or described with a LINAGE clause,
      *> carries its print controls between its records, so a READ
      *> cannot return the records as placed. The determination
      *> (docs/CONFORMANCE.md DOC-A.1-146 (c')) is that such a file
      *> does not support read operations, so OPEN INPUT and OPEN
      *> I-O are status 37 (§1985:VII.1.3.5: "The INPUT phrase is
      *> specified but the file will not support read operations",
      *> "The I-O phrase is specified but the file will not support
      *> the input and output operations"; GR17 for I-O), and a READ
      *> or REWRITE of the file not open is 47 or 49.
      *> Why each leg can fail:
      *>   PA  AFTER ADVANCING 2, then a plain WRITE: OPEN INPUT and
      *>       OPEN I-O are 37 where a fixed-block READ would return
      *>       00 with print controls in the record (the defect);
      *>       READ is 47 (§1985:VII.1.3.5 "The execution of a READ
      *>       statement is attempted on a file not open in the input
      *>       or I-O mode"). OPEN EXTEND still writes: 00.
      *>   PL  LINAGE IS 5 LINES, two plain WRITEs: OPEN I-O is 37
      *>       where it was 00 and REWRITE overwrote a line end;
      *>       REWRITE is then 49; OPEN INPUT is 37.
      *>   PD  the only ADVANCING WRITE never executes: the file is a
      *>       print file by its description, so OPEN INPUT is 37
      *>       where three wrong records were read.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5815PRT85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PA ASSIGN TO "pb5815a.dat" FILE STATUS IS SA.
           SELECT PL ASSIGN TO "pb5815l.dat" FILE STATUS IS SL.
           SELECT PD ASSIGN TO "pb5815d.dat" FILE STATUS IS SX.
       DATA DIVISION.
       FILE SECTION.
       FD  PA.
       01  RA PIC X(3).
       FD  PL LINAGE IS 5 LINES.
       01  RL PIC X(6).
       FD  PD.
       01  RX PIC X(4).
       WORKING-STORAGE SECTION.
       01  SA PIC XX.
       01  SL PIC XX.
       01  SX PIC XX.
       01  SW PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PA.
           MOVE "A01" TO RA. WRITE RA AFTER ADVANCING 2 LINES.
           MOVE "A02" TO RA. WRITE RA.
           DISPLAY "PA WRITE " SA.
           CLOSE PA.
           OPEN INPUT PA.
           DISPLAY "PA OPEN INPUT " SA.
           READ PA AT END DISPLAY "PA AT END".
           DISPLAY "PA READ " SA.
           OPEN I-O PA.
           DISPLAY "PA OPEN I-O " SA.
           OPEN EXTEND PA.
           DISPLAY "PA OPEN EXTEND " SA.
           MOVE "A03" TO RA. WRITE RA.
           DISPLAY "PA WRITE " SA.
           CLOSE PA.
           DISPLAY "PA CLOSE " SA.
           OPEN OUTPUT PL.
           MOVE "LIN001" TO RL. WRITE RL.
           MOVE "LIN002" TO RL. WRITE RL.
           CLOSE PL.
           OPEN I-O PL.
           DISPLAY "PL OPEN I-O " SL.
           MOVE "REW001" TO RL. REWRITE RL.
           DISPLAY "PL REWRITE " SL.
           OPEN INPUT PL.
           DISPLAY "PL OPEN INPUT " SL.
           OPEN OUTPUT PD.
           MOVE "WXYZ" TO RX. WRITE RX.
           IF SW = 1
               WRITE RX AFTER ADVANCING 1 LINE.
           CLOSE PD.
           OPEN INPUT PD.
           DISPLAY "PD OPEN INPUT " SX.
           EXIT PROGRAM.
       END PROGRAM PB5815PRT85.
      *>--- test
      *> id: pb5815_print_file_open_no_use_no_status_85
      *> rules: [1985-GR-VII.2.6.3-2, 1985-GR-VII.4.3.4-17, 1985-GR-VII.4.7.4-12]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB5815 - the exception path of the print file's OPEN
      *> 37 with neither a USE declarative nor a FILE STATUS item. A
      *> record sequential file written AFTER ADVANCING carries its
      *> print controls between its records, so it does not support
      *> read operations (docs/CONFORMANCE.md DOC-A.1-146 (c')) and
      *> OPEN INPUT is status 37
      *> (§1985:VII.1.3.5: "The INPUT phrase is specified but the file
      *> will not support read operations").
      *> With nothing to receive it, the permanent error ends the run
      *> unit (WiseOwl: EC-I-O-PERMANENT-ERROR, fatal), so BEFORE OPEN
      *> is the only line. Fails if the OPEN succeeds or the error is
      *> passed over (AFTER OPEN printed).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5815NS85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PA ASSIGN TO "pb581585n.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  PA.
       01  RA PIC X(3).
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT PA.
           MOVE "A01" TO RA. WRITE RA AFTER ADVANCING 2 LINES.
           CLOSE PA.
           DISPLAY "BEFORE OPEN".
           OPEN INPUT PA.
           DISPLAY "AFTER OPEN".
           EXIT PROGRAM.
       END PROGRAM PB5815NS85.
      *>--- test
      *> id: pb5815_print_file_open_use_declarative_85
      *> rules: [1985-GR-VII.2.6.3-2, 1985-GR-VII.4.3.4-17, 1985-GR-VII.4.7.4-12]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB5815 - the exception paths of the print file's OPEN
      *> 37, with a USE declarative and with an OPTIONAL file. A record
      *> sequential file written AFTER ADVANCING carries its print
      *> controls between its records, so it does not support read
      *> operations (docs/CONFORMANCE.md DOC-A.1-146 (c')) and OPEN
      *> INPUT is status 37
      *> (§1985:VII.1.3.5: "The INPUT phrase is specified but the file
      *> will not support read operations").
      *> Why each leg can fail:
      *>   PA  no FILE STATUS, a USE AFTER STANDARD ERROR on PA: the 37
      *>       executes the USE procedure (DECL PA) and execution goes
      *>       on (AFTER OPEN). Fails if the OPEN succeeds (no DECL PA)
      *>       or the 37 bypasses the declarative (a fatal stop, no
      *>       AFTER OPEN).
      *>   PO  an OPTIONAL file described with LINAGE, absent: it is a
      *>       print file by its description, and the read capability
      *>       is asked before presence, so OPEN INPUT is 37, not the
      *>       successful open of an absent optional file. Fails if
      *>       the absent file's open answers first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5815US85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PA ASSIGN TO "pb581585u.dat".
           SELECT OPTIONAL PO ASSIGN TO "pb581585o-absent.dat"
               FILE STATUS IS SO.
       DATA DIVISION.
       FILE SECTION.
       FD  PA.
       01  RA PIC X(3).
       FD  PO LINAGE IS 5 LINES.
       01  RO PIC X(3).
       WORKING-STORAGE SECTION.
       01  SO PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON PA.
       D1. DISPLAY "DECL PA".
       END DECLARATIVES.
       M SECTION.
       M1.
           OPEN OUTPUT PA.
           MOVE "A01" TO RA. WRITE RA AFTER ADVANCING 2 LINES.
           CLOSE PA.
           OPEN INPUT PA.
           DISPLAY "AFTER OPEN".
           OPEN INPUT PO.
           DISPLAY "PO OPEN INPUT " SO.
           EXIT PROGRAM.
       END PROGRAM PB5815US85.
      *>--- test
      *> id: pb6965-reversed-line-delimited-85
      *> rules: [1985-GR-VII.2.8.4-3, 1985-SR-VII.4.3.3-1, 1985-GR-VII.4.3.4-10]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6965 - each citation checked with cite.py --check: OK.
      *> §1985:VII.2.8.4 GR3: the RECORD DELIMITER implementor-name chooses
      *> "the method used for determining the length of a variable length
      *> record", and GR1: "Any method used will not be reflected in the
      *> record area or the record size". ORGANIZATION is unwritten, so LW
      *> is a sequential file and §1985:VII.4.3.3 SR1 admits REVERSED: "The
      *> REVERSED phrase can only be used with sequential files". This
      *> implementation's line-delimited medium positions no record by its
      *> ordinal, so it cannot deliver the records in reversed order, and
      *> §1985:VII.4.3.4 GR10 applies: the phrase "will be ignored if they
      *> do not apply to the storage medium". The OPEN succeeds and the
      *> READs deliver the records in the order written, then at end.
      *> kb/Work PB6965: NOT PORTABLE. Whether REVERSED applies is
      *> decided by the storage medium, the implementor's choice, so the
      *> order expected here is this implementation's alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6965A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LW ASSIGN TO "pb6965.dat"
               RECORD DELIMITER IS LINE-SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  LW RECORD IS VARYING IN SIZE FROM 2 TO 9 CHARACTERS.
       01  LW-REC PIC X(9).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT LW
           MOVE "AA" TO LW-REC
           WRITE LW-REC
           MOVE "BBBB" TO LW-REC
           WRITE LW-REC
           MOVE "CCCCCC" TO LW-REC
           WRITE LW-REC
           CLOSE LW
           OPEN INPUT LW REVERSED
           DISPLAY "OPEN " FS
           READ LW AT END DISPLAY "END" END-READ
           DISPLAY "1 " FS " [" LW-REC "]"
           READ LW AT END DISPLAY "END" END-READ
           DISPLAY "2 " FS " [" LW-REC "]"
           READ LW AT END DISPLAY "END" END-READ
           DISPLAY "3 " FS " [" LW-REC "]"
           READ LW AT END DISPLAY "END" END-READ
           DISPLAY "4 " FS
           CLOSE LW
           EXIT PROGRAM.
       END PROGRAM PB6965A.
      *>--- test
      *> id: 1985-GR-VII_4_3_4-1
      *> rules: [1985-GR-VII.4.3.4-1]
      *> accept: [85]
      *>---
      *> §1985:VII.4.3.4 GR1 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPENTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "TFILE".
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE
           LABEL RECORDS ARE STANDARD.
       01  TREC PIC X(10).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT TFILE.
           MOVE "RECORD-ONE" TO TREC.
           WRITE TREC.
           CLOSE TFILE.
           OPEN OUTPUT TFILE.
           CLOSE TFILE.
           OPEN INPUT TFILE.
           READ TFILE
               AT END DISPLAY "EMPTY"
               NOT AT END DISPLAY "NOT EMPTY".
           CLOSE TFILE.
           EXIT PROGRAM.
       END PROGRAM OPENTST.
      *>--- test
      *> id: 1985-GR-VII_4_3_4-10
      *> rules: [1985-GR-VII.4.3.4-10]
      *> accept: [85]
      *>---
      *> §1985:VII.4.3.4 GR10 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOREW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO DISK
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F WITH NO REWIND.
           MOVE "REC1" TO F-REC.
           WRITE F-REC.
           MOVE "REC2" TO F-REC.
           WRITE F-REC.
           CLOSE F.
           OPEN INPUT F WITH NO REWIND.
           READ F
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY F-REC
           END-READ.
           CLOSE F.
           EXIT PROGRAM.
       END PROGRAM NOREW.
