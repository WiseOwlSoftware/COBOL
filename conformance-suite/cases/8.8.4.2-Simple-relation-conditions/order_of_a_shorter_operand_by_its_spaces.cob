      *>--- conformance-case
      *> id: order_of_a_shorter_operand_by_its_spaces
      *> rules: [GR-8.8.4.2.7-2, 2014-GR-8.8.4.1.1.6.1-2,
      *>    2002-GR-8.8.4.1.1.6.1-2, GR-8.8.4.2.10-2,
      *>    2014-GR-8.8.4.1.1.8.1-2, 2002-GR-8.8.4.1.1.8.1-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.7 GR2 and §2023:8.8.4.2.10 GR2 (§2014 and §2002:
      *> 8.8.4.1.1.6.1 GR2 and 8.8.4.1.1.8.1 GR2): of operands of
      *> unequal length "comparison proceeds as though the shorter
      *> operand were extended on the right by sufficient" spaces,
      *> alphanumeric or national.
      *> The longer operand goes on with LOW-VALUE, the character that
      *> has the lowest ordinal position in the program collating
      *> sequence (STANDARD-1, UCS-4), so the space stands above it: the
      *> shorter operand is the greater one, on either side of the
      *> relation.
      *> Fails if the longer operand is the greater one because the
      *> common part is equal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103CMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE
               FOR ALPHANUMERIC IS AL-A
               FOR NATIONAL IS AL-N.
       SPECIAL-NAMES.
           ALPHABET AL-A FOR ALPHANUMERIC IS STANDARD-1
           ALPHABET AL-N FOR NATIONAL IS UCS-4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-S PIC X(2) VALUE "AB".
       01 A-L PIC X(3) VALUE "AB".
       01 N-S PIC N(2) VALUE N"AB".
       01 N-L PIC N(3) VALUE N"AB".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE LOW-VALUE TO A-L (3:1)
           MOVE LOW-VALUE TO N-L (3:1)
           IF A-S > A-L
               DISPLAY "ALPHANUMERIC 1 TRUE"
           ELSE
               DISPLAY "ALPHANUMERIC 1 FALSE"
           END-IF
           IF A-L < A-S
               DISPLAY "ALPHANUMERIC 2 TRUE"
           ELSE
               DISPLAY "ALPHANUMERIC 2 FALSE"
           END-IF
           IF A-S < A-L
               DISPLAY "ALPHANUMERIC 3 TRUE"
           ELSE
               DISPLAY "ALPHANUMERIC 3 FALSE"
           END-IF
           IF A-L > A-S
               DISPLAY "ALPHANUMERIC 4 TRUE"
           ELSE
               DISPLAY "ALPHANUMERIC 4 FALSE"
           END-IF
           IF N-S > N-L
               DISPLAY "NATIONAL 1 TRUE"
           ELSE
               DISPLAY "NATIONAL 1 FALSE"
           END-IF
           IF N-L < N-S
               DISPLAY "NATIONAL 2 TRUE"
           ELSE
               DISPLAY "NATIONAL 2 FALSE"
           END-IF
           IF N-S < N-L
               DISPLAY "NATIONAL 3 TRUE"
           ELSE
               DISPLAY "NATIONAL 3 FALSE"
           END-IF
           IF N-L > N-S
               DISPLAY "NATIONAL 4 TRUE"
           ELSE
               DISPLAY "NATIONAL 4 FALSE"
           END-IF
           STOP RUN.
