      *>--- conformance-case
      *> id: standard_and_locale_based_comparison
      *> rules: [2002-GR-8.8.4.1.1.6-p2, 2002-GR-8.8.4.1.1.8-p2,
      *>    2002-GR-8.8.4.1.1.8.2-p2,
      *>    2002-GR-8.8.4.1.1.8.1-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1.6 p2 and §2002:8.8.4.1.1.8 p2: "Locale-
      *> based comparison is used when the ... program collating
      *> sequence in effect is locale based; otherwise, standard
      *> comparison is used", for alphanumeric and for national
      *> operands.
      *> CMPLOC has LOCALE for both sequences. Whatever the locale
      *> is, two zero-length operands are equal
      *> (§2002:8.8.4.1.1.6.2, §2002:8.8.4.1.1.8.2 p2), and
      *> trailing spaces are truncated, so AB and AB with three
      *> spaces are equal.
      *> CMPSTD, called by it, has STANDARD-1 and UCS-4. The same
      *> two are equal, and here the shorter operand is extended
      *> with spaces (§2002:8.8.4.1.1.6.1 rule 2,
      *> §2002:8.8.4.1.1.8.1 rule 2): a zero-length operand equals
      *> three spaces, and A is less than B.
      *> Fails if a zero-length operand is not equal to another, or
      *> if the comparison of CMPSTD is the locale-based one, in
      *> which nothing extends the zero-length operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMPLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS LSEQ NLSEQ.
       SPECIAL-NAMES.
           ALPHABET LSEQ IS LOCALE
           ALPHABET NLSEQ FOR NATIONAL IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C1 PIC 9 VALUE 0.
       01  C2 PIC 9 VALUE 0.
       01  A1.
           05  A1-T PIC X OCCURS 0 TO 5 DEPENDING ON C1.
       01  A2.
           05  A2-T PIC X OCCURS 0 TO 5 DEPENDING ON C2.
       01  A-SP PIC X(3) VALUE SPACES.
       01  A-LONG PIC X(5) VALUE "AB".
       01  A-SHORT PIC X(2) VALUE "AB".
       01  N1 GROUP-USAGE NATIONAL.
           05  N1-T PIC N OCCURS 0 TO 5 DEPENDING ON C1.
       01  N2 GROUP-USAGE NATIONAL.
           05  N2-T PIC N OCCURS 0 TO 5 DEPENDING ON C2.
       01  N-SP PIC N(3) VALUE SPACES.
       01  N-LONG PIC N(5) VALUE N"AB".
       01  N-SHORT PIC N(2) VALUE N"AB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A1 = A2
               DISPLAY "LOCALE EMPTY = EMPTY"
           ELSE
               DISPLAY "WRONG: LOCALE EMPTY = EMPTY"
           END-IF
           IF A-LONG = A-SHORT
               DISPLAY "LOCALE TRAILING SPACES"
           ELSE
               DISPLAY "WRONG: LOCALE TRAILING SPACES"
           END-IF
           IF N1 = N2
               DISPLAY "LOCALE NATIONAL EMPTY = EMPTY"
           ELSE
               DISPLAY "WRONG: LOCALE NATIONAL EMPTY = EMPTY"
           END-IF
           IF N-LONG = N-SHORT
               DISPLAY "LOCALE NATIONAL TRAILING SPACES"
           ELSE
               DISPLAY "WRONG: LOCALE NATIONAL TRAILING SPACES"
           END-IF
           CALL "CMPSTD"
           STOP RUN.
       END PROGRAM CMPLOC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMPSTD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ UCS.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET UCS FOR NATIONAL IS UCS-4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C1 PIC 9 VALUE 0.
       01  C2 PIC 9 VALUE 0.
       01  A1.
           05  A1-T PIC X OCCURS 0 TO 5 DEPENDING ON C1.
       01  A2.
           05  A2-T PIC X OCCURS 0 TO 5 DEPENDING ON C2.
       01  A-SP PIC X(3) VALUE SPACES.
       01  A-LONG PIC X(5) VALUE "AB".
       01  A-SHORT PIC X(2) VALUE "AB".
       01  N1 GROUP-USAGE NATIONAL.
           05  N1-T PIC N OCCURS 0 TO 5 DEPENDING ON C1.
       01  N2 GROUP-USAGE NATIONAL.
           05  N2-T PIC N OCCURS 0 TO 5 DEPENDING ON C2.
       01  N-SP PIC N(3) VALUE SPACES.
       01  N-LONG PIC N(5) VALUE N"AB".
       01  N-SHORT PIC N(2) VALUE N"AB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A1 = A2
               DISPLAY "STANDARD EMPTY = EMPTY"
           ELSE
               DISPLAY "WRONG: STANDARD EMPTY = EMPTY"
           END-IF
           IF A-LONG = A-SHORT
               DISPLAY "STANDARD TRAILING SPACES"
           ELSE
               DISPLAY "WRONG: STANDARD TRAILING SPACES"
           END-IF
           IF N1 = N2
               DISPLAY "STANDARD NATIONAL EMPTY = EMPTY"
           ELSE
               DISPLAY "WRONG: STANDARD NATIONAL EMPTY = EMPTY"
           END-IF
           IF N-LONG = N-SHORT
               DISPLAY "STANDARD NATIONAL TRAILING SPACES"
           ELSE
               DISPLAY "WRONG: STANDARD NATIONAL TRAILING SPACES"
           END-IF
           IF A1 = A-SP
               DISPLAY "STANDARD EMPTY = SPACES"
           ELSE
               DISPLAY "WRONG: STANDARD EMPTY = SPACES"
           END-IF
           IF N1 = N-SP
               DISPLAY "STANDARD NATIONAL EMPTY = SPACES"
           ELSE
               DISPLAY "WRONG: STANDARD NATIONAL EMPTY = SPACES"
           END-IF
           IF A-SHORT < "B" AND N-SHORT < N"B"
               DISPLAY "STANDARD AB < B"
           ELSE
               DISPLAY "WRONG: STANDARD AB < B"
           END-IF
           EXIT PROGRAM.
       END PROGRAM CMPSTD.
