      *>--- conformance-case
      *> id: 2014-SR-14_9_12_2-7-legal
      *> rules: [2014-SR-14.9.12.2-7, 2002-SR-14.8.12.2-7,
      *>    SR-14.9.13.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.12.2 SR7 (§2002:14.8.12.2 SR7, §2023:14.9.13.3
      *> SR7): each kind of selection object with each kind of subject
      *> it may correspond to. Every object equals its subject, holds
      *> it in its range, is true with it, or is ANY, so each line ends
      *> in Y. The ANY lines take an identifier, a literal, an
      *> arithmetic and a boolean expression, a condition and TRUE as
      *> the subject. Fails if a pair is refused or is no match.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRMITTED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 99 VALUE 5.
       01 M PIC 99 VALUE 5.
       01 E PIC 1(4) VALUE B"1000".
       01 A PIC 1(4) VALUE B"1100".
       01 C PIC 1(4) VALUE B"1010".
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE N
               WHEN M
                   DISPLAY "IDENT-I Y"
               WHEN OTHER
                   DISPLAY "IDENT-I N"
           END-EVALUATE
           EVALUATE 5
               WHEN M
                   DISPLAY "IDENT-L Y"
               WHEN OTHER
                   DISPLAY "IDENT-L N"
           END-EVALUATE
           EVALUATE N + 0
               WHEN M
                   DISPLAY "IDENT-A Y"
               WHEN OTHER
                   DISPLAY "IDENT-A N"
           END-EVALUATE
           EVALUATE A B-AND C
               WHEN E
                   DISPLAY "IDENT-B Y"
               WHEN OTHER
                   DISPLAY "IDENT-B N"
           END-EVALUATE
           EVALUATE N
               WHEN 5
                   DISPLAY "LIT-I Y"
               WHEN OTHER
                   DISPLAY "LIT-I N"
           END-EVALUATE
           EVALUATE N + 0
               WHEN 5
                   DISPLAY "LIT-A Y"
               WHEN OTHER
                   DISPLAY "LIT-A N"
           END-EVALUATE
           EVALUATE A B-AND C
               WHEN B"1000"
                   DISPLAY "LIT-B Y"
               WHEN OTHER
                   DISPLAY "LIT-B N"
           END-EVALUATE
           EVALUATE N
               WHEN M + 0
                   DISPLAY "ARITH-I Y"
               WHEN OTHER
                   DISPLAY "ARITH-I N"
           END-EVALUATE
           EVALUATE 5
               WHEN M + 0
                   DISPLAY "ARITH-L Y"
               WHEN OTHER
                   DISPLAY "ARITH-L N"
           END-EVALUATE
           EVALUATE N + 0
               WHEN M + 0
                   DISPLAY "ARITH-A Y"
               WHEN OTHER
                   DISPLAY "ARITH-A N"
           END-EVALUATE
           EVALUATE N
               WHEN 4 THRU 6
                   DISPLAY "RANGE-I Y"
               WHEN OTHER
                   DISPLAY "RANGE-I N"
           END-EVALUATE
           EVALUATE 5
               WHEN 4 THRU 6
                   DISPLAY "RANGE-L Y"
               WHEN OTHER
                   DISPLAY "RANGE-L N"
           END-EVALUATE
           EVALUATE N + 0
               WHEN 4 THRU 6
                   DISPLAY "RANGE-A Y"
               WHEN OTHER
                   DISPLAY "RANGE-A N"
           END-EVALUATE
           EVALUATE N = 5
               WHEN M = 5
                   DISPLAY "COND-C Y"
               WHEN OTHER
                   DISPLAY "COND-C N"
           END-EVALUATE
           EVALUATE TRUE
               WHEN M = 5
                   DISPLAY "COND-T Y"
               WHEN OTHER
                   DISPLAY "COND-T N"
           END-EVALUATE
           EVALUATE N
               WHEN = M
                   DISPLAY "PART-I Y"
               WHEN OTHER
                   DISPLAY "PART-I N"
           END-EVALUATE
           EVALUATE 5
               WHEN = M
                   DISPLAY "PART-L Y"
               WHEN OTHER
                   DISPLAY "PART-L N"
           END-EVALUATE
           EVALUATE N + 0
               WHEN = M
                   DISPLAY "PART-A Y"
               WHEN OTHER
                   DISPLAY "PART-A N"
           END-EVALUATE
           EVALUATE A B-AND C
               WHEN = E
                   DISPLAY "PART-B Y"
               WHEN OTHER
                   DISPLAY "PART-B N"
           END-EVALUATE
           EVALUATE N = 5
               WHEN TRUE
                   DISPLAY "TF-C Y"
               WHEN OTHER
                   DISPLAY "TF-C N"
           END-EVALUATE
           EVALUATE TRUE
               WHEN TRUE
                   DISPLAY "TF-T Y"
               WHEN OTHER
                   DISPLAY "TF-T N"
           END-EVALUATE
           EVALUATE N
               WHEN ANY
                   DISPLAY "ANY-I Y"
               WHEN OTHER
                   DISPLAY "ANY-I N"
           END-EVALUATE
           EVALUATE 5
               WHEN ANY
                   DISPLAY "ANY-L Y"
               WHEN OTHER
                   DISPLAY "ANY-L N"
           END-EVALUATE
           EVALUATE N + 0
               WHEN ANY
                   DISPLAY "ANY-A Y"
               WHEN OTHER
                   DISPLAY "ANY-A N"
           END-EVALUATE
           EVALUATE A B-AND C
               WHEN ANY
                   DISPLAY "ANY-B Y"
               WHEN OTHER
                   DISPLAY "ANY-B N"
           END-EVALUATE
           EVALUATE N = 5
               WHEN ANY
                   DISPLAY "ANY-C Y"
               WHEN OTHER
                   DISPLAY "ANY-C N"
           END-EVALUATE
           EVALUATE TRUE
               WHEN ANY
                   DISPLAY "ANY-T Y"
               WHEN OTHER
                   DISPLAY "ANY-T N"
           END-EVALUATE
           EVALUATE E
               WHEN A B-AND C
                   DISPLAY "BOOL-I Y"
               WHEN OTHER
                   DISPLAY "BOOL-I N"
           END-EVALUATE
           EVALUATE B"1000"
               WHEN A B-AND C
                   DISPLAY "BOOL-L Y"
               WHEN OTHER
                   DISPLAY "BOOL-L N"
           END-EVALUATE
           EVALUATE A B-AND C
               WHEN A B-AND C
                   DISPLAY "BOOL-B Y"
               WHEN OTHER
                   DISPLAY "BOOL-B N"
           END-EVALUATE
           STOP RUN.
