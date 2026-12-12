      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VII_4_7_2
      *> rules: [1985-FMT-VII.4.7.2]
      *> portable: unverified
      *>---
      *> §1985:VII.4.7.2 (THE WRITE STATEMENT). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2269 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO OUTDD.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE
           LABEL RECORDS ARE STANDARD.
       01  OUT-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE.
           MOVE "HELLO" TO OUT-REC.
           WRITE OUT-REC ADVANCING 1 LINE.
           CLOSE OUT-FILE.
           STOP RUN.
      *>--- test
      *> id: 1985-FMT-VII_4_7_2-end-of-page-pair
      *> rules: [1985-FMT-VII.4.7.2]
      *> accept: [85]
      *>---
      *> §1985:VII.4.7.2: WRITE record-name-1 [ FROM identifier-1 ]
      *> [ AFTER ADVANCING identifier-2 LINE ] [ AT END-OF-PAGE
      *> imperative-statement-1 ] [ NOT AT END-OF-PAGE
      *> imperative-statement-2 ] [ END-WRITE ], in that order. The
      *> branch each WRITE takes is derived from the 1985 text (each
      *> cite.py --check OK): OPEN OUTPUT sets LINAGE-COUNTER to one
      *> (§1985:VII.3.7.4 GR9d); AFTER ADVANCING 1 LINE adds one
      *> (GR9c2). With no FOOTING phrase "no end-of-page condition
      *> independent of the page overflow condition exists" (GR1), and
      *> an automatic page overflow occurs when a WRITE "would cause
      *> the LINAGE-COUNTER to exceed the value specified by
      *> integer-1" (§1985:VII.4.7.4 GR18), after which the device is
      *> at the first line of the next page and the END-OF-PAGE
      *> imperative runs. LINAGE IS 3: WRITE 1 takes the counter to
      *> 2, WRITE 2 to 3, WRITE 3 would take it to 4 (overflow: EOP 3,
      *> then the counter is one on the new page, GR9c4), WRITE 4 to 2.
      *> So the program prints NOEOP 1, NOEOP 2, EOP 3, NOEOP 4. A
      *> compiler that refuses the format fails at translation; one
      *> that runs the wrong phrase fails the comparison (registrar
      *> re-read, 2026-11-15).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RR85W1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "rr85w1.prt"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF LINAGE IS 3 LINES.
       01  PR PIC X(10).
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       01  I PIC 9 VALUE 0.
       01  L PIC X(4) VALUE "LINE".
       01  I-E PIC X.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT PRTF
           PERFORM 4 TIMES
             ADD 1 TO I
             WRITE PR FROM L AFTER ADVANCING N LINE
               AT END-OF-PAGE
               MOVE I TO I-E
               DISPLAY "EOP " I-E
               NOT AT END-OF-PAGE
               MOVE I TO I-E
               DISPLAY "NOEOP " I-E
             END-WRITE
           END-PERFORM
           CLOSE PRTF
           EXIT PROGRAM.
       END PROGRAM RR85W1.
      *>--- test
      *> id: 1985-FMT-VII_4_7_2-not-at-end-of-page-first
      *> rules: [1985-FMT-VII.4.7.2]
      *> portable: unverified
      *>---
      *> A refusal at 85. §1985:VII.4.7.2 prints [ AT END-OF-PAGE
      *> imperative-statement-1 ] before [ NOT AT END-OF-PAGE
      *> imperative-statement-2 ], and §1985:IV.2.1 requires the
      *> clauses "in the sequence given in the general format" (both
      *> cite.py --check OK). The program writes the NOT phrase first,
      *> so WiseOwl refuses it at 85 with COBOL0900 at its AT
      *> END-OF-PAGE; a compiler that accepts it fails. The printed
      *> order runs in 1985-FMT-VII_4_7_2-end-of-page-pair (registrar
      *> re-read, 2026-11-15).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RR85W2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "rr85w2.prt"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF LINAGE IS 3 LINES.
       01  PR PIC X(10).
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       01  I PIC 9 VALUE 0.
       01  L PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT PRTF
           PERFORM 4 TIMES
             ADD 1 TO I
             WRITE PR FROM L AFTER ADVANCING N LINE
               NOT AT END-OF-PAGE DISPLAY "NOEOP " I
               AT END-OF-PAGE DISPLAY "EOP " I
             END-WRITE
           END-PERFORM
           CLOSE PRTF
           STOP RUN.
      *>--- test
      *> id: 1985-FMT-VII_4_7_2-function-advancing-operand
      *> rules: [1985-FMT-VII.4.7.2, 1985-SR-IV.4.3.8.3.3-4]
      *> portable: unverified
      *>---
      *> A refusal at 85. §1985:VII.4.7.2 writes the ADVANCING count
      *> as identifier-2 or integer-1, and §1985:IV.4.3.8.3.3 SR4
      *> says a numeric or integer function "may be used only in an
      *> arithmetic expression" (both cite.py --check OK). The program
      *> writes FUNCTION INTEGER (1.5) as identifier-2, so WiseOwl
      *> refuses it at 85 with COBOL0900 at the function; a compiler
      *> that accepts it fails (registrar re-read, 2026-11-15; the
      *> landed fix is kb/Work PB5108).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RR85W3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "rr85w3.prt"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF LINAGE IS 3 LINES.
       01  PR PIC X(10).
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       01  I PIC 9 VALUE 0.
       01  L PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT PRTF
           PERFORM 4 TIMES
             ADD 1 TO I
             WRITE PR FROM L AFTER ADVANCING FUNCTION INTEGER (1.5)
               LINES
             END-WRITE
           END-PERFORM
           CLOSE PRTF
           STOP RUN.
      *>--- test
      *> id: pb5914_line_delimited_advancing_keeps_size_85
      *> rules: [1985-GR-VII.2.8.4-1, 1985-GR-VII.4.7.4-16]
      *> accept: [85]
      *>---
      *> kb/Work PB5914 - a WRITE with an ADVANCING phrase (or, in a
      *> file that has one, a plain WRITE) to a file whose records the
      *> line delimiter frames (RECORD DELIMITER IS LINE-SEQUENTIAL)
      *> keeps the record at its size, exactly as the plain WRITE of
      *> kb/Work PB5903 does. The rule, checked with cite.py:
      *> - §1985:VII.2.8.4 GR1: the clause names "the method of
      *>   determining the length of a variable length record on the
      *>   external medium. Any method used will not be reflected in
      *>   the record area or the record size used within the program."
      *>   So the record written is the 10 characters of OREC, the
      *>   trailing spaces among them, whatever the print control.
      *> The writer takes two WRITEs of the 10-character record, one
      *> AFTER ADVANCING and one with no phrase (§1985:VII.4.7.4 GR16:
      *> automatic advancing), then, in a second pass, two BEFORE
      *> ADVANCING. The reader counts the lines that hold a whole
      *> record. EXPECTED:
      *>  W 00
      *>  each record 10 characters, 00, IL 10, spaces kept:
      *>   [AB        ] [EF        ] N 2
      *>   [CD        ] [GH        ] N 4
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5914A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LW ASSIGN TO "P5914A.DAT"
               ORGANIZATION IS SEQUENTIAL
               RECORD DELIMITER IS LINE-SEQUENTIAL
               FILE STATUS IS FSW.
           SELECT LR ASSIGN TO "P5914A.DAT"
               ORGANIZATION IS SEQUENTIAL
               RECORD DELIMITER IS LINE-SEQUENTIAL
               FILE STATUS IS FSR.
       DATA DIVISION.
       FILE SECTION.
       FD  LW RECORD CONTAINS 1 TO 10 CHARACTERS.
       01  OREC        PIC X(10).
       FD  LR
           RECORD IS VARYING IN SIZE FROM 1 TO 10 CHARACTERS
               DEPENDING ON IL.
       01  IREC        PIC X(10).
       WORKING-STORAGE SECTION.
       01  FSW         PIC XX.
       01  FSR         PIC XX.
       01  IL          PIC 99.
       01  N           PIC 9 VALUE 0.
       01  EOFF        PIC X VALUE "N".
       01  IL-E PIC Z9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LW.
           MOVE "AB" TO OREC.
           WRITE OREC AFTER ADVANCING 1 LINE.
           MOVE "EF" TO OREC.
           WRITE OREC.
           CLOSE LW.
           DISPLAY "W " FSW.
           PERFORM READ-BACK.
           OPEN OUTPUT LW.
           MOVE "CD" TO OREC.
           WRITE OREC BEFORE ADVANCING 1 LINE.
           MOVE "GH" TO OREC.
           WRITE OREC BEFORE ADVANCING 1 LINE.
           CLOSE LW.
           PERFORM READ-BACK.
           EXIT PROGRAM.
       READ-BACK.
           MOVE "N" TO EOFF.
           OPEN INPUT LR.
           PERFORM UNTIL EOFF = "Y"
               READ LR AT END MOVE "Y" TO EOFF
               NOT AT END
                   IF IL = 10
                       ADD 1 TO N
                       MOVE IL TO IL-E
                       DISPLAY FSR " " IL-E " [" IREC "]"
                   END-IF
               END-READ
           END-PERFORM.
           CLOSE LR.
           MOVE N TO N-E
           DISPLAY "N " N-E.
       END PROGRAM P5914A.
      *>--- test
      *> id: g85_f20_03
      *> rules: [1985-GR-VII.4.7.4-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VII.4.7.4 GR1 - a sequential WRITE executes only on a
      *> file open in the output or (level 2) extend mode: "must be
      *> open in the output or extend mode at the time of the execution
      *> of this statement." OUTPUT writes AAAA and EXTEND appends BBBB,
      *> each §1985:VII.1.3.5 "The input-output statement is
      *> successfully executed and no further information is
      *> available" = 00; the read-back in the input mode shows AAAA,
      *> BBBB, then "no next logical record exists in the file" = 10
      *> with its AT END imperative run (the at end condition).
      *> The file never opened, and the file open in the input and in
      *> the I-O mode, each get "The execution of a WRITE statement is
      *> attempted on a file not open in the output or extend mode" =
      *> 48. Those attempts come after the read-back, so no line
      *> depends on what a refused WRITE leaves in the file. A compiler
      *> that refused the EXTEND write, overwrote instead of appending,
      *> or let WRITE through in INPUT or I-O mode fails a line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2003.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g85f2003.dat"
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
           MOVE "XXXX" TO F-REC
           WRITE F-REC
           DISPLAY "NOTOPEN-WRITE=" ST
           OPEN OUTPUT F
           MOVE "AAAA" TO F-REC
           WRITE F-REC
           DISPLAY "OUTPUT-WRITE=" ST
           CLOSE F
           OPEN EXTEND F
           MOVE "BBBB" TO F-REC
           WRITE F-REC
           DISPLAY "EXTEND-WRITE=" ST
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "AT-END" END-READ
           DISPLAY "CHECK=" ST " " F-REC
           READ F AT END DISPLAY "AT-END" END-READ
           DISPLAY "CHECK=" ST " " F-REC
           READ F AT END DISPLAY "AT-END" END-READ
           DISPLAY "CHECK=" ST
           MOVE "CCCC" TO F-REC
           WRITE F-REC
           DISPLAY "INPUT-WRITE=" ST
           CLOSE F
           OPEN I-O F
           MOVE "DDDD" TO F-REC
           WRITE F-REC
           DISPLAY "IO-WRITE=" ST
           CLOSE F
           EXIT PROGRAM.
       END PROGRAM G85F2003.
      *>--- test
      *> id: g85_f20_03-input-use-85
      *> rules: [1985-GR-VII.4.7.4-1]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.7.4 GR1: "must be open in the output or extend
      *> mode at the time of the execution of this statement"
      *> §1985:VII.1.3.5: "The execution of a WRITE statement is
      *> attempted on a file not open in the output"
      *> A WRITE needs the file open in the output or extend mode: it
      *> succeeds in both (00) and a WRITE to a file open in the
      *> input mode ends 48.
      *> Sibling of the withdrawn g85_f20_03 (kb/Work PB6880, PB6883,
      *> PB6888): the critical I-O status is displayed inside a USE
      *> procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2003I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g85f2003ui.dat"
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
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "AAAA" TO F-REC
           WRITE F-REC
           DISPLAY "OUTPUT-WRITE=" ST
           CLOSE F
           OPEN EXTEND F
           MOVE "BBBB" TO F-REC
           WRITE F-REC
           DISPLAY "EXTEND-WRITE=" ST
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "AT-END" END-READ
           DISPLAY "CHECK=" ST " " F-REC
           READ F AT END DISPLAY "AT-END" END-READ
           DISPLAY "CHECK=" ST " " F-REC
           READ F AT END DISPLAY "AT-END" END-READ
           DISPLAY "CHECK=" ST
           MOVE "CCCC" TO F-REC
           WRITE F-REC
           DISPLAY "UNREACHED"
           STOP RUN.
      *>--- test
      *> id: g85_f20_03-io-use-85
      *> rules: [1985-GR-VII.4.7.4-1]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.7.4 GR1: "must be open in the output or extend
      *> mode at the time of the execution of this statement"
      *> §1985:VII.1.3.5: "The execution of a WRITE statement is
      *> attempted on a file not open in the output"
      *> A WRITE needs the file open in the output or extend mode: it
      *> succeeds in both (00) and a WRITE to a file open in the I-O
      *> mode ends 48.
      *> Sibling of the withdrawn g85_f20_03 (kb/Work PB6880, PB6883,
      *> PB6888): the critical I-O status is displayed inside a USE
      *> procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2003I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g85f2003ui.dat"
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
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "AAAA" TO F-REC
           WRITE F-REC
           DISPLAY "OUTPUT-WRITE=" ST
           CLOSE F
           OPEN EXTEND F
           MOVE "BBBB" TO F-REC
           WRITE F-REC
           DISPLAY "EXTEND-WRITE=" ST
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "AT-END" END-READ
           DISPLAY "CHECK=" ST " " F-REC
           READ F AT END DISPLAY "AT-END" END-READ
           DISPLAY "CHECK=" ST " " F-REC
           READ F AT END DISPLAY "AT-END" END-READ
           DISPLAY "CHECK=" ST
           CLOSE F
           OPEN I-O F
           MOVE "DDDD" TO F-REC
           WRITE F-REC
           DISPLAY "UNREACHED"
           STOP RUN.
      *>--- test
      *> id: g85_f20_03-notopen-use-85
      *> rules: [1985-GR-VII.4.7.4-1]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.7.4 GR1: "must be open in the output or extend
      *> mode at the time of the execution of this statement"
      *> §1985:VII.1.3.5: "The execution of a WRITE statement is
      *> attempted on a file not open in the output"
      *> A WRITE needs the file open in the output or extend mode: it
      *> succeeds in both (00) and a WRITE to a file not open ends
      *> 48.
      *> Sibling of the withdrawn g85_f20_03 (kb/Work PB6880, PB6883,
      *> PB6888): the critical I-O status is displayed inside a USE
      *> procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2003N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g85f2003un.dat"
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
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "AAAA" TO F-REC
           WRITE F-REC
           DISPLAY "OUTPUT-WRITE=" ST
           CLOSE F
           OPEN EXTEND F
           MOVE "BBBB" TO F-REC
           WRITE F-REC
           DISPLAY "EXTEND-WRITE=" ST
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "AT-END" END-READ
           DISPLAY "CHECK=" ST " " F-REC
           READ F AT END DISPLAY "AT-END" END-READ
           DISPLAY "CHECK=" ST " " F-REC
           READ F AT END DISPLAY "AT-END" END-READ
           DISPLAY "CHECK=" ST
           CLOSE F
           MOVE "XXXX" TO F-REC
           WRITE F-REC
           DISPLAY "UNREACHED"
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VII_4_7_4-10
      *> rules: [1985-GR-VII.4.7.4-10]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VII.4.7.4 GR10 (THE WRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRTFAIL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISK1
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       ERR-PAR.
           DISPLAY "USE PROCEDURE " FS.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PAR.
           OPEN OUTPUT F1.
           MOVE "RECORD 1" TO R1.
           WRITE R1.
           DISPLAY "WRITE 1 " FS.
           CLOSE F1.
           OPEN INPUT F1.
           DISPLAY "OPEN INPUT " FS.
           MOVE "RECORD 2" TO R1.
           WRITE R1.
           DISPLAY "USE PROCEDURE NOT EXECUTED".
           STOP RUN.
      *>--- test
      *> id: g85_bf21_02
      *> rules: [1985-GR-VII.4.7.4-12, 1985-GR-VII.4.7.4-13]
      *> accept: [85]
      *>---
      *> §1985:VII.4.7.4 GR12 - the successor relationship is set by
      *> the order of the WRITEs that create the file (DELTA, ALPHA,
      *> CHARLIE: not collating order), a REWRITE in place does not
      *> change it, and only records added at the end extend it: the
      *> "A" lines. A file that reorders on WRITE or moves a rewritten
      *> record fails.
      *> §1985:VII.4.7.4 GR13 - in extend mode WRITE adds records at the
      *> end as though in output mode, the first one (BRAVO) being the
      *> successor of the last record (CHARLIE): "A 4"; on an existing
      *> file with no records the extend WRITE gives the file its first
      *> record: the "B" lines. Overwriting from the start, or losing
      *> the old records, changes the "A" lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2102.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-A ASSIGN TO "BF2102A.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SEQ-B ASSIGN TO "BF2102B.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-A.
       01  A-REC                PIC X(8).
       FD  SEQ-B.
       01  B-REC                PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-CNT               PIC 9 VALUE 0.
       01  WS-EOF               PIC X VALUE "N".
       01  WS-CNT-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-A.
           MOVE "DELTA" TO A-REC.
           WRITE A-REC.
           MOVE "ALPHA" TO A-REC.
           WRITE A-REC.
           MOVE "CHARLIE" TO A-REC.
           WRITE A-REC.
           CLOSE SEQ-A.
           OPEN I-O SEQ-A.
           READ SEQ-A AT END DISPLAY "UNEXPECTED END 1".
           READ SEQ-A AT END DISPLAY "UNEXPECTED END 2".
           MOVE "ALPHA-RW" TO A-REC.
           REWRITE A-REC.
           CLOSE SEQ-A.
           OPEN EXTEND SEQ-A.
           MOVE "BRAVO" TO A-REC.
           WRITE A-REC.
           MOVE "ECHO" TO A-REC.
           WRITE A-REC.
           CLOSE SEQ-A.
           OPEN INPUT SEQ-A.
           MOVE 0 TO WS-CNT.
           MOVE "N" TO WS-EOF.
           PERFORM READ-A UNTIL WS-EOF = "Y".
           CLOSE SEQ-A.
           OPEN OUTPUT SEQ-B.
           CLOSE SEQ-B.
           OPEN EXTEND SEQ-B.
           MOVE "ONLY" TO B-REC.
           WRITE B-REC.
           CLOSE SEQ-B.
           OPEN INPUT SEQ-B.
           MOVE 0 TO WS-CNT.
           MOVE "N" TO WS-EOF.
           PERFORM READ-B UNTIL WS-EOF = "Y".
           CLOSE SEQ-B.
           EXIT PROGRAM.
       READ-A.
           READ SEQ-A
               AT END
                   MOVE "Y" TO WS-EOF
                   MOVE WS-CNT TO WS-CNT-E
                   DISPLAY "A END AFTER " WS-CNT-E
               NOT AT END
                   ADD 1 TO WS-CNT
                   MOVE WS-CNT TO WS-CNT-E
                   DISPLAY "A " WS-CNT-E " [" A-REC "]"
           END-READ.
       READ-B.
           READ SEQ-B
               AT END
                   MOVE "Y" TO WS-EOF
                   MOVE WS-CNT TO WS-CNT-E
                   DISPLAY "B END AFTER " WS-CNT-E
               NOT AT END
                   ADD 1 TO WS-CNT
                   MOVE WS-CNT TO WS-CNT-E
                   DISPLAY "B " WS-CNT-E " [" B-REC "]"
           END-READ.
       END PROGRAM G85BF2102.
      *>--- test
      *> id: pb5984_line_delimited_advancing_one_record_per_write_85
      *> rules: [1985-GR-VII.4.7.4-12, 1985-GR-VII.4.7.4-16, 1985-GR-VII.2.6.3-2, 1985-GR-VII.2.8.4-1]
      *> accept: [85]
      *>---
      *> kb/Work PB5984 - a WRITE with an ADVANCING phrase to a file
      *> whose records the line delimiter frames (RECORD DELIMITER IS
      *> LINE-SEQUENTIAL) releases one record and nothing else at
      *> COBOL-85: the file reads back as exactly the records written.
      *> The rules, checked with cite.py:
      *> - §1985:VII.4.7.4 GR12: "The successor relationship of a
      *>   sequential file is established by the order of execution of
      *>   WRITE statements when the file is created."
      *> - §1985:VII.2.6.3 GR2: "a record is identified by a
      *>   predecessor-successor relationship established when the
      *>   record is placed into the file".
      *> - §1985:VII.4.7.4 GR16: the ADVANCING phrase allows "control of
      *>   the vertical positioning of each line on a representation of
      *>   a printed page", and no phrase acts as AFTER ADVANCING 1
      *>   LINE; it releases no record.
      *> - §1985:VII.2.8.4 GR1: the delimiter method "will not be
      *>   reflected in the record area or the record size used within
      *>   the program", so no blank line, form feed or carriage return
      *>   reaches a record. The positioning has no image on this
      *>   medium (docs/conformance/7/DOC-A.1-150.md).
      *> Three passes write three records each: AFTER 1, AFTER 2 and no
      *> phrase; BEFORE 1, BEFORE 2, BEFORE 1; AFTER 0, AFTER PAGE,
      *> BEFORE PAGE (a fourth, BEFORE 0). EXPECTED: every WRITE 00,
      *> and each pass reads back its records alone, in WRITE order,
      *> each 00 with its own size, then the count (3, 3 and 4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5984A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5984A.DAT"
               ORGANIZATION IS SEQUENTIAL
               RECORD DELIMITER IS LINE-SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
               DEPENDING ON RL.
       01  R           PIC X(20).
       WORKING-STORAGE SECTION.
       01  FS          PIC XX.
       01  RL          PIC 99.
       01  N           PIC 9.
       01  EOFF        PIC X.
       01  RL-E PIC Z9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "ALPHA" TO R. MOVE 5 TO RL.
           WRITE R AFTER ADVANCING 1 LINE.
           DISPLAY "W " FS.
           MOVE "BRAVO" TO R. MOVE 5 TO RL.
           WRITE R AFTER ADVANCING 2 LINES.
           DISPLAY "W " FS.
           MOVE "CHARLIE" TO R. MOVE 7 TO RL.
           WRITE R.
           DISPLAY "W " FS.
           CLOSE F.
           PERFORM READ-BACK.
           OPEN OUTPUT F.
           MOVE "DELTA" TO R. MOVE 5 TO RL.
           WRITE R BEFORE ADVANCING 1 LINE.
           DISPLAY "W " FS.
           MOVE "ECHO" TO R. MOVE 4 TO RL.
           WRITE R BEFORE ADVANCING 2 LINES.
           DISPLAY "W " FS.
           MOVE "FOXTROT" TO R. MOVE 7 TO RL.
           WRITE R BEFORE ADVANCING 1 LINE.
           DISPLAY "W " FS.
           CLOSE F.
           PERFORM READ-BACK.
           OPEN OUTPUT F.
           MOVE "GOLF" TO R. MOVE 4 TO RL.
           WRITE R AFTER ADVANCING 0 LINES.
           DISPLAY "W " FS.
           MOVE "HOTEL" TO R. MOVE 5 TO RL.
           WRITE R AFTER ADVANCING PAGE.
           DISPLAY "W " FS.
           MOVE "INDIA" TO R. MOVE 5 TO RL.
           WRITE R BEFORE ADVANCING PAGE.
           DISPLAY "W " FS.
           MOVE "JULIET" TO R. MOVE 6 TO RL.
           WRITE R BEFORE ADVANCING 0 LINES.
           DISPLAY "W " FS.
           CLOSE F.
           PERFORM READ-BACK.
           EXIT PROGRAM.
       READ-BACK.
           MOVE 0 TO N.
           MOVE "N" TO EOFF.
           OPEN INPUT F.
           PERFORM UNTIL EOFF = "Y"
               MOVE SPACES TO R
               READ F AT END MOVE "Y" TO EOFF
               NOT AT END
                   ADD 1 TO N
                   MOVE RL TO RL-E
                   DISPLAY FS " " RL-E " [" R "]"
               END-READ
           END-PERFORM.
           CLOSE F.
           MOVE N TO N-E
           DISPLAY "N " N-E.
       END PROGRAM P5984A.
