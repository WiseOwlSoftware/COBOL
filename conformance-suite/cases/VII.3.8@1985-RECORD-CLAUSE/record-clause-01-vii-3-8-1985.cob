      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VII_3_8_2
      *> rules: [1985-FMT-VII.3.8.2]
      *> accept: [85]
      *>---
      *> §1985:VII.3.8.2 (THE RECORD CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECCL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RECF1".
           SELECT F2 ASSIGN TO "RECF2".
           SELECT F3 ASSIGN TO "RECF3".
           SELECT F4 ASSIGN TO "RECF4".
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD
           RECORD CONTAINS 10 CHARACTERS.
       01  F1-REC PIC X(10).
       FD  F2
           LABEL RECORDS ARE STANDARD
           RECORD IS VARYING IN SIZE FROM 1 TO 10 CHARACTERS
               DEPENDING ON WS-LEN.
       01  F2-REC PIC X(10).
       FD  F3
           LABEL RECORDS ARE STANDARD
           RECORD CONTAINS 4 TO 10 CHARACTERS.
       01  F3-SHORT PIC X(4).
       01  F3-LONG  PIC X(10).
       FD  F4
           LABEL RECORDS ARE STANDARD
           RECORD VARYING.
       01  F4-SHORT PIC X(3).
       01  F4-LONG  PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 99.
       01  WS-BUF PIC X(10).
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           MOVE "FIXEDTEN10" TO F1-REC.
           WRITE F1-REC.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 AT END DISPLAY "EOF1".
           DISPLAY F1-REC.
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "HELLO" TO F2-REC.
           MOVE 5 TO WS-LEN.
           WRITE F2-REC.
           MOVE "ABCDEFGHIJ" TO F2-REC.
           MOVE 10 TO WS-LEN.
           WRITE F2-REC.
           CLOSE F2.
           MOVE 0 TO WS-LEN.
           OPEN INPUT F2.
           READ F2 AT END DISPLAY "EOF2".
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E.
           DISPLAY F2-REC(1:5).
           READ F2 AT END DISPLAY "EOF2".
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E.
           DISPLAY F2-REC.
           CLOSE F2.
           OPEN OUTPUT F3.
           MOVE "WXYZ" TO F3-SHORT.
           WRITE F3-SHORT.
           MOVE "0123456789" TO F3-LONG.
           WRITE F3-LONG.
           CLOSE F3.
           OPEN INPUT F3.
           READ F3 AT END DISPLAY "EOF3".
           DISPLAY F3-SHORT.
           READ F3 AT END DISPLAY "EOF3".
           DISPLAY F3-LONG.
           CLOSE F3.
           OPEN OUTPUT F4.
           MOVE "ABC" TO F4-SHORT.
           WRITE F4-SHORT.
           MOVE "ABCDEFGH" TO F4-LONG.
           WRITE F4-LONG.
           CLOSE F4.
           OPEN INPUT F4.
           MOVE ALL "?" TO WS-BUF.
           READ F4 INTO WS-BUF AT END DISPLAY "EOF4".
           DISPLAY "[" WS-BUF "]".
           MOVE ALL "?" TO WS-BUF.
           READ F4 INTO WS-BUF AT END DISPLAY "EOF4".
           DISPLAY "[" WS-BUF "]".
           CLOSE F4.
           EXIT PROGRAM.
       END PROGRAM RECCL.
      *>--- test
      *> id: pb5196_record_contains_equal_bounds
      *> rules: [1985-FMT-VII.3.8.2]
      *> accept: [85]
      *>---
      *> kb/Work PB5196 - at COBOL-85 Format 3 of the RECORD clause may state one
      *> value twice. §1985:VII.3.8.4 GR14 (cite.py --check OK): "When format 3 of
      *> the RECORD clause is used, integer-4 and integer-5 refer to the minimum
      *> number of characters in the smallest size data record and the maximum
      *> number of characters in the largest size data record, respectively."
      *> §1985:VII.3.8.3 states syntax rules for formats 1 and 2 only (SR3,
      *> "Integer-3 must be greater than integer-2", is format 2's), so nothing
      *> orders integer-4 and integer-5; a file whose one record is five
      *> characters has five for both. The ordering rule is §2002:13.16.41.2 SR8
      *> ("Integer-5 shall be greater than integer-4"), refused from 2002 by
      *> pb5196-record-contains-equal-bounds-2002.
      *> DERIVATION: F1 holds one record of 5 characters, so WRITE stores HELLO
      *> and the read back returns it with status 00; the next READ is at end
      *> (status 10).
      *> Fails if: the clause is refused (COBOL2009), or the read back differs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5196EQ85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5196eq85.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           RECORD CONTAINS 5 TO 5 CHARACTERS.
       01  R1 PIC X(5).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           MOVE "HELLO" TO R1.
           WRITE R1.
           DISPLAY "W " ST.
           CLOSE F1.
           OPEN INPUT F1.
           MOVE SPACES TO R1.
           READ F1 AT END DISPLAY "EOF EARLY" END-READ.
           DISPLAY "R " ST " [" R1 "]".
           READ F1 AT END DISPLAY "AT END " ST END-READ.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM PB5196EQ85.
      *>--- test
      *> id: pb5196-record-varying-zero-minimum-1985
      *> rules: [1985-FMT-VII.3.8.2, SR-13.18.43.3-7]
      *> portable: unverified
      *>---
      *> kb/Work PB5196 - §1985:III.2 (cite.py --check OK): an integer "must be
      *> neither signed nor zero unless explicitly allowed by the rules for that
      *> format". §1985:VII.3.8.3 allows zero for no integer of the RECORD
      *> clause, so RECORD IS VARYING IN SIZE FROM 0 TO 5 CHARACTERS is refused at COBOL-85 (COBOL2386). Zero is
      *> allowed from 2002 (§2002:13.16.41.2 SR6, SR7; golden
      *> pb5196_record_contains_zero_minimum_2002).
      *> Fails if: the program compiles at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5196ZV85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5196zv85.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           RECORD IS VARYING IN SIZE FROM 0 TO 5 CHARACTERS.
       01  R1 PIC X(5).
       WORKING-STORAGE SECTION.
       01  N PIC 9.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: pb5196-record-contains-zero-minimum-1985
      *> rules: [1985-FMT-VII.3.8.2, SR-13.18.43.3-8]
      *> portable: unverified
      *>---
      *> kb/Work PB5196 - §1985:III.2 (cite.py --check OK): an integer "must be
      *> neither signed nor zero unless explicitly allowed by the rules for that
      *> format". §1985:VII.3.8.3 allows zero for no integer of the RECORD
      *> clause, so RECORD CONTAINS 0 TO 5 CHARACTERS is refused at COBOL-85 (COBOL2386). Zero is
      *> allowed from 2002 (§2002:13.16.41.2 SR6, SR7; golden
      *> pb5196_record_contains_zero_minimum_2002).
      *> Fails if: the program compiles at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5196ZM85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5196zm85.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           RECORD CONTAINS 0 TO 5 CHARACTERS.
       01  R1 PIC X(5).
       WORKING-STORAGE SECTION.
       01  N PIC 9.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VII_3_8_4-1
      *> rules: [1985-GR-VII.3.8.4-1]
      *> accept: [85]
      *>---
      *> §1985:VII.3.8.4 GR1 (THE RECORD CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECSZ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISK.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  R1.
           05  R1-A PIC X(5).
           05  R1-B PIC 9(3).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           MOVE "ABCDE" TO R1-A.
           MOVE 123 TO R1-B.
           WRITE R1.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 AT END DISPLAY "EOF".
           DISPLAY R1.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM RECSZ.
      *>--- test
      *> id: 1985-GR-VII_3_8_4-10
      *> rules: [1985-GR-VII.3.8.4-10]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VII.3.8.4 GR10 (THE RECORD CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witnesses-85m drafting pass (a
      *> first draft for a 1985 rule no pass had drafted, its
      *> expectation derived from the rule's text and its citations
      *> checked with cite.py) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECVAR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VF ASSIGN TO "VAR85M.DAT" FILE STATUS IS FS1.
           SELECT CW ASSIGN TO "ODO85M.DAT" FILE STATUS IS FS2.
           SELECT CR ASSIGN TO "ODO85M.DAT" FILE STATUS IS FS3.
       DATA DIVISION.
       FILE SECTION.
       FD  VF
           RECORD IS VARYING IN SIZE FROM 5 TO 20 CHARACTERS
               DEPENDING ON L1.
       01  VR PIC X(20).
       FD  CW
           RECORD IS VARYING IN SIZE FROM 3 TO 12 CHARACTERS.
       01  CWR.
           05  CN PIC 99.
           05  CE PIC X OCCURS 1 TO 10 TIMES DEPENDING ON CN.
       FD  CR
           RECORD IS VARYING IN SIZE FROM 3 TO 12 CHARACTERS
               DEPENDING ON L3.
       01  CRR PIC X(12).
       WORKING-STORAGE SECTION.
       01  L1 PIC 99.
       01  L3 PIC 99.
       01  FS1 PIC XX.
       01  FS2 PIC XX.
       01  FS3 PIC XX.
       01  EOF PIC X VALUE "N".
       01  L3-E PIC Z9.
       01  L1-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       VF-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON VF.
       VF-ERR-PARA.
           DISPLAY "USE " FS1.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT VF.
           MOVE ALL "A" TO VR.
           MOVE 10 TO L1.
           WRITE VR.
           DISPLAY "W1 " FS1.
           MOVE ALL "B" TO VR.
           MOVE 20 TO L1.
           WRITE VR.
           DISPLAY "W2 " FS1.
           CLOSE VF.
           OPEN INPUT VF.
           PERFORM READ-PARA UNTIL EOF = "Y".
           CLOSE VF.
           OPEN OUTPUT CW.
           MOVE 4 TO CN.
           MOVE "W" TO CE (1).
           MOVE "X" TO CE (2).
           MOVE "Y" TO CE (3).
           MOVE "Z" TO CE (4).
           WRITE CWR.
           DISPLAY "C1 " FS2.
           CLOSE CW.
           OPEN INPUT CR.
           READ CR AT END
           DISPLAY "C2 END".
           MOVE L3 TO L3-E
           DISPLAY "C2 " FS3 " " L3-E " " CRR (1:L3).
           CLOSE CR.
           OPEN OUTPUT VF.
           MOVE 3 TO L1.
           WRITE VR.
           EXIT PROGRAM.
       READ-PARA.
           READ VF AT END MOVE "Y" TO EOF.
           IF EOF = "N"
           MOVE L1 TO L1-E
           DISPLAY "R " L1-E " " VR (1:L1).
       END PROGRAM RECVAR.
      *>--- test
      *> id: pb5124_release_outside_record_range_85
      *> rules: [1985-GR-VII.3.8.4-10]
      *> accept: [85]
      *>---
      *> kb/Work PB5124. §1985:VII.3.8.4 GR10 sizes a RELEASE's record
      *>   from data-name-1 (a.), and (Amendment 2) "If the number of
      *>   character positions in the logical record to be written is
      *>   less than integer-2 or greater than integer-3, the output
      *>   statement is unsuccessful and, except during execution of a
      *>   RELEASE statement, the associated I-O status is set". An
      *>   SD's RECORD clause is this clause. An unsuccessful statement
      *>   "does not affect any data referenced by that statement"
      *>   (§1985:III.2, Unsuccessful Execution), and GR9: a RELEASE
      *>   "does not alter the content of the data item referenced by
      *>   data-name-1". So a record outside the range is not
      *>   released (it never reaches RETURN), SLEN keeps its value
      *>   and the record area keeps its content. RELEASE FROM is a
      *>   MOVE and then the RELEASE (§1985:XI.4.2.4 GR3), so the MOVE
      *>   stands. Only data-name-1 can name a size outside the range:
      *>   §1985:VII.3.8.3 SR2 keeps every record description inside
      *>   it, so arms b. and c. cannot leave it.
      *> Legs, and how each fails: 8 (the largest) and 3 (the
      *>   smallest, by FROM) are released; 2 (short), 9 (long), 0
      *>   (zero) and 12 (long, by FROM) are not. Fails if AAA, DDD,
      *>   BBB or FFF is RETURNed (the pre-PB5124 defect), or if a
      *>   DISPLAY shows SLEN or SR changed by a failed RELEASE.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5124RR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "PB5124S1.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  S1
           RECORD IS VARYING IN SIZE FROM 3 TO 8 CHARACTERS
               DEPENDING ON SLEN.
       01  SR.
           05  SK PIC X(3).
           05  FILLER PIC X(5).
       WORKING-STORAGE SECTION.
       01  SLEN PIC 99 VALUE 0.
       01  WREC PIC X(8).
       01  EOF-SW PIC X VALUE "N".
       01  SLEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           SORT S1 ASCENDING KEY SK
               INPUT PROCEDURE IS IN1-SEC
               OUTPUT PROCEDURE IS OUT1-SEC.
           DISPLAY "DONE".
           EXIT PROGRAM.
       IN1-SEC SECTION.
       IN1-PARA.
           MOVE "EEE12345" TO SR.
           MOVE 8 TO SLEN.
           RELEASE SR.
           MOVE "AAA12345" TO SR.
           MOVE 2 TO SLEN.
           RELEASE SR.
           MOVE SLEN TO SLEN-E
           DISPLAY "SHORT " SLEN-E " " SR.
           MOVE "DDD12345" TO SR.
           MOVE 9 TO SLEN.
           RELEASE SR.
           MOVE SLEN TO SLEN-E
           DISPLAY "LONG " SLEN-E " " SR.
           MOVE "BBB12345" TO SR.
           MOVE 0 TO SLEN.
           RELEASE SR.
           MOVE SLEN TO SLEN-E
           DISPLAY "ZERO " SLEN-E " " SR.
           MOVE "CCC99999" TO WREC.
           MOVE 3 TO SLEN.
           RELEASE SR FROM WREC.
           MOVE "FFF77777" TO WREC.
           MOVE 12 TO SLEN.
           RELEASE SR FROM WREC.
           MOVE SLEN TO SLEN-E
           DISPLAY "FROM " SLEN-E " " SR.
       OUT1-SEC SECTION.
       OUT1-PARA.
           PERFORM RET1-PARA UNTIL EOF-SW = "Y".
           GO TO OUT1-EXIT.
       RET1-PARA.
           RETURN S1
               AT END MOVE "Y" TO EOF-SW
           END-RETURN.
           IF EOF-SW = "Y"
               DISPLAY "S1 AT END"
           ELSE
               MOVE SLEN TO SLEN-E
               DISPLAY "RETURN " SLEN-E " " SR (1:SLEN).
       OUT1-EXIT.
           EXIT.
       END PROGRAM PB5124RR.
      *>--- test
      *> id: 1985-GR-VII_3_8_4-12
      *> rules: [1985-GR-VII.3.8.4-12]
      *> accept: [85]
      *>---
      *> §1985:VII.3.8.4 GR12 (THE RECORD CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECINTO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VFILE ASSIGN TO DISK
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  VFILE
           LABEL RECORDS ARE STANDARD
           RECORD IS VARYING IN SIZE FROM 1 TO 10 CHARACTERS
               DEPENDING ON REC-LEN.
       01  VREC                PIC X(10).
       WORKING-STORAGE SECTION.
       01  REC-LEN             PIC 99.
       01  WS-AREA             PIC X(10).
       01  REC-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT VFILE.
           MOVE "ABCDEFGHIJ" TO VREC.
           MOVE 3 TO REC-LEN.
           WRITE VREC.
           CLOSE VFILE.
           MOVE ALL "*" TO WS-AREA.
           MOVE 0 TO REC-LEN.
           OPEN INPUT VFILE.
           READ VFILE INTO WS-AREA
               AT END DISPLAY "EOF".
           CLOSE VFILE.
           DISPLAY "[" WS-AREA "]".
           MOVE REC-LEN TO REC-LEN-E
           DISPLAY "LEN=" REC-LEN-E.
           EXIT PROGRAM.
       END PROGRAM RECINTO.
      *>--- test
      *> id: pb5309-read-into-odo-first-record
      *> rules: [1985-GR-VII.3.8.4-12]
      *> accept: [85]
      *>---
      *> kb/Work PB5309. §1985:VII.3.8.4 GR12: with INTO, "the number of
      *> character positions in the current record that participate as
      *> the sending data items in the implicit MOVE statement is
      *> determined by the following conditions", and for RECORD IS
      *> VARYING ... DEPENDING ON it is the length the data-name holds.
      *> The current record is the record the READ made available in the
      *> record area, so the OCCURS DEPENDING ON item of a record
      *> description (§1985:VI.5.8.4 GR3: "the part of the table area
      *> used in the operation") does not shorten it. FA describes the
      *> table in its FIRST record, FB in its SECOND; the table count is
      *> 2 and the record is 12 characters, so both INTO moves send
      *> ABCDEFGHIJKL (the receiver is right-justified, so the twelve
      *> characters end at its last position).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5309A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "pb5309a.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FB ASSIGN TO "pb5309b.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  FA RECORD IS VARYING IN SIZE FROM 1 TO 15
               DEPENDING ON LEN-A.
       01  RA1.
           05  EA PIC X OCCURS 1 TO 15 DEPENDING ON CNT.
       01  RA2 PIC X(15).
       FD  FB RECORD IS VARYING IN SIZE FROM 1 TO 15
               DEPENDING ON LEN-B.
       01  RB1 PIC X(15).
       01  RB2.
           05  EB PIC X OCCURS 1 TO 15 DEPENDING ON CNT.
       WORKING-STORAGE SECTION.
       01  CNT   PIC 99 VALUE 15.
       01  LEN-A PIC 99.
       01  LEN-B PIC 99.
       01  W PIC X(20) JUSTIFIED RIGHT.
       01  LEN-A-E PIC Z9.
       01  LEN-B-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FA.
           MOVE "ABCDEFGHIJKL" TO RA2.
           MOVE 12 TO LEN-A.
           WRITE RA2.
           CLOSE FA.
           OPEN OUTPUT FB.
           MOVE "ABCDEFGHIJKL" TO RB1.
           MOVE 12 TO LEN-B.
           WRITE RB1.
           CLOSE FB.
           MOVE 2 TO CNT.
           OPEN INPUT FA.
           READ FA INTO W AT END DISPLAY "EOF A".
           MOVE LEN-A TO LEN-A-E
           DISPLAY "A [" W "] " LEN-A-E.
           CLOSE FA.
           OPEN INPUT FB.
           READ FB INTO W AT END DISPLAY "EOF B".
           MOVE LEN-B TO LEN-B-E
           DISPLAY "B [" W "] " LEN-B-E.
           CLOSE FB.
           EXIT PROGRAM.
       END PROGRAM PB5309A.
      *>--- test
      *> id: w85_l1c23_record_format3_variable
      *> rules: [1985-GR-VII.3.8.4-13]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   l1c23_record_format3_variable, whose rows are the later
      *>   editions' successors of the 1985 rows named in `rules`.
      *>   §1985:VII.3.8.4 GR13 "It is implementor defined whether
      *>     format 3 of the RECORD clause produces fixed length"
      *> ISO §2023:13.18.43.4 (items 18 and 17) (DOC-A.1-148) — format 3 record sizes come from each description
      *> GR18: "When format 3 of the RECORD clause is used, integer-4 and integer-5 refer to the minimum
      *>   number of bytes in the smallest size record and the maximum number of bytes in the largest
      *>   size record, respectively. However, in this case, the size of each record is completely
      *>   defined in the record description entry."
      *>   cite.py: OK  §2023:13.18.43.4 GR18  (General rules)
      *> GR17: "It is implementor defined whether format 3 of the RECORD clause produces fixed-length
      *>   records or variable-length records."   cite.py: OK  §2023:13.18.43.4 GR17  (General rules)
      *>   docs/CONFORMANCE.md DOC-A.1-148 documents the choice: VARIABLE-length -- "each WRITE or
      *>   REWRITE writes the record named in the statement at that record's own size, and a READ
      *>   delivers the size that was written -- records are NEVER padded to integer-5".
      *> Observation: F3 (format 3, CONTAINS 5 TO 10) writes R3A (5 bytes) and R3B (10 bytes).  The same
      *> physical file is then read through G3, a format 2 VARYING 5 TO 10 file whose DEPENDING item LG
      *> receives each record's size (§2023:13.18.43.4 GR15: "after the successful execution of a READ or
      *> RETURN statement for the file, the contents of the data item referenced by data-name-1 will
      *> indicate the number of bytes in the record just read"; cite.py: OK  §2023:13.18.43.4 GR15).
      *> EXPECTED OUTPUT, derived:
      *>   WA 00 / WB 00       both WRITEs succeed (5 and 10 lie in 5..10).
      *>   G 00 L= 5 [ABCDE]   GR18: R3A's size is its own description's, 5 bytes; under the
      *>                       documented variable choice it is not padded to integer-5 (a FIXED
      *>                       choice would read back L=10 here).
      *>   G 00 L=10 [FGHIJKLMNO]  R3B's own size, 10 bytes.
      *>   G 10                end of file after exactly two records.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C23P385.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F3 ASSIGN TO "L1C23F3.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS3.
           SELECT G3 ASSIGN TO "L1C23F3.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FSG.
       DATA DIVISION.
       FILE SECTION.
       FD  F3
           RECORD CONTAINS 5 TO 10 CHARACTERS.
       01  R3A PIC X(5).
       01  R3B PIC X(10).
       FD  G3
           RECORD IS VARYING IN SIZE FROM 5 TO 10 CHARACTERS
               DEPENDING ON LG.
       01  RG PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS3 PIC XX.
       01  FSG PIC XX.
       01  LG PIC 99.
       01  LG-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F3
           MOVE "ABCDE" TO R3A
           WRITE R3A
           DISPLAY "WA " FS3
           MOVE "FGHIJKLMNO" TO R3B
           WRITE R3B
           DISPLAY "WB " FS3
           CLOSE F3
           OPEN INPUT G3
           READ G3 AT END CONTINUE END-READ
           MOVE LG TO LG-E
           DISPLAY "G " FSG " L=" LG-E " [" RG (1:LG) "]"
           READ G3 AT END CONTINUE END-READ
           MOVE LG TO LG-E
           DISPLAY "G " FSG " L=" LG-E " [" RG (1:LG) "]"
           READ G3 AT END
               CONTINUE
           END-READ
           DISPLAY "G " FSG
           CLOSE G3
           EXIT PROGRAM.
       END PROGRAM L1C23P385.
      *>--- test
      *> id: 1985-GR-VII_3_8_4-14
      *> rules: [1985-GR-VII.3.8.4-14]
      *> accept: [85]
      *>---
      *> §1985:VII.3.8.4 GR14 (THE RECORD CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECF3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISK1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD
           RECORD CONTAINS 5 TO 12 CHARACTERS.
       01  R-SHORT PIC X(5).
       01  R-LONG.
           05 R-A PIC X(5).
           05 R-B PIC 9(7).
       WORKING-STORAGE SECTION.
       01  W-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           MOVE "ABCDE" TO R-SHORT.
           WRITE R-SHORT.
           MOVE "FGHIJ" TO R-A.
           MOVE 1234567 TO R-B.
           WRITE R-LONG.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 AT END MOVE "Y" TO W-EOF.
           IF W-EOF = "N" DISPLAY R-SHORT ELSE DISPLAY "EOF".
           READ F1 AT END MOVE "Y" TO W-EOF.
           IF W-EOF = "N" DISPLAY R-LONG ELSE DISPLAY "EOF".
           READ F1 AT END MOVE "Y" TO W-EOF.
           IF W-EOF = "Y" DISPLAY "END" ELSE DISPLAY "MORE".
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM RECF3.
      *>--- test
      *> id: 1985-GR-VII_3_8_4-15
      *> rules: [1985-GR-VII.3.8.4-15]
      *> portable: unverified
      *>---
      *> §1985:VII.3.8.4 GR15 (THE RECORD CLAUSE). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2010 there; a compiler that accepts it fails.
      *> Placed from written and run by the witness-drafting pass (a
      *> rule the audit never drafted) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C7SIZE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "C7F1.DAT"
               FILE STATUS IS ST1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           RECORD CONTAINS 10 CHARACTERS.
       01  R1.
           05  R1-N PIC 9.
           05  R1-T PIC X OCCURS 1 TO 10 TIMES DEPENDING ON R1-N.
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX VALUE "XX".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           MOVE 2 TO R1-N.
           MOVE "A" TO R1-T (1).
           MOVE "B" TO R1-T (2).
           WRITE R1.
           DISPLAY "WRITE " ST1.
           CLOSE F1.
           STOP RUN.
