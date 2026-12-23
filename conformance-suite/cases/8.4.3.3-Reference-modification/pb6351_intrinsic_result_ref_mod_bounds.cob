      *>--- conformance-case
      *> id: pb6351_intrinsic_result_ref_mod_bounds
      *> rules: [GR-8.4.3.3.4-5]
      *> accept: {from: 85}
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> kb/Work PB6351. ISO 8.4.3.3.4 GR5b and GR5c (cite.py OK): a
      *> reference modifier of an intrinsic function result whose last
      *> position is the result's last position is within the item, so
      *> the literal range screen admits it. UPPER-CASE and REVERSE
      *> return as many positions as argument-1 (15.97.1, 15.78.1),
      *> PIC X(10) here; CURRENT-DATE returns 21 (15.21.1).
      *> UPPER-CASE (A) (6:5) is positions 6-10 of "ABCDEFGHIJ": FGHIJ.
      *> REVERSE (A) (10:1) is the last position of "jihgfedcba": a.
      *> CURRENT-DATE (21:1) is its last position; its length is 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6351BD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(10) VALUE "abcdefghij".
       01 B PIC X(5).
       01 C PIC X(1).
       01 N PIC 99.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION UPPER-CASE (A) (6:5) TO B.
           DISPLAY B.
           MOVE FUNCTION REVERSE (A) (10:1) TO C.
           DISPLAY C.
           COMPUTE N = FUNCTION LENGTH (FUNCTION CURRENT-DATE (21:1)).
           MOVE N TO N-E
           DISPLAY N-E.
           STOP RUN.
