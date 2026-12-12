      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VII_4_7_4-4
      *> rules: [1985-GR-VII.4.7.4-4]
      *> accept: [85]
      *>---
      *> §1985:VII.4.7.4 GR4 (THE WRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO DISKFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE
           LABEL RECORDS ARE STANDARD.
       01  OUT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-DATA PIC X(10) VALUE "HELLO-1985".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE.
           WRITE OUT-REC FROM WS-DATA.
           DISPLAY WS-DATA.
           CLOSE OUT-FILE.
           EXIT PROGRAM.
       END PROGRAM WRTEST.
      *>--- test
      *> id: g85_f22_05
      *> rules: [1985-GR-VII.4.7.4-7]
      *> accept: [85]
      *>---
      *> §1985:VII.4.7.4 GR7 - each WRITE releases a logical record
      *> to the operating system: the three records written (in that
      *> order) are what a later OPEN INPUT reads back, then end of
      *> file. A leg fails if a record is lost, altered, duplicated
      *> or reordered.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2205.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "G85F2205.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           LABEL RECORDS ARE STANDARD.
       01  R PIC X(5).
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "ALPHA" TO R.
           WRITE R.
           MOVE "BRAVO" TO R.
           WRITE R.
           MOVE "DELTA" TO R.
           WRITE R.
           CLOSE F.
           OPEN INPUT F.
       P2.
           READ F AT END GO TO P3.
           ADD 1 TO N.
           MOVE N TO N-E
           DISPLAY N-E " " R.
           GO TO P2.
       P3.
           MOVE N TO N-E
           DISPLAY "COUNT " N-E.
           CLOSE F.
           EXIT PROGRAM.
       END PROGRAM G85F2205.
      *>--- test
      *> id: pb1190_varying_advancing_bounds-max-use-85
      *> rules: [1985-GR-VII.4.7.4-8]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.7.4 GR8: "the execution of the WRITE statement
      *> is unsuccessful, the WRITE operation does not take place"
      *> A record whose length is larger than the largest (8) allowed
      *> by RECORD IS VARYING 3 TO 8 is refused 44 by a WRITE, with
      *> or without an ADVANCING phrase; a record of 5 is written
      *> (00).
      *> Sibling of the withdrawn pb1190_varying_advancing_bounds
      *> (kb/Work PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1190VA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VF ASSIGN TO "pb1190umax.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD VF RECORD IS VARYING IN SIZE FROM 3 TO 8 CHARACTERS
             DEPENDING ON VL.
       01 VR PIC X(8).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 VL PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON VF.
       D1-P.
           DISPLAY "USE " FS.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT VF
           MOVE ALL "X" TO VR
           MOVE 5 TO VL
           WRITE VR
           DISPLAY "PLAIN-VL5=" FS
           MOVE 9 TO VL
           WRITE VR AFTER ADVANCING 1 LINE
           DISPLAY "UNREACHED"
           EXIT PROGRAM.
       END PROGRAM PB1190VA.
      *>--- test
      *> id: pb1190_varying_advancing_bounds-min-use-85
      *> rules: [1985-GR-VII.4.7.4-8]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.7.4 GR8: "the execution of the WRITE statement
      *> is unsuccessful, the WRITE operation does not take place"
      *> A record whose length is smaller than the smallest (3)
      *> allowed by RECORD IS VARYING 3 TO 8 is refused 44 by a
      *> WRITE, with or without an ADVANCING phrase; a record of 5 is
      *> written (00).
      *> Sibling of the withdrawn pb1190_varying_advancing_bounds
      *> (kb/Work PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1190VI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VF ASSIGN TO "pb1190umin.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD VF RECORD IS VARYING IN SIZE FROM 3 TO 8 CHARACTERS
             DEPENDING ON VL.
       01 VR PIC X(8).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 VL PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON VF.
       D1-P.
           DISPLAY "USE " FS.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT VF
           MOVE ALL "X" TO VR
           MOVE 5 TO VL
           WRITE VR
           DISPLAY "PLAIN-VL5=" FS
           MOVE 2 TO VL
           WRITE VR BEFORE ADVANCING 1 LINE
           DISPLAY "UNREACHED"
           EXIT PROGRAM.
       END PROGRAM PB1190VI.
      *>--- test
      *> id: 1985-GR-VII_4_7_4-9
      *> rules: [1985-GR-VII.4.7.4-9]
      *> accept: [85]
      *>---
      *> §1985:VII.4.7.4 GR9 (THE WRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRTNEOP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "PRTOUT"
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS 10 LINES.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX VALUE "99".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE.
           MOVE "HELLO" TO PRT-REC.
           WRITE PRT-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "EOP"
               NOT AT END-OF-PAGE DISPLAY "NOT EOP " WS-STAT
           END-WRITE.
           CLOSE PRT-FILE.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM WRTNEOP.
      *>--- test
      *> id: 1985-SR-VII_4_7_3-1
      *> rules: [1985-SR-VII.4.7.3-1]
      *> portable: unverified
      *>---
      *> §1985:VII.4.7.3 SR1 (THE WRITE STATEMENT). A refusal: the rule
      *> forbids line 18 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6827 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRTSR1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO OUTFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE
           LABEL RECORDS ARE STANDARD.
       01  OUT-REC.
           05  OUT-FLD PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-REC PIC X(10) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE.
           WRITE OUT-REC FROM OUT-FLD.
           CLOSE OUT-FILE.
           STOP RUN.
      *>--- test
      *> id: pb5486-write-from-function-cites-1985
      *> rules: [1985-SR-VII.4.7.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5486: 1985 states the FROM function rule.
      *> §1985:VII.4.7.3 SR1 (as amended by X3.23a-1989): "If
      *> identifier-1 is a function-identifier, it must reference an
      *> alphanumeric function." FUNCTION LENGTH is an integer
      *> function, so the WRITE is refused COBOL1914 at 85, citing the
      *> sequential module's rule, not the 2023 SR4 wording.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5486W1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB5486W1.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           WRITE R1 FROM FUNCTION LENGTH("AB").
           CLOSE F1.
           STOP RUN.
      *>--- test
      *> id: pb6854-seq-larger-non-global-record-85
      *> rules: [1985-SR-VII.4.7.3-2]
      *> accept: [85]
      *>---
      *> kb/Work PB6854 (PB6752's witness gap 2) - a contained program WRITEs
      *> the global-name record SREC (8 positions) of a SEQUENTIAL file whose
      *> FD has no GLOBAL clause and has a SECOND, longer 01 that is not
      *> global: BIG, 12 positions, the record that describes the file's
      *> record area. "When the logical records of a file are described with
      *> more than one record description, these records automatically share
      *> the same record area in storage" (§1985:VII.4.4.4 GR6, cite.py
      *> --check OK).
      *> §1985:VII.4.7.3 SR2 asks only that record-name-1 be a logical record
      *> of the file; §1985:X.4.6.4 GR2 lets the contained program reference
      *> it without describing it again, and no 1985 rule asks the FD or every
      *> record of it to be GLOBAL. The WRITE puts the 8 positions of SREC on
      *> the medium and ends 00; a READ back shows them in the shared area,
      *> whose first 8 positions are BIG(1:8). (The 4 positions beyond the
      *> record read are undefined, §1985:VII.4.4.4 GR6, so the display
      *> shows only the 8.)
      *> A compiler that gives the contained program no place for BIG crashes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6854Q.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb6854q.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SST.
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  BIG PIC X(12).
       01  SREC IS GLOBAL PIC X(8).
       WORKING-STORAGE SECTION.
       01  SST PIC XX.
       01  STAGE PIC X(8) IS GLOBAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SF.
           MOVE "ABCDEFGH" TO STAGE.
           MOVE "ZZ" TO SST.
           CALL "PB6854QW".
           DISPLAY "W1 " SST.
           CLOSE SF.
           OPEN INPUT SF.
           READ SF AT END DISPLAY "EOF".
           DISPLAY "[" BIG(1:8) "]".
           CLOSE SF.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6854QW.
       PROCEDURE DIVISION.
       WR-PARA.
           MOVE STAGE TO SREC.
           WRITE SREC.
           EXIT PROGRAM.
       END PROGRAM PB6854QW.
       END PROGRAM PB6854Q.
      *>--- test
      *> id: pb6854-seq-varying-depending-on-85
      *> rules: [1985-SR-VII.4.7.3-2, 1985-GR-VII.3.8.4-10]
      *> accept: [85]
      *>---
      *> kb/Work PB6854 (PB6752's witness gap 2) - a contained program WRITEs
      *> the global-name record of a SEQUENTIAL file whose FD has no GLOBAL
      *> clause and whose RECORD IS VARYING clause names a DEPENDING ON item,
      *> RLEN, that is the container's ordinary item (not global).
      *> §1985:VII.4.7.3 SR2 asks only that record-name-1 be a logical record
      *> of the file; §1985:X.4.6.4 GR2 lets the contained program reference
      *> it. §1985:VII.3.8.4 GR10a: "If data-name-1 is specified, by the
      *> content of the data item referenced by data-name-1" the number of
      *> character positions in the record is determined during a WRITE; the
      *> contained program never names RLEN.
      *> Expected, by the rules: RLEN = 3 and WRITE of "ABCDEFGH" puts "ABC"
      *> on the medium; RLEN = 6 and WRITE of "UVWXYZ12" puts "UVWXYZ". Each
      *> READ back sets RLEN to the size just read (§1985:VII.3.8.4 GR11:
      *> "the contents of the data item referenced by data-name-1 will
      *> indicate the number of character positions in the record just
      *> read"), so the display is "[3 ABC]" and "[6 UVWXYZ]".
      *> The file has no FILE STATUS clause, so RLEN is the only item of its
      *> clauses the contained program's WRITE needs a place for. A compiler
      *> that gives the contained program no place for RLEN crashes; one that ignores it writes 8 bytes and prints "[8 ...]".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6854V.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb6854v.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SF
           RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
           DEPENDING ON RLEN.
       01  SREC IS GLOBAL PIC X(8).
       WORKING-STORAGE SECTION.
       01  RLEN PIC 9.
       01  RSHOW PIC X.
       01  STAGE PIC X(8) IS GLOBAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SF.
           MOVE "ABCDEFGH" TO STAGE.
           MOVE 3 TO RLEN.
           CALL "PB6854VW".
           MOVE "UVWXYZ12" TO STAGE.
           MOVE 6 TO RLEN.
           CALL "PB6854VW".
           CLOSE SF.
           OPEN INPUT SF.
           MOVE 0 TO RLEN.
           READ SF AT END DISPLAY "EOF".
           MOVE RLEN TO RSHOW.
           DISPLAY "[" RSHOW " " SREC(1:RLEN) "]".
           READ SF AT END DISPLAY "EOF".
           MOVE RLEN TO RSHOW.
           DISPLAY "[" RSHOW " " SREC(1:RLEN) "]".
           CLOSE SF.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6854VW.
       PROCEDURE DIVISION.
       WR-PARA.
           MOVE STAGE TO SREC.
           WRITE SREC.
           EXIT PROGRAM.
       END PROGRAM PB6854VW.
       END PROGRAM PB6854V.
      *>--- test
      *> id: pb6854-seq-linage-footing-operands-85
      *> rules: [1985-SR-VII.4.7.3-2, 1985-GR-VII.4.7.4-18]
      *> accept: [85]
      *>---
      *> kb/Work PB6854 (PB6752's witness gap 2) - a contained program WRITEs
      *> the global-name record of a SEQUENTIAL file whose FD has no GLOBAL
      *> clause and whose LINAGE clause names data items, all four of them the
      *> container's ordinary items (not global): LINAGE IS LN LINES, WITH
      *> FOOTING AT FT, LINES AT TOP TP, LINES AT BOTTOM BT. §1985:VII.4.7.3
      *> SR2 asks only that record-name-1 be a logical record of the file;
      *> §1985:X.4.6.4 GR2 lets the contained program reference it, and the
      *> WRITE reads the LINAGE operands without the contained program naming
      *> any of them.
      *> Expected, by the rules, with LN = 4, FT = 3, TP = 1, BT = 1 at OPEN
      *> OUTPUT (§1985:VII.3.7.4 GR6 and GR7a: the values at the OPEN
      *> determine the first page): LINAGE-COUNTER is set to one by the OPEN
      *> (GR9d) and incremented by one by a WRITE with no ADVANCING phrase
      *> (GR9c3). The footing area begins at line 3 (GR3: "specifies the line
      *> number within the page body at which the footing area begins") and
      *> §1985:VII.4.7.4 GR18: an end-of-page condition "occurs when the
      *> execution of such a WRITE statement causes the LINAGE-COUNTER to
      *> equal or exceed the value specified by integer-2 or the data item
      *> referenced by data-name-2". WRITE 1 -> counter 2 (no end-of-page),
      *> WRITE 2 -> 3 (end-of-page), WRITE 3 -> 4 (end-of-page). Each WRITE
      *> is successful (the file has no FILE STATUS clause, so the LINAGE operands
      *> are the only items of its clauses the WRITE needs a place for).
      *> A compiler that gives the contained program no place for
      *> LN, FT, TP or BT crashes; one that ignores FT never reports EOP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6854L.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LF ASSIGN TO "pb6854l.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  LF
           LINAGE IS LN LINES WITH FOOTING AT FT
           LINES AT TOP TP LINES AT BOTTOM BT.
       01  PREC IS GLOBAL PIC X(8).
       WORKING-STORAGE SECTION.
       01  LN PIC 99 VALUE 4.
       01  FT PIC 99 VALUE 3.
       01  TP PIC 99 VALUE 1.
       01  BT PIC 99 VALUE 1.
       01  STAGE PIC X(8) IS GLOBAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LF.
           MOVE "LINE-ONE" TO STAGE.
           CALL "PB6854LW".
           MOVE "LINE-TWO" TO STAGE.
           CALL "PB6854LW".
           MOVE "LINE-THR" TO STAGE.
           CALL "PB6854LW".
           CLOSE LF.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6854LW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       WR-PARA.
           MOVE STAGE TO PREC.
           WRITE PREC
               AT END-OF-PAGE DISPLAY STAGE " EOP"
               NOT AT END-OF-PAGE DISPLAY STAGE " NOT-EOP"
           END-WRITE.
           EXIT PROGRAM.
       END PROGRAM PB6854LW.
       END PROGRAM PB6854L.
      *>--- test
      *> id: pb6752-seq-write-rewrite-status
      *> rules: [1985-SR-VII.4.7.3-2, 1985-SR-VII.4.5.3-2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6752 - a contained program WRITEs and REWRITEs a
      *> record that is a global name (its own GLOBAL clause) of a
      *> SEQUENTIAL file whose FD has no GLOBAL clause and whose
      *> FILE STATUS item is the container's ordinary item.
      *> §1985:VII.4.7.3 SR2: "Record-name-1 is the name of a logical
      *> record in the File Section of the Data Division and may be
      *> qualified." §1985:X.4.6.4 GR2: a contained program "may
      *> reference that name without describing it again"; no 1985
      *> rule asks the FD to be GLOBAL (that rule begins at 2002,
      *> §2023:14.9.51.3 SR21, see the refusal pb6752-seq-status-
      *> refused). The file is the container's, so the status of each
      *> I-O statement is stored in the container's SST.
      *> Expected, by the rules: WRITE of "FIRST" and "SECOND" -> 00;
      *> REWRITE of the record last read ("FIRST") with "CHANGED" -> 00;
      *> a WRITE on a file open INPUT -> 48 (§1985:VII.1.3.5 GRL2.4g: "The
      *> execution of a WRITE statement is attempted on a file not open in
      *> the output or extend mode."); a REWRITE with no READ before it
      *> -> 43 (§1985:VII.1.3.5 GRL2.4c: "the last input-output statement
      *> executed for the associated file prior to the execution of a
      *> REWRITE statement was not a successfully executed READ
      *> statement"). The two failed statements change no record.
      *> Every leg sets SST to "ZZ" before the contained program runs, so
      *> a status that never reaches the container's item shows as "ZZ"
      *> (a leg that follows an OPEN or READ would print "00" either way
      *> otherwise); each leg fails if the compiler crashes (no place for
      *> SST) or leaves SST unset. W3 and R2 end non-zero, so they show
      *> the store of an unsuccessful statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb6752s.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SST.
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  SREC IS GLOBAL PIC X(8).
       WORKING-STORAGE SECTION.
       01  SST PIC XX.
       01  STAGE PIC X(8) IS GLOBAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SF.
           MOVE "FIRST   " TO STAGE.
           MOVE "ZZ" TO SST.
           CALL "PB6752SW".
           DISPLAY "W1 " SST.
           MOVE "SECOND  " TO STAGE.
           MOVE "ZZ" TO SST.
           CALL "PB6752SW".
           DISPLAY "W2 " SST.
           CLOSE SF.
           OPEN I-O SF.
           READ SF AT END DISPLAY "EOF".
           MOVE "ZZ" TO SST.
           CALL "PB6752SR".
           DISPLAY "R1 " SST.
           CLOSE SF.
           OPEN INPUT SF.
           READ SF AT END DISPLAY "EOF".
           DISPLAY "[" SREC "]".
           READ SF AT END DISPLAY "EOF".
           DISPLAY "[" SREC "]".
           CLOSE SF.
           OPEN INPUT SF.
           MOVE "THIRD   " TO STAGE.
           MOVE "ZZ" TO SST.
           CALL "PB6752SW".
           DISPLAY "W3 " SST.
           CLOSE SF.
           OPEN I-O SF.
           MOVE "ZZ" TO SST.
           CALL "PB6752SR".
           DISPLAY "R2 " SST.
           CLOSE SF.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752SW.
       PROCEDURE DIVISION.
       WR-PARA.
           MOVE STAGE TO SREC.
           WRITE SREC.
           EXIT PROGRAM.
       END PROGRAM PB6752SW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752SR.
       PROCEDURE DIVISION.
       RW-PARA.
           MOVE "CHANGED " TO SREC.
           REWRITE SREC.
           EXIT PROGRAM.
       END PROGRAM PB6752SR.
       END PROGRAM PB6752S.
      *>--- test
      *> id: pb6854-seq-indirectly-contained-85
      *> rules: [1985-SR-VII.4.7.3-2, 1985-SR-VII.4.5.3-2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6854 (PB6752's witness gap 2) - the WRITE and the REWRITE
      *> are in a program contained INDIRECTLY in the one that declares the
      *> file: PB6854IN is contained in PB6854MID, which is contained in
      *> PB6854I. The record SREC is a global name (its own GLOBAL clause) of a
      *> SEQUENTIAL file whose FD has no GLOBAL clause, and the FILE STATUS
      *> item SST is the outermost program's ordinary item.
      *> §1985:X.4.6.4 GR2: "A statement in a program contained directly or
      *> indirectly within a program which describes a global name may
      *> reference that name without describing it again." (cite.py --check
      *> OK); §1985:VII.4.7.3 SR2 asks only that record-name-1 be a logical
      *> record of the file. The file is the outermost program's, so each I-O
      *> statement's status is stored in SST.
      *> Expected, by the rules: WRITE of "FIRST" -> 00; a WRITE on the file
      *> opened INPUT -> 48 (§1985:VII.1.3.5 GRL2.4g); REWRITE of the record
      *> last read ("FIRST") with "CHANGED" -> 00. SST is set to "ZZ" before
      *> each call, so a status that never reaches SST shows as "ZZ".
      *> A compiler that gives the indirectly contained program no place for
      *> the record or for SST crashes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6854I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb6854i.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SST.
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  SREC IS GLOBAL PIC X(8).
       WORKING-STORAGE SECTION.
       01  SST PIC XX.
       01  STAGE PIC X(8) IS GLOBAL.
       01  WHICH PIC X IS GLOBAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SF.
           MOVE "FIRST   " TO STAGE.
           MOVE "ZZ" TO SST.
           MOVE "W" TO WHICH.
           CALL "PB6854IM".
           DISPLAY "W1 " SST.
           CLOSE SF.
           OPEN INPUT SF.
           MOVE "ZZ" TO SST.
           MOVE "W" TO WHICH.
           CALL "PB6854IM".
           DISPLAY "W2 " SST.
           CLOSE SF.
           OPEN I-O SF.
           READ SF AT END DISPLAY "EOF".
           MOVE "ZZ" TO SST.
           MOVE "R" TO WHICH.
           CALL "PB6854IM".
           DISPLAY "R1 " SST.
           CLOSE SF.
           OPEN INPUT SF.
           READ SF AT END DISPLAY "EOF".
           DISPLAY "[" SREC "]".
           CLOSE SF.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6854IM.
       PROCEDURE DIVISION.
       MID-PARA.
           CALL "PB6854IN".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6854IN.
       PROCEDURE DIVISION.
       IN-PARA.
           IF WHICH = "W"
               MOVE STAGE TO SREC
               WRITE SREC
           ELSE
               MOVE "CHANGED " TO SREC
               REWRITE SREC
           END-IF.
           EXIT PROGRAM.
       END PROGRAM PB6854IN.
       END PROGRAM PB6854IM.
       END PROGRAM PB6854I.
