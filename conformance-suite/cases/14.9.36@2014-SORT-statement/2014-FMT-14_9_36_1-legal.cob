      *>--- conformance-case
      *> id: 2014-FMT-14_9_36_1-legal
      *> rules: [2014-FMT-14.9.36.1, 2014-FMT-14.9.23.1,
      *>    2002-FMT-14.8.36.1, FMT-14.9.40.2, 2014-GR-14.9.36.3-15]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.36.1, §2002:14.8.36.1 and §2023:14.9.40.2, the
      *> general formats of the SORT statement, and §2014:14.9.23.1, of
      *> MERGE. COLLATING, FOR
      *> and IS are optional words in COLLATING SEQUENCE FOR
      *> ALPHANUMERIC IS, ON in ON ASCENDING KEY, WITH, IN and ORDER in
      *> WITH DUPLICATES IN ORDER, and IS in INPUT PROCEDURE IS and
      *> OUTPUT PROCEDURE IS: each is left out here.
      *> ISO-SEQ, of the program, orders A, B, C. REV-A orders C, B, A.
      *> The first file SORT leaves out KEY, an optional word, too. It
      *> gives its records to both files named after GIVING, F3 and F4.
      *> The second one has DUPLICATES alone, SEQUENCE ALPHANUMERIC
      *> without FOR and IS, and an INPUT and an OUTPUT PROCEDURE. Its
      *> key is numeric, so that the sequence does not matter: 1, 2.
      *> Fails if a form is refused, if the sequence is not that of the
      *> phrase, or if only the first of the GIVING files is written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET REV-A IS "C" "B" "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FMTSEQ1.TMP".
           SELECT F2 ASSIGN TO "FMTSEQ2.TMP".
           SELECT F3 ASSIGN TO "FMTSEQ3.TMP".
           SELECT F4 ASSIGN TO "FMTSEQ4.TMP".
           SELECT SF ASSIGN TO "FMTSEQS.TMP".
           SELECT NF ASSIGN TO "FMTSEQN.TMP".
           SELECT MF ASSIGN TO "FMTSEQM.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X.
       FD F2.
       01 R2 PIC X.
       FD F3.
       01 R3 PIC X.
       FD F4.
       01 R4 PIC X.
       SD SF.
       01 SREC PIC X.
       SD NF.
       01 NREC PIC 9.
       SD MF.
       01 MREC PIC X.
       WORKING-STORAGE SECTION.
       01 N-E PIC X.
       01 T.
           02 E PIC X OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO E (1)
           MOVE "C" TO E (2)
           MOVE "B" TO E (3)
           SORT E ASCENDING KEY E DUPLICATES SEQUENCE REV-A
           DISPLAY "TABLE " T
           OPEN OUTPUT F1 F2
           MOVE "C" TO R1
           WRITE R1
           MOVE "A" TO R1
           WRITE R1
           MOVE "B" TO R2
           WRITE R2
           CLOSE F1 F2
           SORT SF ASCENDING SREC DUPLICATES
               SEQUENCE REV-A
               USING F2 F1 GIVING F3 F4
           PERFORM SHOW
           PERFORM SHOW-F4
           SORT NF ASCENDING KEY NREC DUPLICATES
               SEQUENCE ALPHANUMERIC REV-A
               INPUT PROCEDURE FEED OUTPUT PROCEDURE DRAIN
           MERGE MF ASCENDING KEY MREC
               COLLATING SEQUENCE REV-A
               USING F1 F2 GIVING F3
           PERFORM SHOW
           STOP RUN.
       SHOW-F4.
           OPEN INPUT F4
           PERFORM 3 TIMES
               READ F4 AT END DISPLAY "EOF"
                   NOT AT END DISPLAY "F4 " R4
               END-READ
           END-PERFORM
           CLOSE F4.
       FEED.
           MOVE 2 TO NREC
           RELEASE NREC
           MOVE 1 TO NREC
           RELEASE NREC.
       DRAIN.
           PERFORM 2 TIMES
               RETURN NF AT END DISPLAY "END"
                   NOT AT END
                       MOVE NREC TO N-E
                       DISPLAY "SORTED " N-E
               END-RETURN
           END-PERFORM.
       SHOW.
           OPEN INPUT F3
           PERFORM 3 TIMES
               READ F3 AT END DISPLAY "EOF"
                   NOT AT END DISPLAY "REC " R3
               END-READ
           END-PERFORM
           CLOSE F3.
