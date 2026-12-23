      *>--- conformance-case
      *> id: 2014-FMT-14_9_36_1-legal
      *> rules: [2014-FMT-14.9.36.1, 2014-FMT-14.9.23.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.36.1; §2014:14.9.23.1 (SORT statement). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r38 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:14.9.36.1 and 14.9.23.1 - in COLLATING SEQUENCE the
      *> words COLLATING, FOR and IS are not underlined: optional,
      *> omitted here before ALPHANUMERIC. REV-A orders C, B, A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV-A IS "C" "B" "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FMTSEQ1.TMP".
           SELECT F2 ASSIGN TO "FMTSEQ2.TMP".
           SELECT F3 ASSIGN TO "FMTSEQ3.TMP".
           SELECT SF ASSIGN TO "FMTSEQS.TMP".
           SELECT MF ASSIGN TO "FMTSEQM.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X.
       FD F2.
       01 R2 PIC X.
       FD F3.
       01 R3 PIC X.
       SD SF.
       01 SREC PIC X.
       SD MF.
       01 MREC PIC X.
       WORKING-STORAGE SECTION.
       01 T.
           02 E PIC X OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ACB" TO T
           SORT E ASCENDING KEY E SEQUENCE ALPHANUMERIC REV-A
           DISPLAY "TABLE " T
           OPEN OUTPUT F1 F2
           MOVE "C" TO R1
           WRITE R1
           MOVE "A" TO R1
           WRITE R1
           MOVE "B" TO R2
           WRITE R2
           CLOSE F1 F2
           SORT SF ASCENDING KEY SREC SEQUENCE ALPHANUMERIC REV-A
               USING F2 F1 GIVING F3
           PERFORM SHOW
           MERGE MF ASCENDING KEY MREC SEQUENCE ALPHANUMERIC REV-A
               USING F1 F2 GIVING F3
           PERFORM SHOW
           STOP RUN.
       SHOW.
           OPEN INPUT F3
           PERFORM 3 TIMES
               READ F3 AT END DISPLAY "EOF"
                   NOT AT END DISPLAY "REC " R3
               END-READ
           END-PERFORM
           CLOSE F3.
