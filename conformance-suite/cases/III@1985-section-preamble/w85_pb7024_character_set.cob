      *>--- conformance-case
      *> id: w85_pb7024_character_set
      *> rules: [1985-GR-III.2-p6, 1985-GR-III.2-p7]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> kb/Work PB7024. The program collating sequence is STANDARD-1,
      *> "the character code set or collating sequence identified is
      *> that defined in American National Standard X3.4-1977"
      *> (§1985:VI.4.5.4 GR4), so every ordinal position below is the
      *> standard's: a character's ordinal position is its X3.4 code
      *> plus 1 ("The lowest ordinal position is 1", §1989:A.2.31.1
      *> p1), "0" to "9" at 49 to 58 and "A" to "Z" at 66 to 91.
      *> P6 (§1985:III.2 p6, an alphanumeric character is any character
      *> of the computer's character set): for each of those 36 places
      *> n, CHAR (n) moved to a PIC X item is the X3.4 character of that
      *> place and gives back ORD n: "P6 36". Those are all COBOL
      *> characters, so P6 also moves a character no COBOL character
      *> is: place 1 of STANDARD-1 is the counterpart of X3.4 code 0
      *> (NUL), and LOW-VALUE "represents one or more of the character
      *> that has the lowest ordinal position in the program collating
      *> sequence" (§1985:IV.4.2.2.2.3 GR4). LOW-VALUE moved to a PIC X
      *> item gives back ORD 1; CHAR (1) moved to it gives back ORD 1
      *> and equals LOW-VALUE: 3 checks, "P6 LOW  3" (Z9 editing).
      *> P7 (§1985:III.2 p7, an alphanumeric function's value is a
      *> string of one or more characters): REVERSE ("ABC") is "CBA" of
      *> length 3; CHAR (66) is "A" of length 1: "P7 CBA 3 A 1".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85CSET.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS STD1.
       SPECIAL-NAMES.
           ALPHABET STD1 IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C    PIC X.
       01  I    PIC 99.
       01  N    PIC 99 VALUE 0.
       01  N-E  PIC Z9.
       01  S    PIC X(3).
       01  C1   PIC X.
       01  L1   PIC 9.
       01  L2   PIC 9.
       01  L1-E PIC Z.
       01  L2-E PIC Z.
       01  DIGS PIC X(10) VALUE "0123456789".
       01  LETS PIC X(26) VALUE "ABCDEFGHIJKLMNOPQRSTUVWXYZ".
       PROCEDURE DIVISION.
       P0.
           PERFORM VARYING I FROM 49 BY 1 UNTIL I > 58
               MOVE FUNCTION CHAR (I) TO C
               IF FUNCTION ORD (C) = I AND C = DIGS (I - 48:1)
                   ADD 1 TO N
               END-IF
           END-PERFORM.
           PERFORM VARYING I FROM 66 BY 1 UNTIL I > 91
               MOVE FUNCTION CHAR (I) TO C
               IF FUNCTION ORD (C) = I AND C = LETS (I - 65:1)
                   ADD 1 TO N
               END-IF
           END-PERFORM.
           MOVE N TO N-E.
           DISPLAY "P6 " N-E.
           MOVE 0 TO N.
           MOVE LOW-VALUE TO C.
           IF FUNCTION ORD (C) = 1 ADD 1 TO N.
           MOVE SPACE TO C.
           MOVE FUNCTION CHAR (1) TO C.
           IF FUNCTION ORD (C) = 1 ADD 1 TO N.
           IF C = LOW-VALUE ADD 1 TO N.
           MOVE N TO N-E.
           DISPLAY "P6 LOW " N-E.
           MOVE FUNCTION REVERSE ("ABC") TO S.
           COMPUTE L1 = FUNCTION LENGTH (FUNCTION REVERSE ("ABC")).
           MOVE FUNCTION CHAR (66) TO C1.
           COMPUTE L2 = FUNCTION LENGTH (FUNCTION CHAR (66)).
           MOVE L1 TO L1-E.
           MOVE L2 TO L2-E.
           DISPLAY "P7 " S " " L1-E " " C1 " " L2-E.
           STOP RUN.
