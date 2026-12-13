      *>--- conformance-case
      *> id: w85_pb7024_character_set
      *> rules: [1985-GR-III.2-p6, 1985-GR-III.2-p7, 1985-GR-III.2-p179,
      *>    1985-GR-III.2-p180]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7024. Only consequences no native character set or
      *> native collating sequence changes (design section 3.3).
      *> P6 (§1985:III.2 p6, an alphanumeric character is any character
      *> of the computer's character set): for n = 1 to 50, CHAR (n)
      *> moved to a PIC X item gives back ORD n (§1989:A.2.9.3 AR2: n
      *> "less than or equal to the number of positions in the
      *> collating sequence"; the 52-character COBOL character set lies
      *> in it):
      *> "P6 50".
      *> P7 (§1985:III.2 p7, an alphanumeric function's value is a
      *> string of one or more characters): REVERSE ("ABC") is "CBA" of
      *> length 3, CHAR (40) has length 1: "P7 CBA 3 1".
      *> P179 (§1985:III.2 p179, the native character set): with no
      *> PROGRAM COLLATING SEQUENCE every character has an ordinal
      *> position (ORD is at least 1) in the native sequence; each of
      *> the 52 COBOL characters does: "P179 52".
      *> P180 (§1985:III.2 p180, the native collating sequence is the
      *> program's when no clause names one, §1985:VI.4.4.4 GR6): a
      *> relation of two characters agrees with their ORD values for
      *> each of four pairs, whatever the order: "P180 4".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85CSET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C    PIC X.
       01  I    PIC 99.
       01  N    PIC 99 VALUE 0.
       01  N-E  PIC Z9.
       01  S    PIC X(3).
       01  L1   PIC 9.
       01  L2   PIC 9.
       01  L1-E PIC Z.
       01  L2-E PIC Z.
       01  COB-CHARS PIC X(52) VALUE
           "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ +-*/=$,;.""()><:".
       01  PR.
           05  PR-1 PIC X OCCURS 4 TIMES.
       01  PS.
           05  PS-1 PIC X OCCURS 4 TIMES.
       PROCEDURE DIVISION.
       P0.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 50
               MOVE FUNCTION CHAR (I) TO C
               IF FUNCTION ORD (C) = I
                   ADD 1 TO N
               END-IF
           END-PERFORM.
           MOVE N TO N-E.
           DISPLAY "P6 " N-E.
           MOVE FUNCTION REVERSE ("ABC") TO S.
           COMPUTE L1 = FUNCTION LENGTH (FUNCTION REVERSE ("ABC")).
           COMPUTE L2 = FUNCTION LENGTH (FUNCTION CHAR (40)).
           MOVE L1 TO L1-E.
           MOVE L2 TO L2-E.
           DISPLAY "P7 " S " " L1-E " " L2-E.
           MOVE 0 TO N.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 52
               IF FUNCTION ORD (COB-CHARS (I:1)) NOT < 1
                   ADD 1 TO N
               END-IF
           END-PERFORM.
           MOVE N TO N-E.
           DISPLAY "P179 " N-E.
           MOVE "1AZ " TO PR.
           MOVE "AZ 1" TO PS.
           MOVE 0 TO N.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
               IF PR-1 (I) < PS-1 (I) AND
                  FUNCTION ORD (PR-1 (I)) < FUNCTION ORD (PS-1 (I))
                   ADD 1 TO N
               END-IF
               IF PR-1 (I) NOT < PS-1 (I) AND
                  FUNCTION ORD (PR-1 (I)) NOT < FUNCTION ORD (PS-1 (I))
                   ADD 1 TO N
               END-IF
           END-PERFORM.
           MOVE N TO N-E.
           DISPLAY "P180 " N-E.
           STOP RUN.
