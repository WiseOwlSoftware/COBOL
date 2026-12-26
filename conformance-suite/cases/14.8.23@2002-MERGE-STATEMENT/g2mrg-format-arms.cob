      *>--- conformance-case
      *> id: g2mrg-format-arms
      *> rules: [2002-FMT-14.8.23.1, 2002-SR-14.8.23.2-4,
      *>    2002-FMT-14.8.32.1, 2014-FMT-14.9.32.1, 2014-FMT-14.9.23.1,
      *>    FMT-14.9.24.2, 2014-GR-14.9.23.3-12, GR-14.9.24.4-12,
      *>    2002-GR-14.8.23.3-12, 2014-SR-14.9.23.2-4, SR-14.9.24.3-4,
      *>    2014-GR-14.9.32.3-3, 2002-GR-14.6.1-p1, 2014-GR-14.7.1-p1, GR-14.7.2-p1,
      *>    2002-GR-14.8.32.3-3, GR-14.9.34.4-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.23.1: the MERGE format's phrases: ASCENDING and
      *> DESCENDING, the words ON and KEY optional, COLLATING
      *> SEQUENCE IS alphabet-name-1 alone, FOR ALPHANUMERIC and FOR
      *> NATIONAL in either order or one alone, USING of two files,
      *> GIVING of several files, an OUTPUT PROCEDURE of one
      *> procedure-name or a THROUGH or THRU range. §2002:14.8.32.1:
      *> the RETURN format's phrases: RECORD optional, INTO, AT END,
      *> NOT AT END and END-RETURN,
      *> with the word AT (OP-C) and without it (OP-A). §2002:14.8.23.2 SR4 b) and e): a
      *> key is qualified (M1), and the keys are described in the
      *> first of the two records of the file. The program collating
      *> sequence orders C before B before A, so the order of a merge
      *> shows whether its own phrase decided: §2002:14.8.23.3 GR5:
      *> "First, the collating sequence established by the COLLATING
      *> SEQUENCE phrase, if specified, in this MERGE statement",
      *> then "the collating sequences established as the program
      *> collating sequences". Under STANDARD-1 (M1 to M3) A, B and C
      *> ascend in that order. M4 names a national alphabet alone and
      *> has a numeric key, which no collating sequence orders. M1
      *> orders the key letter upward and then the digit downward,
      *> and gives both files the one result.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MRGFM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "C" "B" "A"
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET ALN FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ1 ASSIGN TO "g2mrgfm1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SQ2 ASSIGN TO "g2mrgfm2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SQ3 ASSIGN TO "g2mrgfm3.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SQ4 ASSIGN TO "g2mrgfm4.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SW ASSIGN TO "g2mrgfm.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD SQ1.
       01 SQ1-R PIC X(4).
       FD SQ2.
       01 SQ2-R PIC X(4).
       FD SQ3.
       01 SQ3-R PIC X(4).
       FD SQ4.
       01 SQ4-R PIC X(4).
       SD SW.
       01 SW-R.
          05 SW-K1 PIC X.
          05 SW-K2 PIC 9.
          05 SW-D  PIC XX.
       01 SW-R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 W   PIC X(4).
       01 EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       M-0.
           OPEN OUTPUT SQ1 SQ2
           WRITE SQ1-R FROM "A9x1"
           WRITE SQ1-R FROM "A1x1"
           WRITE SQ1-R FROM "C5x1"
           WRITE SQ2-R FROM "A5y2"
           WRITE SQ2-R FROM "B7y2"
           WRITE SQ2-R FROM "C8y2"
           CLOSE SQ1 SQ2
           DISPLAY "M1"
           MERGE SW ON ASCENDING KEY SW-K1 OF SW-R DESCENDING SW-K2
               COLLATING SEQUENCE IS ISO-SEQ
               USING SQ1 SQ2
               GIVING SQ3 SQ4
           PERFORM SHOW-3
           DISPLAY "M1 SECOND FILE"
           PERFORM SHOW-4
           OPEN OUTPUT SQ1 SQ2
           WRITE SQ1-R FROM "C1c5"
           WRITE SQ1-R FROM "A1a5"
           WRITE SQ2-R FROM "B1b6"
           CLOSE SQ1 SQ2
           DISPLAY "M2"
           MERGE SW ON DESCENDING KEY SW-K1 SW-K2
               COLLATING SEQUENCE FOR ALPHANUMERIC IS ISO-SEQ
               USING SQ1 SQ2
               OUTPUT PROCEDURE IS OP-A THROUGH OP-B
           OPEN OUTPUT SQ1 SQ2
           WRITE SQ1-R FROM "A1a5"
           WRITE SQ1-R FROM "C1c5"
           WRITE SQ2-R FROM "B1b6"
           CLOSE SQ1 SQ2
           DISPLAY "M3"
           MERGE SW ON ASCENDING KEY SW-K1
               COLLATING SEQUENCE FOR NATIONAL IS ALN
                                  FOR ALPHANUMERIC IS ISO-SEQ
               USING SQ1 SQ2
               OUTPUT PROCEDURE IS OP-C THRU OP-D
           OPEN OUTPUT SQ1 SQ2
           WRITE SQ1-R FROM "A3a5"
           WRITE SQ1-R FROM "C1c5"
           WRITE SQ2-R FROM "B2b6"
           CLOSE SQ1 SQ2
           DISPLAY "M4"
           MERGE SW ON DESCENDING KEY SW-K2
               COLLATING SEQUENCE FOR NATIONAL IS ALN
               USING SQ1 SQ2
               OUTPUT PROCEDURE IS OP-A
           STOP RUN.
       SHOW-3.
           MOVE "N" TO EOF
           OPEN INPUT SQ3
           PERFORM UNTIL EOF = "Y"
               READ SQ3 AT END MOVE "Y" TO EOF
                   NOT AT END DISPLAY "  " SQ3-R
               END-READ
           END-PERFORM
           CLOSE SQ3.
       SHOW-4.
           MOVE "N" TO EOF
           OPEN INPUT SQ4
           PERFORM UNTIL EOF = "Y"
               READ SQ4 AT END MOVE "Y" TO EOF
                   NOT AT END DISPLAY "  " SQ4-R
               END-READ
           END-PERFORM
           CLOSE SQ4.
       OP-A.
           MOVE "N" TO EOF
           PERFORM UNTIL EOF = "Y"
               RETURN SW RECORD INTO W
                   END MOVE "Y" TO EOF
                   NOT END DISPLAY "  " W
               END-RETURN
           END-PERFORM.
       OP-B.
           DISPLAY "  OP-B".
       OP-C.
           RETURN SW AT END GO TO OP-D.
           DISPLAY "  " SW-R
           GO TO OP-C.
       OP-D.
           DISPLAY "  OP-D".
