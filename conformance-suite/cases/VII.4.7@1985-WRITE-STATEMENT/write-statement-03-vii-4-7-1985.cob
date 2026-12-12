      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VII_4_7_4-18
      *> rules: [1985-GR-VII.4.7.4-18]
      *> accept: [85]
      *>---
      *> §1985:VII.4.7.4 GR18 (THE WRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85C6.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-FILE ASSIGN TO "w85c6-f.prt"
               ORGANIZATION IS SEQUENTIAL.
           SELECT N-FILE ASSIGN TO "w85c6-n.prt"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS N-STATUS.
           SELECT X-FILE ASSIGN TO "w85c6-x.prt"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F-FILE LINAGE IS 5 LINES WITH FOOTING AT 4.
       01  F-REC PIC X(4).
       FD  N-FILE LINAGE IS 5 LINES WITH FOOTING AT 4.
       01  N-REC PIC X(4).
       FD  X-FILE LINAGE IS 5 LINES.
       01  X-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  N-STATUS PIC XX VALUE "??".
       01  USE-COUNT PIC 9 VALUE ZERO.
       01  WS-N PIC 9 VALUE ZERO.
       01  WS-LC PIC 99.
       01  WS-LC-E PIC Z9.
       01  USE-COUNT-E PIC X.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       N-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON N-FILE.
       N-ERR-1.
           ADD 1 TO USE-COUNT.
           DISPLAY "USE PROCEDURE STATUS " N-STATUS.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-MAIN.
           OPEN OUTPUT F-FILE.
           MOVE LINAGE-COUNTER OF F-FILE TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "F OPEN                    LC " WS-LC-E.
           PERFORM P-F-AFTER-1 7 TIMES.
           PERFORM P-F-BEFORE-2 2 TIMES.
           CLOSE F-FILE.
           MOVE ZERO TO WS-N.
           OPEN OUTPUT N-FILE.
           PERFORM P-N 6 TIMES.
           CLOSE N-FILE.
           MOVE USE-COUNT TO USE-COUNT-E
           DISPLAY "N USE PROCEDURE RAN " USE-COUNT-E " TIMES".
           MOVE ZERO TO WS-N.
           OPEN OUTPUT X-FILE.
           PERFORM P-X 6 TIMES.
           CLOSE X-FILE.
           EXIT PROGRAM.
       P-F-AFTER-1.
           ADD 1 TO WS-N.
           MOVE "FFFF" TO F-REC.
           WRITE F-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE
                   MOVE LINAGE-COUNTER OF F-FILE TO WS-LC
                   MOVE WS-N TO WS-N-E
                   MOVE WS-LC TO WS-LC-E
                   DISPLAY "F WRITE " WS-N-E " END-OF-PAGE     LC "
                       WS-LC-E
               NOT AT END-OF-PAGE
                   MOVE LINAGE-COUNTER OF F-FILE TO WS-LC
                   MOVE WS-N TO WS-N-E
                   MOVE WS-LC TO WS-LC-E
                   DISPLAY "F WRITE " WS-N-E " NOT END-OF-PAGE LC "
                       WS-LC-E
           END-WRITE.
       P-F-BEFORE-2.
           ADD 1 TO WS-N.
           MOVE "GGGG" TO F-REC.
           WRITE F-REC BEFORE ADVANCING 2 LINES
               AT END-OF-PAGE
                   MOVE LINAGE-COUNTER OF F-FILE TO WS-LC
                   MOVE WS-N TO WS-N-E
                   MOVE WS-LC TO WS-LC-E
                   DISPLAY "F WRITE " WS-N-E " END-OF-PAGE     LC "
                       WS-LC-E
               NOT AT END-OF-PAGE
                   MOVE LINAGE-COUNTER OF F-FILE TO WS-LC
                   MOVE WS-N TO WS-N-E
                   MOVE WS-LC TO WS-LC-E
                   DISPLAY "F WRITE " WS-N-E " NOT END-OF-PAGE LC "
                       WS-LC-E
           END-WRITE.
       P-N.
           ADD 1 TO WS-N.
           MOVE "NNNN" TO N-REC.
           WRITE N-REC AFTER ADVANCING 1 LINE.
           MOVE LINAGE-COUNTER OF N-FILE TO WS-LC.
           MOVE WS-N TO WS-N-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "N WRITE " WS-N-E " STATUS " N-STATUS " LC " WS-LC-E.
       P-X.
           ADD 1 TO WS-N.
           MOVE "XXXX" TO X-REC.
           WRITE X-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE
                   MOVE LINAGE-COUNTER OF X-FILE TO WS-LC
                   MOVE WS-N TO WS-N-E
                   MOVE WS-LC TO WS-LC-E
                   DISPLAY "X WRITE " WS-N-E " END-OF-PAGE     LC "
                       WS-LC-E
               NOT AT END-OF-PAGE
                   MOVE LINAGE-COUNTER OF X-FILE TO WS-LC
                   MOVE WS-N TO WS-N-E
                   MOVE WS-LC TO WS-LC-E
                   DISPLAY "X WRITE " WS-N-E " NOT END-OF-PAGE LC "
                       WS-LC-E
           END-WRITE.
       END PROGRAM W85C6.
      *>--- test
      *> id: w85_l1c37_write_same_record_area
      *> rules: [1985-GR-VII.4.7.4-2, 1985-GR-VIII.4.9.4-2]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   l1c37_write_same_record_area, whose rows are the later
      *>   editions' successors of the 1985 rows named in `rules`.
      *>   §1985:VII.4.7.4 GR2 "The logical record released by the
      *>     successful execution of the WRITE statement is no"
      *>   §1985:VIII.4.9.4 GR2 "The logical record released by
      *>     the successful execution of the WRITE statement is
      *>     no"
      *> ISO §2023:14.9.51.4 GR4 + GR9 — after WRITE the record stays
      *>   available through a SAME RECORD AREA peer, and the FROM
      *>   operand is untouched
      *> GR4: "The logical record released by the successful execution
      *>   of the WRITE statement is no longer available in the record
      *>   area unless the file-name associated with record-name-1 is
      *>   specified in a SAME RECORD AREA clause. The logical record is
      *>   also available as a record of other files referenced in the
      *>   same SAME RECORD AREA clause as the associated output file,
      *>   as well as the file associated with record-name-1."
      *>   cite.py --check 14.9.51.4 "The logical record is also
      *>   available as a record of other files referenced in the same
      *>   SAME RECORD AREA clause as the associated output file, as
      *>   well as the file associated with record-name-1"
      *>   -> OK  §2023:14.9.51.4 GR4  (General rules)
      *> GR9: "After the successful execution of a WRITE statement, the
      *>   information in the area referenced by identifier-1 is
      *>   available, provided that identifier-1 is not one or part of
      *>   one of the record descriptions subordinate to the
      *>   file-description ..."
      *>   cite.py --check 14.9.51.4 "the information in the area
      *>   referenced by identifier-1 is available, provided that
      *>   identifier-1 is not one or part of one of the record
      *>   descriptions subordinate to the file-description"
      *>   -> OK  §2023:14.9.51.4 GR9  (General rules)
      *> DERIVATION. F1 and F2 share one record area (SAME RECORD AREA
      *> FOR F1 F2), both open OUTPUT.
      *>   WRITE R1 FROM WS-SRC ("ABCDEFGH"): GR5 a) moves it to R1,
      *>   the record is released; WS-SRC is a working-storage item, so
      *>   GR9 keeps it available              -> "SRC ABCDEFGH"
      *>   GR4: the released record remains available as R1 (the file
      *>   of record-name-1)                    -> "R1 ABCDEFGH"
      *>   and as F2's record R2, split 4|4     -> "R2 ABCD|EFGH"
      *>   A second WRITE R1 FROM WS-XY ("XY"): GR5 a) pads to
      *>   "XY      "; the peer shows it too     -> "R2 XY  |    "
      *>   (an identifier: FROM literal-1 is a COBOL-2002 addition,
      *>   refused at 85 - kb/Work PB2650)
      *> The "no longer available" half of GR4 (a file WITHOUT the
      *> clause) leaves the area's content undefined and is not pinned.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C37F85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "L1C37F1.DAT".
           SELECT F2 ASSIGN TO "L1C37F2.DAT".
       I-O-CONTROL.
           SAME RECORD AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1.
           05 R1-X PIC X(8).
       FD F2.
       01 R2.
           05 R2-A PIC X(4).
           05 R2-B PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-SRC PIC X(8) VALUE "ABCDEFGH".
       01 WS-XY  PIC X(2) VALUE "XY".
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT F1 F2
           WRITE R1 FROM WS-SRC
           DISPLAY "SRC " WS-SRC
           DISPLAY "R1 " R1-X
           DISPLAY "R2 " R2-A "|" R2-B
           WRITE R1 FROM WS-XY
           DISPLAY "R2 " R2-A "|" R2-B
           CLOSE F1 F2
           EXIT PROGRAM.
       END PROGRAM L1C37F85.
      *>--- test
      *> id: 1985-GR-VII_4_7_4-3
      *> rules: [1985-GR-VII.4.7.4-3]
      *> accept: [85]
      *>---
      *> §1985:VII.4.7.4 GR3 (THE WRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRFROM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISKFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  REC1 PIC 9(5).
       WORKING-STORAGE SECTION.
       01  SRC1 PIC 9(3) VALUE 42.
       01  SRC2 PIC 9(7) VALUE 1234567.
       01  REC1-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           WRITE REC1 FROM SRC1.
           WRITE REC1 FROM SRC2.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 AT END DISPLAY "EOF".
           MOVE REC1 TO REC1-E
           DISPLAY REC1-E.
           READ F1 AT END DISPLAY "EOF".
           MOVE REC1 TO REC1-E
           DISPLAY REC1-E.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM WRFROM.
