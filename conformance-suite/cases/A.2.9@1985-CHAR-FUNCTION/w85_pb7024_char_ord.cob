      *>--- conformance-case
      *> id: w85_pb7024_char_ord
      *> rules: [1989-GR-A.2.9.1-p1, 1989-FMT-A.2.9.2,
      *>    1989-AR-A.2.9.3-1, 1989-AR-A.2.9.3-2, 1989-GR-A.2.31.1-p1,
      *>    1989-FMT-A.2.31.2, 1989-AR-A.2.31.3-1, 1989-RV-A.2.31.4-1]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.9.1 p1 CHAR "returns a one-character alphanumeric
      *> value that is a character in the program collating sequence
      *> having the ordinal position equal to the value of
      *> argument-1"; §1989:A.2.9.2 its format; §1989:A.2.9.3 AR1
      *> "Argument-1 must be an integer", AR2 greater than zero and no
      *> more than the positions of the sequence. §1989:A.2.31.1 p1 ORD
      *> "The lowest ordinal position is 1"; §1989:A.2.31.2 its format;
      *> §1989:A.2.31.3 AR1 one character of class alphabetic or
      *> alphanumeric; §1989:A.2.31.4 RV1 "the ordinal position of
      *> argument-1 in the collating sequence for the program".
      *> kb/Work PB7024: the portable form of 1989-GR-A_2_9_1-p1,
      *> g85_f34_02, g85_f06_09, 1989-GR-A_2_31_1-p1, g85_bf03_08 and
      *> pb5162. The program fixes its sequence by an alphabet of
      *> literals: "The order in which the literals appear in the
      *> ALPHABET clause specifies, in ascending sequence, the ordinal
      *> number of the character" (§1985:VI.4.5.4 GR4d.2): Q is 1,
      *> B 2, Z 3 and A 4 under every native character set. Every
      *> argument is a literal of a listed character or place, except
      *> the last: HIGH-VALUE is "the character that has the highest
      *> ordinal position in the program collating sequence"
      *> (§1985:IV.4.2.2.2.3 GR3), so its ordinal position is the number
      *> of positions, which AR2 allows ("less than or equal to"). Fails
      *> if the limit is refused or gives another character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85CHORD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS MY-SEQ.
       SPECIAL-NAMES.
           ALPHABET MY-SEQ IS "Q" "B" "Z" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N   PIC S9(9).
       01 X   PIC X(10).
       01 H   PIC X.
       01 C   PIC X.
       01 OK  PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P0.
           MOVE FUNCTION CHAR (1) TO X.
           IF X = "Q"
               DISPLAY "OK   CHAR (1) is the first literal"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL CHAR (1) is the first literal"
           END-IF.
           MOVE FUNCTION CHAR (4) TO X.
           IF X = "A"
               DISPLAY "OK   CHAR (4) is the fourth literal"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL CHAR (4) is the fourth literal"
           END-IF.
           COMPUTE N = FUNCTION LENGTH (FUNCTION CHAR (2)).
           IF N = 1
               DISPLAY "OK   CHAR is one character"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL CHAR is one character"
           END-IF.
           MOVE "**" TO X.
           MOVE FUNCTION CHAR (2) TO X (2:1).
           IF X (1:2) = "*B"
               DISPLAY "OK   CHAR is an alphanumeric sending item"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL CHAR is an alphanumeric sending item"
           END-IF.
           COMPUTE N = FUNCTION ORD ("Q").
           IF N = 1
               DISPLAY "OK   the lowest ordinal position is 1"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL the lowest ordinal position is 1"
           END-IF.
           COMPUTE N = FUNCTION ORD ("Z").
           IF N = 3
               DISPLAY "OK   ORD in the program collating sequence"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL ORD in the program collating sequence"
           END-IF.
           IF FUNCTION ORD ("A") = 4
               DISPLAY "OK   ORD of the last literal"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL ORD of the last literal"
           END-IF.
           COMPUTE N = FUNCTION ORD (FUNCTION CHAR (3)).
           IF N = 3
               DISPLAY "OK   ORD of CHAR"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL ORD of CHAR"
           END-IF.
           MOVE FUNCTION CHAR (FUNCTION ORD ("B")) TO X.
           IF X = "B"
               DISPLAY "OK   CHAR of ORD"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL CHAR of ORD"
           END-IF.
           MOVE HIGH-VALUE TO H.
           MOVE FUNCTION CHAR (FUNCTION ORD (H)) TO C.
           IF C = H
               DISPLAY "OK   CHAR of the last position"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL CHAR of the last position"
           END-IF.
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           STOP RUN.
