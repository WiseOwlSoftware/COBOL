      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VII_4_4_2
      *> rules: [1985-FMT-VII.4.4.2]
      *> accept: [85]
      *>---
      *> §1985:VII.4.4.2 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO SEQFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE
           LABEL RECORDS ARE STANDARD.
       01  SEQ-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE.
           MOVE "ALPHA" TO SEQ-REC.
           WRITE SEQ-REC.
           CLOSE SEQ-FILE.
           OPEN INPUT SEQ-FILE.
           READ SEQ-FILE RECORD INTO WS-REC
               AT END DISPLAY "EOF1"
               NOT AT END DISPLAY WS-REC
           END-READ.
           READ SEQ-FILE INTO WS-REC
               AT END DISPLAY "EOF2"
               NOT AT END DISPLAY "UNEXPECTED"
           END-READ.
           CLOSE SEQ-FILE.
           EXIT PROGRAM.
       END PROGRAM RDTEST.
      *>--- test
      *> id: pb336_optional_absent_read_46-use-85
      *> rules: [1985-GR-VII.1.3.5-2, 1985-GR-VII.4.4.4-3, 1985-GR-VII.4.4.4-4]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.3.4 GR13: "the OPEN statement sets the file
      *> position indicator to indicate that an optional input file
      *> is not present"
      *> §1985:VII.4.4.4 GR10: "or that an optional input file is not
      *> present"
      *> §1985:VII.4.4.4 GR12: "no valid next record has been
      *> established"
      *> An optional input file that is not present opens 05, its
      *> first READ is the at end condition (10), and the READ after
      *> it is 46, which takes no AT END phrase: the USE procedure of
      *> the file runs.
      *> Sibling of the withdrawn pb336_optional_absent_read_46_85
      *> (kb/Work PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB336U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL SQA ASSIGN TO "pb336ua.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD SQA.
       01 SQA-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SQA.
       D1P.
           IF FS = "46"
               DISPLAY "USE " FS
               EXIT PROGRAM
           END-IF.
       END DECLARATIVES.
       MAIN-PARA SECTION.
       MAIN-1.
           OPEN INPUT SQA
           DISPLAY "SEQ-ABSENT OPEN=" FS
           READ SQA AT END DISPLAY "AT END " FS END-READ
           READ SQA AT END DISPLAY "UNREACHED AT END" END-READ
           DISPLAY "UNREACHED"
           EXIT PROGRAM.
       END PROGRAM PB336U.
      *>--- test
      *> id: pb810_read_46_takes_no_at_end-use-85
      *> rules: [1985-GR-VII.1.3.5-2, 1985-GR-VII.4.4.4-4]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.4.4 GR11: "If an at end condition does not occur
      *> during the execution of a READ statement, the AT END phrase
      *> is ignored"
      *> §1985:VII.4.4.4 GR12: "no valid next record has been
      *> established"
      *> A READ of an empty file takes its AT END phrase (10); the
      *> READ after it is not an at end condition but 46, so the AT
      *> END phrase is ignored and the USE procedure runs (GR10b,
      *> GR11b).
      *> Sibling of the withdrawn pb810_read_46_takes_no_at_end
      *> (kb/Work PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB810R46U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb810u-s.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SFS.
       DATA DIVISION.
       FILE SECTION.
       FD SQF.
       01 SQR PIC X(4).
       WORKING-STORAGE SECTION.
       01 SFS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON SQF.
       D1P.
           DISPLAY "DECL " SFS.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT SQF CLOSE SQF
           OPEN INPUT SQF
           READ SQF AT END DISPLAY "SQF-1 AT-END " SFS
               NOT AT END DISPLAY "SQF-1 NAE " SFS END-READ
           READ SQF AT END DISPLAY "SQF-2 AT-END " SFS
               NOT AT END DISPLAY "SQF-2 NAE " SFS END-READ
           DISPLAY "UNREACHED"
           EXIT PROGRAM.
       END PROGRAM PB810R46U.
      *>--- test
      *> id: pb3256_fd_record_size_redefiners_add_nothing_85
      *> rules: [1985-GR-VII.3.8.4-1, 1985-GR-VI.5.10.4-1, 1985-GR-VII.4.4.4-13]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB3256, the 1985 twin of
      *> pb3256_fd_record_size_redefiners_add_nothing. FD F has no
      *> RECORD clause, so each record's size is the one its record
      *> description entry defines (§1985:VII.3.8.4 GR1). Every
      *> record is 4 characters: in RC, CR and CB REDEFINES CA, and
      *> a redefiner's storage starts at the item it redefines
      *> (§1985:VI.5.10.4 GR1), so neither adds to RC's size. The
      *> compiler once counted both and gave F a 12-character record.
      *> G writes one 6-character record "12AB56" to the same
      *> physical file. The implementor's fixed-length record
      *> sequential format carries no record length on the medium
      *> (docs/CONFORMANCE.md DOC-A.1-146), so F reads the 6
      *> characters as one full 4-character record and a short final
      *> record of 2. §1985:VII.4.4.4 GR13: a record shorter than
      *> the minimum is read successfully with the record length
      *> conflict status '04', the area to the right of the
      *> characters read undefined (only RA(1:2) is shown).
      *> Expected: R1 00 12AB, R2 04 56, then the AT END phrase
      *> with '10' (the declarative does not run), then a READ with
      *> no AT END phrase after the end, '46', which runs the USE
      *> declarative. At a 12-character record the first READ is
      *> the short one: R1 04 12AB, then AT END on the second READ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3256B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G ASSIGN TO "PB3256B.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F ASSIGN TO "PB3256B.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  G.
       01  GR PIC X(6).
       FD  F.
       01  RA PIC X(4).
       01  RG.
           05 RG-1 PIC 99.
           05 RG-1X REDEFINES RG-1 PIC XX.
           05 RG-2 PIC XX.
       01  RC.
           05 CA PIC X(4).
           05 CR REDEFINES CA PIC X(4).
           05 CB REDEFINES CA.
              10 CB-1 PIC X(2).
              10 CB-2 PIC X(2).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       F-ERR-1.
           DISPLAY "DECL " FS.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT G.
           MOVE "12AB56" TO GR.
           WRITE GR.
           CLOSE G.
           OPEN INPUT F.
           READ F AT END DISPLAY "EOF-1 " FS.
           DISPLAY "R1 " FS " " RA.
           READ F AT END DISPLAY "EOF-2 " FS.
           DISPLAY "R2 " FS " " RA(1:2).
           READ F AT END DISPLAY "AT END " FS.
           READ F.
           DISPLAY "R4 " FS.
           CLOSE F.
           EXIT PROGRAM.
       END PROGRAM PB3256B.
      *>--- test
      *> id: g85_f20_01
      *> rules: [1985-GR-VII.4.4.4-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VII.4.4.4 GR1 - a sequential READ executes only on a
      *> file open in the input or I-O mode: "The file referenced by
      *> file-name-1 must be open in the input or I-O mode at the time
      *> this statement is executed." The permitted modes are shown
      *> succeeding and the others shown refused with the status the
      *> 1985 text gives them, §1985:VII.1.3.5: "The input-output
      *> statement is successfully executed and no further information
      *> is available" = 00, and "The execution of a READ statement is
      *> attempted on a file not open in the input or I-O mode" = 47.
      *> NOTOPEN, OUTPUT and EXTEND are not input or I-O: 47 each, and
      *> the AT END imperative does not run (47 is a logic error, not
      *> the at end condition). INPUT and I-O deliver REC1 then REC2
      *> with 00. A compiler that let READ through in OUTPUT or EXTEND
      *> mode, or refused it in INPUT or I-O mode, fails a line.
      *> Continuing after a 4x status with no USE procedure is the
      *> implementor's choice (§1985:VII.1.3.5); WiseOwl continues.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2001.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g85f2001.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           READ F AT END DISPLAY "NOTOPEN-AT-END" END-READ
           DISPLAY "NOTOPEN-READ=" ST
           OPEN OUTPUT F
           MOVE "REC1" TO F-REC
           WRITE F-REC
           MOVE "REC2" TO F-REC
           WRITE F-REC
           READ F AT END DISPLAY "OUTPUT-AT-END" END-READ
           DISPLAY "OUTPUT-READ=" ST
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "INPUT-AT-END" END-READ
           DISPLAY "INPUT-READ=" ST " " F-REC
           READ F AT END DISPLAY "INPUT-AT-END" END-READ
           DISPLAY "INPUT-READ=" ST " " F-REC
           CLOSE F
           OPEN I-O F
           READ F AT END DISPLAY "IO-AT-END" END-READ
           DISPLAY "IO-READ=" ST " " F-REC
           READ F AT END DISPLAY "IO-AT-END" END-READ
           DISPLAY "IO-READ=" ST " " F-REC
           CLOSE F
           OPEN EXTEND F
           READ F AT END DISPLAY "EXTEND-AT-END" END-READ
           DISPLAY "EXTEND-READ=" ST
           CLOSE F
           EXIT PROGRAM.
       END PROGRAM G85F2001.
      *>--- test
      *> id: g85_f20_01-extend-use-85
      *> rules: [1985-GR-VII.4.4.4-1]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.4.4 GR1: "must be open in the input or I-O mode
      *> at the time this statement is executed"
      *> §1985:VII.1.3.5: "The execution of a READ statement is
      *> attempted on a file not open in the input or I-O mode"
      *> A READ needs the file open in the input or I-O mode: it
      *> succeeds in both (00) and a READ of a file open in the
      *> extend mode ends 47.
      *> Sibling of the withdrawn g85_f20_01 (kb/Work PB6880, PB6883,
      *> PB6888): the critical I-O status is displayed inside a USE
      *> procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2001E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g85f2001ue.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       D1-P.
           DISPLAY "USE " ST.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "REC1" TO F-REC
           WRITE F-REC
           MOVE "REC2" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "INPUT-AT-END" END-READ
           DISPLAY "INPUT-READ=" ST " " F-REC
           READ F AT END DISPLAY "INPUT-AT-END" END-READ
           DISPLAY "INPUT-READ=" ST " " F-REC
           CLOSE F
           OPEN I-O F
           READ F AT END DISPLAY "IO-AT-END" END-READ
           DISPLAY "IO-READ=" ST " " F-REC
           READ F AT END DISPLAY "IO-AT-END" END-READ
           DISPLAY "IO-READ=" ST " " F-REC
           CLOSE F
           OPEN EXTEND F
           READ F AT END DISPLAY "EXTEND-AT-END" END-READ
           DISPLAY "UNREACHED"
           EXIT PROGRAM.
       END PROGRAM G85F2001E.
      *>--- test
      *> id: g85_f20_01-notopen-use-85
      *> rules: [1985-GR-VII.4.4.4-1]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.4.4 GR1: "must be open in the input or I-O mode
      *> at the time this statement is executed"
      *> §1985:VII.1.3.5: "The execution of a READ statement is
      *> attempted on a file not open in the input or I-O mode"
      *> A READ needs the file open in the input or I-O mode: it
      *> succeeds in both (00) and a READ of a file not open ends 47.
      *> Sibling of the withdrawn g85_f20_01 (kb/Work PB6880, PB6883,
      *> PB6888): the critical I-O status is displayed inside a USE
      *> procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2001N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g85f2001un.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       D1-P.
           DISPLAY "USE " ST.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "REC1" TO F-REC
           WRITE F-REC
           MOVE "REC2" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "INPUT-AT-END" END-READ
           DISPLAY "INPUT-READ=" ST " " F-REC
           READ F AT END DISPLAY "INPUT-AT-END" END-READ
           DISPLAY "INPUT-READ=" ST " " F-REC
           CLOSE F
           OPEN I-O F
           READ F AT END DISPLAY "IO-AT-END" END-READ
           DISPLAY "IO-READ=" ST " " F-REC
           READ F AT END DISPLAY "IO-AT-END" END-READ
           DISPLAY "IO-READ=" ST " " F-REC
           CLOSE F
           READ F AT END DISPLAY "NOTOPEN-AT-END" END-READ
           DISPLAY "UNREACHED"
           EXIT PROGRAM.
       END PROGRAM G85F2001N.
      *>--- test
      *> id: g85_f20_01-output-use-85
      *> rules: [1985-GR-VII.4.4.4-1]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.4.4 GR1: "must be open in the input or I-O mode
      *> at the time this statement is executed"
      *> §1985:VII.1.3.5: "The execution of a READ statement is
      *> attempted on a file not open in the input or I-O mode"
      *> A READ needs the file open in the input or I-O mode: it
      *> succeeds in both (00) and a READ of a file open in the
      *> output mode ends 47.
      *> Sibling of the withdrawn g85_f20_01 (kb/Work PB6880, PB6883,
      *> PB6888): the critical I-O status is displayed inside a USE
      *> procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2001O.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g85f2001uo.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       D1-P.
           DISPLAY "USE " ST.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "REC1" TO F-REC
           WRITE F-REC
           MOVE "REC2" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "INPUT-AT-END" END-READ
           DISPLAY "INPUT-READ=" ST " " F-REC
           READ F AT END DISPLAY "INPUT-AT-END" END-READ
           DISPLAY "INPUT-READ=" ST " " F-REC
           CLOSE F
           OPEN I-O F
           READ F AT END DISPLAY "IO-AT-END" END-READ
           DISPLAY "IO-READ=" ST " " F-REC
           READ F AT END DISPLAY "IO-AT-END" END-READ
           DISPLAY "IO-READ=" ST " " F-REC
           CLOSE F
           OPEN OUTPUT F
           READ F AT END DISPLAY "OUTPUT-AT-END" END-READ
           DISPLAY "UNREACHED"
           EXIT PROGRAM.
       END PROGRAM G85F2001O.
      *>--- test
      *> id: 1985-GR-VII_4_4_4-10
      *> rules: [1985-GR-VII.4.4.4-10]
      *> accept: [85]
      *>---
      *> §1985:VII.4.4.4 GR10 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ATEND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "F1DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  F1-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-USE PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       F1-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       F1-ERR-P.
           MOVE "Y" TO WS-USE.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F1.
           MOVE "ABCDE" TO F1-REC.
           WRITE F1-REC.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 AT END DISPLAY "UNEXPECTED END".
           DISPLAY F1-REC.
           READ F1 AT END DISPLAY "AT END " WS-STAT.
           DISPLAY "USE " WS-USE.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM ATEND.
