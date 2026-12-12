      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VII_4_5_4-1-use-85
      *> rules: [1985-GR-VII.4.5.4-1]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.5.4 GR1: "must be open in the I-O mode at the
      *> time of execution of this statement"
      *> §1985:VII.1.3.5: "The execution of a REWRITE statement is
      *> attempted on a file not open in the I-O mode"
      *> REWRITE needs the file open in the I-O mode: it succeeds
      *> there (00) and, after the READ of the same file in the input
      *> mode, ends 49.
      *> Sibling of the withdrawn 1985-GR-VII_4_5_4-1 (kb/Work
      *> PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTESTU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO DISK1
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           LABEL RECORDS ARE STANDARD.
       01  F-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       F-ERR-P.
           DISPLAY "USE " WS-STAT.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "AAAAA" TO F-REC.
           WRITE F-REC.
           CLOSE F.
           OPEN I-O F.
           READ F
               AT END DISPLAY "EOF"
           END-READ.
           MOVE "BBBBB" TO F-REC.
           REWRITE F-REC.
           DISPLAY WS-STAT.
           CLOSE F.
           OPEN INPUT F.
           READ F
               AT END DISPLAY "EOF"
           END-READ.
           DISPLAY F-REC.
           REWRITE F-REC.
           EXIT PROGRAM.
       END PROGRAM RWTESTU.
      *>--- test
      *> id: g85_f20_02
      *> rules: [1985-GR-VII.4.5.4-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VII.4.5.4 GR1 - a sequential REWRITE executes only on a
      *> mass storage file open in the I-O mode: "must be a mass
      *> storage file and must be open in the I-O mode at the time of
      *> execution of this statement." The file is a disk file (mass
      *> storage). In the I-O mode the REWRITE after a successful READ
      *> succeeds, §1985:VII.1.3.5 "The input-output statement is
      *> successfully executed and no further information is
      *> available" = 00, and the read-back in the input mode shows
      *> NEW1 in place of REC1 with REC2 untouched. In the input mode,
      *> straight after a successful READ (so status 43's "not a
      *> successfully executed READ" does not also apply), the REWRITE
      *> gets "The execution of a REWRITE statement is attempted on a
      *> file not open in the I-O mode" = 49. A compiler that refused
      *> the I-O REWRITE, did not replace the record, or let the
      *> input-mode REWRITE through fails a line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g85f2002.dat"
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
           OPEN OUTPUT F
           MOVE "REC1" TO F-REC
           WRITE F-REC
           MOVE "REC2" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN I-O F
           READ F AT END DISPLAY "IO-AT-END" END-READ
           DISPLAY "IO-READ=" ST " " F-REC
           MOVE "NEW1" TO F-REC
           REWRITE F-REC
           DISPLAY "IO-REWRITE=" ST
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "IN-AT-END" END-READ
           DISPLAY "INPUT-READ=" ST " " F-REC
           READ F AT END DISPLAY "IN-AT-END" END-READ
           DISPLAY "INPUT-READ=" ST " " F-REC
           MOVE "BAD2" TO F-REC
           REWRITE F-REC
           DISPLAY "INPUT-REWRITE=" ST
           CLOSE F
           EXIT PROGRAM.
       END PROGRAM G85F2002.
      *>--- test
      *> id: g85_f20_02-use-85
      *> rules: [1985-GR-VII.4.5.4-1]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.5.4 GR1: "must be open in the I-O mode at the
      *> time of execution of this statement"
      *> §1985:VII.1.3.5: "The execution of a REWRITE statement is
      *> attempted on a file not open in the I-O mode"
      *> REWRITE in the I-O mode replaces the record just read (00)
      *> and the new record is read back; a REWRITE of a file open in
      *> the input mode ends 49.
      *> Sibling of the withdrawn g85_f20_02 (kb/Work PB6880, PB6883,
      *> PB6888): the critical I-O status is displayed inside a USE
      *> procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2002U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g85f2002u.dat"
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
           OPEN I-O F
           READ F AT END DISPLAY "IO-AT-END" END-READ
           DISPLAY "IO-READ=" ST " " F-REC
           MOVE "NEW1" TO F-REC
           REWRITE F-REC
           DISPLAY "IO-REWRITE=" ST
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "IN-AT-END" END-READ
           DISPLAY "INPUT-READ=" ST " " F-REC
           READ F AT END DISPLAY "IN-AT-END" END-READ
           DISPLAY "INPUT-READ=" ST " " F-REC
           MOVE "BAD2" TO F-REC
           REWRITE F-REC
           DISPLAY "UNREACHED"
           EXIT PROGRAM.
       END PROGRAM G85F2002U.
      *>--- test
      *> id: pb5915_line_delimited_rewrite_medium_85
      *> rules: [1985-GR-VII.4.5.4-10, 1985-GR-VII.2.8.4-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB5915 - the two refusals of the COBOL-85 REWRITE of a
      *> file whose records the line delimiter frames (RECORD DELIMITER
      *> IS LINE-SEQUENTIAL) beyond GR10's character positions, and
      *> their order. Both are the determination of Annex A.1 item 150
      *> (docs/conformance/7/DOC-A.1-150.md); cite.py-checked rules:
      *> - §1985:VII.4.5.4 GR10: "the execution of the REWRITE statement
      *>   is unsuccessful, the updating operation does not take place".
      *> - §1985:VII.1.3.5: 44, "the record is not the same size as the
      *>   record being replaced"; a 9x "must not duplicate any
      *>   condition specified by the I-O status values 00 through 49".
      *> A record whose character positions equal the line's but whose
      *> characters take another number of bytes on the medium (U+00E9
      *> is two UTF-8 bytes, Annex A.1 item 115) cannot replace the
      *> line in place: '44', larger or smaller. A record holding the
      *> line delimiter is outside the line character set: '71' at
      *> 2023, reported at 85 as its implementor-defined 9x, '99'. The
      *> size check comes first, so a record that both changes the byte
      *> size and holds a delimiter is '44'. Every refusal leaves the
      *> file unchanged. The file holds ALPHA, BRAVO, CHARL+U+00E9 and
      *> DELTA; the read-back shows U+00E9 as "?". EXPECTED: WRITE 00,
      *> then 44 99 44 44, then the four records unchanged, size 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5915B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5915B.DAT"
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
       01  N           PIC 9 VALUE 0.
       01  EOFF        PIC X VALUE "N".
       01  BE          PIC 999 BINARY VALUE 233.
       01  BEX REDEFINES BE.
           05 FILLER   PIC X.
           05 HE       PIC X.
       01  BL          PIC 999 BINARY VALUE 10.
       01  BLX REDEFINES BL.
           05 FILLER   PIC X.
           05 HL       PIC X.
       01  N-E PIC X.
       01  RL-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "ALPHA" TO R. MOVE 5 TO RL. WRITE R.
           MOVE "BRAVO" TO R. MOVE 5 TO RL. WRITE R.
           MOVE "CHARL" TO R. MOVE HE TO R(5:1). MOVE 5 TO RL.
           WRITE R.
           DISPLAY "WRITE-WIDE " FS.
           MOVE "DELTA" TO R. MOVE 5 TO RL. WRITE R.
           CLOSE F.
           OPEN I-O F.
           READ F AT END DISPLAY "EOF" END-READ.
           MOVE "ALPH" TO R. MOVE HE TO R(5:1). MOVE 5 TO RL.
           REWRITE R.
           DISPLAY "SAME-CHARS-MORE-BYTES " FS.
           READ F AT END DISPLAY "EOF" END-READ.
           MOVE "BRA" TO R. MOVE HL TO R(4:1). MOVE "O" TO R(5:1).
           MOVE 5 TO RL.
           REWRITE R.
           DISPLAY "LF-IN-RECORD " FS.
           READ F AT END DISPLAY "EOF" END-READ.
           MOVE "CHARL" TO R. MOVE 5 TO RL.
           REWRITE R.
           DISPLAY "SAME-CHARS-FEWER-BYTES " FS.
           READ F AT END DISPLAY "EOF" END-READ.
           MOVE "DELT" TO R. MOVE HE TO R(5:1). MOVE HL TO R(3:1).
           MOVE 5 TO RL.
           REWRITE R.
           DISPLAY "MORE-BYTES-AND-LF " FS.
           CLOSE F.
           OPEN INPUT F.
           PERFORM UNTIL EOFF = "Y"
               MOVE SPACES TO R
               READ F AT END MOVE "Y" TO EOFF
               NOT AT END
                   ADD 1 TO N
                   IF R(5:1) = HE
                       MOVE "?" TO R(5:1)
                   END-IF
                   MOVE N TO N-E
                   MOVE RL TO RL-E
                   DISPLAY N-E " " FS " " RL-E " [" R(1:5) "]"
               END-READ
           END-PERFORM.
           CLOSE F.
           EXIT PROGRAM.
       END PROGRAM P5915B.
      *>--- test
      *> id: pb5915_line_delimited_rewrite_size_85
      *> rules: [1985-GR-VII.4.5.4-10, 1985-GR-VII.2.8.4-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB5915 - the REWRITE of a file whose records the line
      *> delimiter frames (RECORD DELIMITER IS LINE-SEQUENTIAL) is the
      *> sequential REWRITE at COBOL-85: equal size or '44', the file
      *> unchanged. The rules, checked with cite.py:
      *> - §1985:VII.4.5.4 GR10: "If the number of character positions
      *>   specified in the record referenced by record-name-1 is not
      *>   equal to the number of character positions in the record
      *>   being replaced, the execution of the REWRITE statement is
      *>   unsuccessful, the updating operation does not take place".
      *> - §1985:VII.1.3.5: I-O status 44, "the record is not the same
      *>   size as the record being replaced".
      *> - §1985:VII.2.8.4 GR1: the delimiter method "will not be
      *>   reflected in the record area or the record size used within
      *>   the program", so no line sequential rule (2023's GR17 c)
      *>   pads a shorter record and succeeds) reaches this file.
      *> The file holds ALPHA (5), BRAVO (5), FIFTEENCHARSXYZ (15) and
      *> DELTA (5). Through F (1 TO 20): a 3-character REWRITE of ALPHA
      *> is 44, a 7-character one of BRAVO is 44, a 15-character one of
      *> the third record is 00 and replaces it. Through G (1 TO 10),
      *> whose third READ truncates the 15-character line (04,
      *> §1985:VII.4.4.4 GR13), a 10-character REWRITE is 44: the record
      *> being replaced has 15 character positions. EXPECTED: the four
      *> statuses 44 44 00 44, then ALPHA, BRAVO, the replacement and
      *> DELTA read back with 00 and their sizes 5, 5, 15, 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5915A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5915A.DAT"
               ORGANIZATION IS SEQUENTIAL
               RECORD DELIMITER IS LINE-SEQUENTIAL
               FILE STATUS IS FS.
           SELECT G ASSIGN TO "P5915A.DAT"
               ORGANIZATION IS SEQUENTIAL
               RECORD DELIMITER IS LINE-SEQUENTIAL
               FILE STATUS IS GS.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
               DEPENDING ON RL.
       01  R           PIC X(20).
       FD  G
           RECORD IS VARYING IN SIZE FROM 1 TO 10 CHARACTERS
               DEPENDING ON GL.
       01  GR          PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS          PIC XX.
       01  GS          PIC XX.
       01  RL          PIC 99.
       01  GL          PIC 99.
       01  EOFF        PIC X VALUE "N".
       01  GL-E PIC Z9.
       01  RL-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "ALPHA" TO R. MOVE 5 TO RL. WRITE R.
           MOVE "BRAVO" TO R. MOVE 5 TO RL. WRITE R.
           MOVE "FIFTEENCHARSXYZ" TO R. MOVE 15 TO RL. WRITE R.
           MOVE "DELTA" TO R. MOVE 5 TO RL. WRITE R.
           CLOSE F.
           OPEN I-O F.
           READ F AT END
           DISPLAY "EOF" END-READ.
           MOVE "XYZ" TO R. MOVE 3 TO RL.
           REWRITE R.
           DISPLAY "SHORTER " FS.
           READ F AT END
           DISPLAY "EOF" END-READ.
           MOVE "LONGERX" TO R. MOVE 7 TO RL.
           REWRITE R.
           DISPLAY "LONGER " FS.
           READ F AT END
           DISPLAY "EOF" END-READ.
           MOVE "SAMESIZEREPLACE" TO R. MOVE 15 TO RL.
           REWRITE R.
           DISPLAY "EQUAL " FS.
           CLOSE F.
           OPEN I-O G.
           READ G AT END
           DISPLAY "EOF" END-READ.
           READ G AT END
           DISPLAY "EOF" END-READ.
           READ G AT END
           DISPLAY "EOF" END-READ.
           MOVE GL TO GL-E
           DISPLAY "TRUNCATED READ " GS " " GL-E.
           MOVE "TENCHARSOK" TO GR. MOVE 10 TO GL.
           REWRITE GR.
           DISPLAY "AFTER TRUNCATION " GS.
           CLOSE G.
           OPEN INPUT F.
           PERFORM UNTIL EOFF = "Y"
               MOVE SPACES TO R
               READ F AT END MOVE "Y" TO EOFF
               NOT AT END
               MOVE RL TO RL-E
               DISPLAY FS " " RL-E " [" R "]"
               END-READ
           END-PERFORM.
           CLOSE F.
           EXIT PROGRAM.
       END PROGRAM P5915A.
      *>--- test
      *> id: g85_f22_02
      *> rules: [1985-GR-VII.4.5.4-2]
      *> accept: [85]
      *>---
      *> §1985:VII.4.5.4 GR2 - after a successful READ, REWRITE
      *> logically replaces the record that READ accessed: the
      *> second READ reaches record 2, so record 2 (and only it)
      *> is replaced; records 1 and 3 keep their content. A leg
      *> fails if the wrong record is replaced, or REWRITE is not
      *> successful (status 00) after a successful READ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2202.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "G85F2202.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           LABEL RECORDS ARE STANDARD.
       01  R PIC X(6).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "REC1-A" TO R.
           WRITE R.
           MOVE "REC2-A" TO R.
           WRITE R.
           MOVE "REC3-A" TO R.
           WRITE R.
           CLOSE F.
           OPEN I-O F.
           READ F AT END DISPLAY "EOF".
           READ F AT END DISPLAY "EOF".
           DISPLAY "READ " R.
           MOVE "REC2-X" TO R.
           REWRITE R.
           DISPLAY "REWRITE STATUS " FS.
           CLOSE F.
           OPEN INPUT F.
       P2.
           READ F AT END GO TO P3.
           DISPLAY R.
           GO TO P2.
       P3.
           CLOSE F.
           EXIT PROGRAM.
       END PROGRAM G85F2202.
      *>--- test
      *> id: g85_bf07_06
      *> rules: [1985-GR-VII.4.5.4-3, 1985-GR-VII.4.5.4-5]
      *> accept: [85]
      *>---
      *> §1985:VII.4.5.4 GR3 - "The logical record released by a
      *> successful execution of the REWRITE statement is no longer
      *> available in the record area unless the file-name associated
      *> with record-name-1 is specified in a SAME RECORD AREA clause.
      *> The logical record is also available to the program as a
      *> record of other files referenced in the same SAME RECORD AREA
      *> clause as the associated I-O file, as well as the file
      *> associated with record-name-1."
      *> §1985:VII.4.5.4 GR5 - "After the execution of the REWRITE
      *> statement is complete, the information in the area referenced
      *> by identifier-1 is available, even though the information in
      *> the area referenced by record-name-1 is not available except
      *> as specified by the SAME RECORD AREA clause."
      *> SQ-A (sequential, mass storage, open I-O) and SQ-B share a
      *> SAME RECORD AREA. SQ-A holds OLDVAL01; READ it, then
      *> REWRITE A-REC FROM WS-NEW (NEWVAL01): by GR4 that is
      *> MOVE WS-NEW TO A-REC and the REWRITE.
      *> ST  - the REWRITE succeeds: status 00.
      *> RWA - A-REC still holds NEWVAL01 (GR3, first sentence).
      *> RWB - SQ-B's record (two 4-character fields) holds NEWV/AL01,
      *>   the released record as a record of the other file (GR3).
      *> FRM - WS-NEW still holds NEWVAL01 (GR5).
      *> FIL - SQ-A read back holds NEWVAL01 (the record was replaced).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0706.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ-A ASSIGN TO "BF0706A"
               FILE STATUS IS ST-A.
           SELECT SQ-B ASSIGN TO "BF0706B".
       I-O-CONTROL.
           SAME RECORD AREA FOR SQ-A SQ-B.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ-A.
       01  A-REC PIC X(8).
       FD  SQ-B.
       01  B-REC.
           05  B-1 PIC X(4).
           05  B-2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST-A PIC XX.
       01  WS-NEW PIC X(8) VALUE "NEWVAL01".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SQ-A.
           MOVE "OLDVAL01" TO A-REC.
           WRITE A-REC.
           CLOSE SQ-A.
           OPEN I-O SQ-A.
           OPEN OUTPUT SQ-B.
           READ SQ-A AT END DISPLAY "EOF".
           REWRITE A-REC FROM WS-NEW.
           DISPLAY "ST=" ST-A.
           DISPLAY "RWA=" A-REC.
           DISPLAY "RWB=" B-1 "/" B-2.
           DISPLAY "FRM=" WS-NEW.
           CLOSE SQ-A SQ-B.
           OPEN INPUT SQ-A.
           READ SQ-A AT END DISPLAY "EOF".
           DISPLAY "FIL=" A-REC.
           CLOSE SQ-A.
           EXIT PROGRAM.
       END PROGRAM G85BF0706.
      *>--- test
      *> id: 1985-GR-VII_4_5_4-4
      *> rules: [1985-GR-VII.4.5.4-4]
      *> accept: [85]
      *>---
      *> §1985:VII.4.5.4 GR4 (THE REWRITE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85C3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ-FILE ASSIGN TO "w85c3.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SQ-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ-FILE.
       01  SQ-REC PIC X(8).
       01  SQ-NUM PIC 9(8).
       01  SQ-JUST PIC X(8) JUSTIFIED RIGHT.
       WORKING-STORAGE SECTION.
       01  SQ-STATUS PIC XX VALUE "??".
       01  WS-SHORT PIC X(3) VALUE "ABC".
       01  WS-LONG PIC X(12) VALUE "ABCDEFGHIJKL".
       01  WS-NUM PIC 9(3) VALUE 123.
       01  WS-GROUP.
           05  WS-G1 PIC 99 VALUE 45.
           05  WS-G2 PIC X(2) VALUE "XY".
       01  WS-NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
       P-CREATE.
           OPEN OUTPUT SQ-FILE.
           MOVE "11111111" TO SQ-REC.
           WRITE SQ-REC.
           MOVE "22222222" TO SQ-REC.
           WRITE SQ-REC.
           MOVE "33333333" TO SQ-REC.
           WRITE SQ-REC.
           MOVE "44444444" TO SQ-REC.
           WRITE SQ-REC.
           MOVE "55555555" TO SQ-REC.
           WRITE SQ-REC.
           CLOSE SQ-FILE.
       P-REWRITE.
           OPEN I-O SQ-FILE.
           READ SQ-FILE AT END DISPLAY "UNEXPECTED AT END".
           REWRITE SQ-REC FROM WS-SHORT.
           DISPLAY "REWRITE 1 STATUS " SQ-STATUS " FROM " WS-SHORT.
           READ SQ-FILE AT END DISPLAY "UNEXPECTED AT END".
           REWRITE SQ-REC FROM WS-LONG.
           DISPLAY "REWRITE 2 STATUS " SQ-STATUS " FROM " WS-LONG.
           READ SQ-FILE AT END DISPLAY "UNEXPECTED AT END".
           REWRITE SQ-NUM FROM WS-NUM.
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY "REWRITE 3 STATUS " SQ-STATUS " FROM " WS-NUM-E.
           READ SQ-FILE AT END DISPLAY "UNEXPECTED AT END".
           REWRITE SQ-JUST FROM WS-SHORT.
           DISPLAY "REWRITE 4 STATUS " SQ-STATUS " FROM " WS-SHORT.
           READ SQ-FILE AT END DISPLAY "UNEXPECTED AT END".
           REWRITE SQ-REC FROM WS-GROUP.
           DISPLAY "REWRITE 5 STATUS " SQ-STATUS " FROM " WS-GROUP.
           CLOSE SQ-FILE.
       P-CHECK.
           OPEN INPUT SQ-FILE.
           READ SQ-FILE AT END DISPLAY "UNEXPECTED AT END".
           DISPLAY "RECORD 1 [" SQ-REC "]".
           READ SQ-FILE AT END DISPLAY "UNEXPECTED AT END".
           DISPLAY "RECORD 2 [" SQ-REC "]".
           READ SQ-FILE AT END DISPLAY "UNEXPECTED AT END".
           DISPLAY "RECORD 3 [" SQ-REC "]".
           READ SQ-FILE AT END DISPLAY "UNEXPECTED AT END".
           DISPLAY "RECORD 4 [" SQ-REC "]".
           READ SQ-FILE AT END DISPLAY "UNEXPECTED AT END".
           DISPLAY "RECORD 5 [" SQ-REC "]".
           READ SQ-FILE AT END DISPLAY "AT END " SQ-STATUS.
           CLOSE SQ-FILE.
           EXIT PROGRAM.
       END PROGRAM W85C3.
      *>--- test
      *> id: 1985-GR-VII_4_5_4-5
      *> rules: [1985-GR-VII.4.5.4-5]
      *> accept: [85]
      *>---
      *> §1985:VII.4.5.4 GR5 (THE REWRITE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISKFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-REC PIC X(10) VALUE "NEWVALUE01".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           MOVE "OLDVALUE01" TO F1-REC.
           WRITE F1-REC.
           CLOSE F1.
           OPEN I-O F1.
           READ F1 AT END DISPLAY "EOF".
           REWRITE F1-REC FROM WS-REC.
           DISPLAY WS-REC.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM RWTEST.
      *>--- test
      *> id: w85_l1c25_rewrite_position_unaffected
      *> rules: [1985-GR-VII.4.5.4-6, 1985-GR-VIII.4.6.4-7]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   l1c25_rewrite_position_unaffected, whose rows are the
      *>   later editions' successors of the 1985 rows named in
      *>   `rules`.
      *>   §1985:VII.4.5.4 GR6 "The file position indicator is not
      *>     affected by the execution of a REWRITE statement."
      *>   §1985:VIII.4.6.4 GR7 "The file position indicator is
      *>     not affected by the execution of a REWRITE
      *>     statement."
      *> ISO §2023:14.9.35.4 GR13 — REWRITE leaves the file position
      *> indicator where the preceding READ set it (sequential file;
      *> relative file in sequential and dynamic access).
      *> "The file position indicator in the rewrite file connector is
      *> not affected by the execution of a REWRITE statement."
      *> cite.py: OK  §2023:14.9.35.4 GR13  (General rules)
      *> cite.py: OK  §2023:14.9.35.4 GR5  (General rules) - sequential
      *>   access: the REWRITE replaces the record accessed by the READ
      *> cite.py: OK  §2023:14.9.30.4 GR21  (General rules) - c) "If the file
      *>   position indicator was established by a prior successful
      *>   READ statement, the first existing record in the physical
      *>   file whose relative key number is greater than the file
      *>   position indicator if NEXT is specified or implied" (the
      *>   relative-file and sequential-file lists state it alike);
      *>   f) the READ sets the file position indicator to the
      *>   (relative) record number of the record made available.
      *> So a following READ NEXT delivers the record after the one the
      *> last READ delivered, however the REWRITE was targeted; a
      *> REWRITE that moved the indicator to its own target would skip
      *> or repeat records.
      *> Four records AAAAA..DDDDD in each file.
      *> Derivation (each line):
      *>  SEQ: READ -> AAAAA, READ -> BBBBB (FPI=2); REWRITE 2 -> 00;
      *>       READ -> record 3: "SEQ ST=00 NEXT=CCCCC".
      *>  RSQ: relative, sequential access, same steps:
      *>       "RSQ ST=00 NEXT=CCCCC".
      *>  RDY: relative, dynamic access: READ key 1 (FPI=1); REWRITE
      *>       key 3 by RELATIVE KEY (random form) -> 00; READ NEXT ->
      *>       first record with number > 1 = record 2:
      *>       "RDY ST=00 NEXT=BBBBB". Record 3 now holds "33333".
      *>  Read-back: "SEQ2=22222", "RSQ2=22222", "RDY3=33333".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C25C85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S-FILE ASSIGN TO "L1C25C1.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS S-ST.
           SELECT Q-FILE ASSIGN TO "L1C25C2.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS Q-ST.
           SELECT D-FILE ASSIGN TO "L1C25C3.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS D-KEY
               FILE STATUS IS D-ST.
       DATA DIVISION.
       FILE SECTION.
       FD S-FILE.
       01 S-REC PIC X(5).
       FD Q-FILE.
       01 Q-REC PIC X(5).
       FD D-FILE.
       01 D-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 S-ST  PIC XX.
       01 Q-ST  PIC XX.
       01 D-ST  PIC XX.
       01 D-KEY PIC 9(4).
       01 W-ST  PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT S-FILE Q-FILE D-FILE.
           MOVE "AAAAA" TO S-REC Q-REC D-REC.
           MOVE 1 TO D-KEY.
           WRITE S-REC. WRITE Q-REC INVALID KEY CONTINUE END-WRITE
           . WRITE D-REC
               INVALID KEY CONTINUE END-WRITE
           .
           MOVE "BBBBB" TO S-REC Q-REC D-REC.
           MOVE 2 TO D-KEY.
           WRITE S-REC. WRITE Q-REC INVALID KEY CONTINUE END-WRITE
           . WRITE D-REC
               INVALID KEY CONTINUE END-WRITE
           .
           MOVE "CCCCC" TO S-REC Q-REC D-REC.
           MOVE 3 TO D-KEY.
           WRITE S-REC. WRITE Q-REC INVALID KEY CONTINUE END-WRITE
           . WRITE D-REC
               INVALID KEY CONTINUE END-WRITE
           .
           MOVE "DDDDD" TO S-REC Q-REC D-REC.
           MOVE 4 TO D-KEY.
           WRITE S-REC. WRITE Q-REC INVALID KEY CONTINUE END-WRITE
           . WRITE D-REC
               INVALID KEY CONTINUE END-WRITE
           .
           CLOSE S-FILE Q-FILE D-FILE.
      *> Sequential organization.
           OPEN I-O S-FILE.
           READ S-FILE AT END CONTINUE END-READ
           . READ S-FILE AT END CONTINUE END-READ
           .
           MOVE "22222" TO S-REC.
           REWRITE S-REC.
           MOVE S-ST TO W-ST.
           READ S-FILE AT END CONTINUE END-READ
           .
           DISPLAY "SEQ ST=" W-ST " NEXT=" S-REC.
           CLOSE S-FILE.
      *> Relative organization, sequential access.
           OPEN I-O Q-FILE.
           READ Q-FILE AT END CONTINUE END-READ
           . READ Q-FILE AT END CONTINUE END-READ
           .
           MOVE "22222" TO Q-REC.
           REWRITE Q-REC.
           MOVE Q-ST TO W-ST.
           READ Q-FILE AT END CONTINUE END-READ
           .
           DISPLAY "RSQ ST=" W-ST " NEXT=" Q-REC.
           CLOSE Q-FILE.
      *> Relative organization, dynamic access.
           OPEN I-O D-FILE.
           MOVE 1 TO D-KEY.
           READ D-FILE INVALID KEY CONTINUE END-READ
           .
           MOVE 3 TO D-KEY.
           MOVE "33333" TO D-REC.
           REWRITE D-REC INVALID KEY CONTINUE END-REWRITE
           .
           MOVE D-ST TO W-ST.
           READ D-FILE NEXT RECORD AT END CONTINUE END-READ
           .
           DISPLAY "RDY ST=" W-ST " NEXT=" D-REC.
           CLOSE D-FILE.
      *> Read-back.
           OPEN INPUT S-FILE Q-FILE D-FILE.
           READ S-FILE AT END CONTINUE END-READ
           . READ S-FILE AT END CONTINUE END-READ
           .
           DISPLAY "SEQ2=" S-REC.
           READ Q-FILE AT END CONTINUE END-READ
           . READ Q-FILE AT END CONTINUE END-READ
           .
           DISPLAY "RSQ2=" Q-REC.
           MOVE 3 TO D-KEY.
           READ D-FILE INVALID KEY CONTINUE END-READ
           .
           DISPLAY "RDY3=" D-REC.
           CLOSE S-FILE Q-FILE D-FILE.
           EXIT PROGRAM.
       END PROGRAM L1C25C85.
      *>--- test
      *> id: g85_bf26_01
      *> rules: [1985-GR-VII.4.5.4-7]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VII.4.5.4 GR7 - every execution of a sequential REWRITE
      *> updates the file's I-O status: an unsuccessful one with no
      *> preceding READ sets 43 (§1985:VII.1.3.5, "was not a
      *> successfully executed READ statement"), a successful one
      *> overwrites a planted 99 with 00, and one on a file open INPUT
      *> sets 49 (§1985:VII.1.3.5, "not open in the I-O mode"). A
      *> leg fails if the status is left as it was or set wrongly;
      *> the reread fails if the unsuccessful REWRITE replaced data.
      *> After a critical 4x status WiseOwl COBOL continues with the
      *> next statement (docs/conformance/3.5, kb/Work PB5591).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2601.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ-FILE ASSIGN TO "bf2601.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SQ-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ-FILE.
       01  SQ-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  SQ-STAT PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       SQ-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON SQ-FILE.
       SQ-ERR-1.
           DISPLAY "USE " SQ-STAT.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT SQ-FILE.
           MOVE "AAAAAA" TO SQ-REC.
           WRITE SQ-REC.
           MOVE "BBBBBB" TO SQ-REC.
           WRITE SQ-REC.
           CLOSE SQ-FILE.
           OPEN I-O SQ-FILE.
      *    Leg 1: no READ precedes the REWRITE.
           MOVE "XXXXXX" TO SQ-REC.
           REWRITE SQ-REC.
           DISPLAY "R1 " SQ-STAT.
      *    Leg 2: a successful READ precedes it; 99 is planted.
           READ SQ-FILE.
           MOVE "CCCCCC" TO SQ-REC.
           MOVE "99" TO SQ-STAT.
           REWRITE SQ-REC.
           DISPLAY "R2 " SQ-STAT.
           CLOSE SQ-FILE.
      *    Leg 3: the file is open in the input mode.
           OPEN INPUT SQ-FILE.
           READ SQ-FILE.
           REWRITE SQ-REC.
           DISPLAY "R3 " SQ-STAT.
           CLOSE SQ-FILE.
           OPEN INPUT SQ-FILE.
           READ SQ-FILE.
           DISPLAY "REC1 " SQ-REC.
           READ SQ-FILE.
           DISPLAY "REC2 " SQ-REC.
           CLOSE SQ-FILE.
           EXIT PROGRAM.
       END PROGRAM G85BF2601.
      *>--- test
      *> id: g85_bf26_01-use-85
      *> rules: [1985-GR-VII.4.5.4-7]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.5.4 GR7: "causes the value of the I-O status of
      *> the file-name associated with record-name-1 to be updated"
      *> §1985:VII.4.5.4 GR2: "must have been a successfully executed
      *> READ statement"
      *> REWRITE updates the I-O status: a status set to 99
      *> beforehand reads 00 after a successful REWRITE; a second
      *> REWRITE with no READ between ends 43, set before the USE
      *> procedure runs.
      *> Sibling of the withdrawn g85_bf26_01 (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2601U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ-FILE ASSIGN TO "bf2601u.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SQ-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ-FILE.
       01  SQ-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  SQ-STAT PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       SQ-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SQ-FILE.
       SQ-ERR-1.
           DISPLAY "USE " SQ-STAT.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT SQ-FILE.
           MOVE "AAAAAA" TO SQ-REC.
           WRITE SQ-REC.
           MOVE "BBBBBB" TO SQ-REC.
           WRITE SQ-REC.
           CLOSE SQ-FILE.
           OPEN I-O SQ-FILE.
           READ SQ-FILE.
           MOVE "CCCCCC" TO SQ-REC.
           MOVE "99" TO SQ-STAT.
           REWRITE SQ-REC.
           DISPLAY "R2 " SQ-STAT.
           MOVE "XXXXXX" TO SQ-REC.
           REWRITE SQ-REC.
           DISPLAY "UNREACHED".
           EXIT PROGRAM.
       END PROGRAM G85BF2601U.
