      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5924-logical-records-in-blocks-85
      *> rules: [1985-GR-IV.4.3.1.2-p4, 1985-GR-IV.4.3.1-p1, 1985-GR-IV.4.3.1.1-p1, 1985-GR-IV.4.3.1.2-p1, 1985-GR-IV.4.3.1.2-p2, 1985-GR-IV.4.3.1.2-p3]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.4.3.1.2 (cite.py: OK): "control of the accessibility of logical records"
      *> Seven logical records written to a file of three-record blocks
      *> read back whole and in order, the last block partial.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLKREC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT BLK-FILE ASSIGN TO BLKDISK
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  BLK-FILE
           BLOCK CONTAINS 3 RECORDS
           RECORD CONTAINS 4 CHARACTERS
           LABEL RECORDS ARE STANDARD.
       01  BLK-REC.
           05  R-TAG         PIC XXX.
           05  R-NUM         PIC 9.
       WORKING-STORAGE SECTION.
       01  I                 PIC 9 VALUE 0.
       01  EOF               PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT BLK-FILE.
           PERFORM 7 TIMES
               ADD 1 TO I
               MOVE "REC" TO R-TAG
               MOVE I TO R-NUM
               WRITE BLK-REC
           END-PERFORM.
           CLOSE BLK-FILE.
           OPEN INPUT BLK-FILE.
           PERFORM UNTIL EOF = "Y"
               READ BLK-FILE
                   AT END MOVE "Y" TO EOF
                   NOT AT END DISPLAY BLK-REC
               END-READ
           END-PERFORM.
           CLOSE BLK-FILE.
           EXIT PROGRAM.
       END PROGRAM BLKREC.
      *>--- test
      *> id: 1985-GR-IV_4_3_1_2-p5
      *> rules: [1985-GR-IV.4.3.1.2-p5, 1985-GR-IV.4.3.2-p1, 1985-GR-IV.4.3.2-p2, 1985-GR-IV.4.3.2-p3, 1985-SR-IV.4.3.1.3-p1]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.1.2 p5; §1985:IV.4.3.2 p1; §1985:IV.4.3.2 p2;
      *> §1985:IV.4.3.2 p3; §1985:IV.4.3.1.3 p1 (Logical Record
      *> Concept). An output test: the program must translate and run at
      *> 85 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by the PB5453
      *> reader of lineage-reads-1985/s-04.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-GR-IV.4.3.1.2-p5, 1985-SR-IV.4.3.1.3-p1,
      * 1985-GR-IV.4.3.2-p1/p2/p3: working storage is grouped into
      * logical records of data description entries (level-number,
      * data-name if required, independent clauses); subdivisions
      * are further subdivided; elementary items belong to several
      * groups; a record may itself be elementary.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WSREC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC-ELEM          PIC X(3) VALUE "ELM".
       01  REC.
           05  PART-A.
               10  A1        VALUE "1" PIC X.
               10            PIC X VALUE "-".
               10  A2.
                   15  A21   PIC X VALUE "2".
                   15  A22   VALUE 3 PIC 9.
           05  PART-B        PIC XX VALUE "BB".
           05  FILLER        PIC X VALUE "!".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "REC-ELEM=" REC-ELEM.
           DISPLAY "REC=" REC.
           DISPLAY "PART-A=" PART-A.
           DISPLAY "A2=" A2.
           MOVE "XY" TO A2.
           DISPLAY "AFTER A2 MOVE REC=" REC " PART-A=" PART-A.
           IF A21 = "X" DISPLAY "A21 IN A2 PART-A REC OK".
           EXIT PROGRAM.
       END PROGRAM WSREC.
      *>--- test
      *> id: 1985-GR-IV_4_3_1_2-p6
      *> rules: [1985-GR-IV.4.3.1.2-p6]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION ORD) and fixes none: without a
      *> PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD returns "the
      *> ordinal position of argument-1 in the collating sequence for
      *> the program" (§1989:A.2.31.4 RV1). No portable program
      *> observes the expected lines, so the test stays out of the
      *> portable suite and WiseOwl alone runs it.
      *> §1985:IV.4.3.1.2 p6 (Logical Record Concept). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Its
      *> expected outcome rests on the implementor's determination
      *> DOC-A.1-8 (a native ordinal is the code unit plus one) and the
      *> EBCDIC implementor-name's code table, not on the rule alone.
      *> Placed from written and run by the PB5453 rows pass
      *> (w20262131i: review lead R1-2, the written bytes read back
      *> through a second file control entry with no CODE-SET) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-GR-IV.4.3.1.2-p6 (EBCDIC variant): translation on transfer.
      * The record is written through a CODE-SET EBCDIC description and
      * read back twice: through that description (the program's own
      * characters again) and through a second file control entry for
      * the same file with no CODE-SET, whose bytes are the EBCDIC ones:
      * a space is X'40' (ordinal 65), A X'C1' (194), B X'C2' (195),
      * 0 X'F0' (241). EBCDIC is an implementor-name of this
      * implementation and a native ordinal is the code unit plus one
      * (DOC-A.1-8), so these values are WiseOwl's. A compiler that did
      * not translate would show 33, 66, 67 and 49.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODESEB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASC IS EBCDIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CS-FILE ASSIGN TO CSDISK
               ORGANIZATION IS SEQUENTIAL.
           SELECT RAW-FILE ASSIGN TO CSDISK
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  CS-FILE
           LABEL RECORDS ARE STANDARD
           CODE-SET IS ASC.
       01  CS-REC.
           05  R-TXT         PIC X(5) JUSTIFIED RIGHT.
           05  R-NUM         PIC 9(3) BLANK WHEN ZERO.
       FD  RAW-FILE
           LABEL RECORDS ARE STANDARD.
       01  RAW-REC           PIC X(8).
       WORKING-STORAGE SECTION.
       01  N                 PIC 999.
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT CS-FILE.
           MOVE "AB" TO R-TXT.
           MOVE 0 TO R-NUM.
           WRITE CS-REC.
           MOVE "HELLO" TO R-TXT.
           MOVE 42 TO R-NUM.
           WRITE CS-REC.
           CLOSE CS-FILE.
           OPEN INPUT CS-FILE.
           READ CS-FILE AT END DISPLAY "EOF?".
           DISPLAY "[" CS-REC "]".
           READ CS-FILE AT END DISPLAY "EOF?".
           DISPLAY "[" CS-REC "]".
           CLOSE CS-FILE.
           OPEN INPUT RAW-FILE.
           READ RAW-FILE AT END DISPLAY "EOF?".
           COMPUTE N = FUNCTION ORD (RAW-REC (1:1)).
           MOVE N TO N-E
           DISPLAY "SPACE " N-E.
           COMPUTE N = FUNCTION ORD (RAW-REC (4:1)).
           MOVE N TO N-E
           DISPLAY "A " N-E.
           COMPUTE N = FUNCTION ORD (RAW-REC (5:1)).
           MOVE N TO N-E
           DISPLAY "B " N-E.
           READ RAW-FILE AT END DISPLAY "EOF?".
           COMPUTE N = FUNCTION ORD (RAW-REC (6:1)).
           MOVE N TO N-E
           DISPLAY "0 " N-E.
           CLOSE RAW-FILE.
           EXIT PROGRAM.
       END PROGRAM CODESEB.
