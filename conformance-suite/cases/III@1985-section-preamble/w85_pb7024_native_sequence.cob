      *>--- conformance-case
      *> id: w85_pb7024_native_sequence
      *> rules: [1985-GR-III.2-p179, 1985-GR-III.2-p180]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7024. Only consequences no native character set or
      *> native collating sequence changes (design section 3.3); the
      *> program names no PROGRAM COLLATING SEQUENCE, so the program
      *> collating sequence is the native one (§1985:VI.4.4.4 GR6).
      *> P179 (§1985:III.2 p179, the native character set): every
      *> character has an ordinal position (ORD is at least 1) in the
      *> native sequence; each of the 52 COBOL characters does:
      *> "P179 52".
      *> P180 (§1985:III.2 p180, the native collating sequence): a
      *> relation of two characters agrees with their ORD values for
      *> each of four pairs, whatever the order and ties included:
      *> exactly one of the two IFs counts each pair: "P180  4".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85NSEQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  I    PIC 99.
       01  N    PIC 99 VALUE 0.
       01  N-E  PIC Z9.
       01  COB-CHARS PIC X(52) VALUE
           "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ +-*/=$,;.""()><:".
       01  PR.
           05  PR-1 PIC X OCCURS 4 TIMES.
       01  PS.
           05  PS-1 PIC X OCCURS 4 TIMES.
       PROCEDURE DIVISION.
       P0.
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
