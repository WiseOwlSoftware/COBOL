      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb3861-set-index-to-alphanumeric-literal
      *> rules: [FMT-14.9.39.2]
      *> portable: unverified
      *>---
      *> kb/Work PB3861 - ISO 14.9.39.2 Format 1 (index-assignment):
      *> SET index-name-1 TO { arithmetic-expression-1 | index-name-2 |
      *> identifier-2 }, and 8.8.1.1: "An arithmetic expression may be
      *> an identifier referencing a numeric data item, a numeric
      *> literal, the figurative constant ZERO (ZEROS, ZEROES)". An
      *> alphanumeric literal is none of the three sending operands
      *> (8.3.3.1: "Each literal possesses a class and category:
      *> alphanumeric, boolean, national, or numeric."), so SET IX TO "A"
      *> is in no format. It drew a bare COBOL0001 once the guess "a
      *> data-name is expected here, not a literal" was silenced as false
      *> (kb/Work PB906): a numeric literal IS expected there. COBOL5506
      *> now names both sides at every edition: the literal written is
      *> alphanumeric, and of the literals only a numeric literal or the
      *> figurative constant ZERO is expected: a sole SET IX TO ZERO
      *> parses, the ZERO read as the arithmetic expression's operand
      *> where the slot refuses the figurative (kb/Work PB4120), so the
      *> message names it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3861SI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 TE PIC X OCCURS 4 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX TO "A".
           DISPLAY "N3861SI".
           STOP RUN.
      *>--- test
      *> id: pb3861_set_index_to_integer_literal
      *> rules: [FMT-14.9.39.2]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB3861 - the positive control of
      *> pb3861-set-index-to-alphanumeric-literal: ISO 14.9.39.2 Format 1
      *> sets an index-name from a numeric literal (arithmetic-expression-1
      *> at 2023, integer-1 in the earlier editions), so SET IX TO 3 sets
      *> IX to the third occurrence of TE. The VALUE clause gives TE the
      *> characters A, B, C and D, so TE (IX) is C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3861SI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB VALUE "ABCD".
          05 TE PIC X OCCURS 4 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX TO 3.
           DISPLAY TE (IX).
           EXIT PROGRAM.
       END PROGRAM P3861SI.
      *>--- test
      *> id: pb4120-set-index-bare-zero
      *> rules: [FMT-14.9.39.2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4120 (and PB4172) - ISO 14.9.39.2 Format 1 sets an
      *> index-name TO arithmetic-expression-1 and Format 2 UP BY or
      *> DOWN BY arithmetic-expression-2, and 8.8.1.1: "An arithmetic
      *> expression may be an identifier referencing a numeric data item,
      *> a numeric literal, the figurative constant ZERO (ZEROS,
      *> ZEROES)". (COBOL-85 prints integer-1 and integer-2 there, which
      *> 1985 VI.6.23.3 SR4 and III.2 hold nonzero, so the program is a
      *> 2002 one: kb/Work PB5074, row set-arithmetic-expression-2002.)
      *> So each bare ZERO below is the value zero:
      *> SET IX TO 3, UP BY ZERO and DOWN BY ZEROS leave IX on the third
      *> occurrence (C); SET IX TO ZEROES, then UP BY 2, puts it on the
      *> second (B; the occurrence number 0 lies inside the range OCCURS
      *> 13.18.38.4 GR2 requires). Fails if a bare ZERO is refused
      *> where no neighbouring operator shows the arithmetic expression,
      *> or if it is read as anything but zero.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4120SZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB VALUE "ABCD".
          05 TE PIC X OCCURS 4 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX TO 3.
           SET IX UP BY ZERO.
           SET IX DOWN BY ZEROS.
           DISPLAY TE (IX).
           SET IX TO ZEROES.
           SET IX UP BY 2.
           DISPLAY TE (IX).
           GOBACK.
       END PROGRAM P4120SZ.
      *>--- test
      *> id: pb4120-set-up-by-zero-touching-sign
      *> rules: [FMT-14.9.39.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4120 (review lead R1-1 of PB3961) - ISO 8.7.1: the
      *> arithmetic operators are COBOL characters "that shall be
      *> preceded by a space and followed by a space". SET Format 2
      *> takes arithmetic-expression-2 (14.9.39.2), so ZERO -1 there is
      *> the subtraction ZERO - 1 written without its second space,
      *> exactly as Y -1 is: COBOL2993, the sibling of
      *> pb3981-compute-zero-touching-sign. The slot takes no figurative
      *> ZERO, so the parse refused the ZERO itself and the compile died
      *> of a generic parse error there instead. Fails if that bare-ZERO
      *> slot still refuses the ZERO before the sign can be read.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4120SS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB VALUE "ABCD".
          05 TE PIC X OCCURS 4 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX TO 3.
           SET IX UP BY ZERO -1.
           STOP RUN.
      *>--- test
      *> id: pb4652-set-pointer-self-position
      *> rules: [FMT-14.9.39.2]
      *> portable: unverified
      *>---
      *> ISO 14.9.39.2 Format 7 - the sender of a data-pointer SET is NULL or another pointer;
      *> SELF belongs to Format 5. The refusal is reported at the word SELF (kb/Work PB4652),
      *> not at the SET keyword.
      *> The word sits at (line 18, column 21) of the statement below.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4652H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
           SET P TO SELF.
           STOP RUN.
      *>--- test
      *> id: pb4919-set-condition-repeated-at-85
      *> rules: [FMT-14.9.39.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4919 - the edition half of pb450_set_outer_repetition.
      *>   COBOL-85's Format 4 is SET {condition-name-1} ... TO TRUE
      *>   with no ellipsis on the whole unit (§1985:VI.6.23.2, page
      *>   VI-127), so one SET statement carries one TO TRUE phrase; the
      *>   ISO/IEC 1989:2002 post-ballot text (14.8.35.1 Format 4) adds
      *>   the outer ellipsis, as §2023:14.9.39.2 prints it. The
      *>   statement below writes TRUE only, so the FALSE arm's own gate
      *>   (set-condition-false-2002) is not what refuses it. Compiled
      *>   clean at 85 before the gate.
      *>   Expected: COBOL0900 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4919ST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 0.
          88 A1 VALUE 1.
       01 B PIC 9 VALUE 0.
          88 B1 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET A1 TO TRUE B1 TO TRUE.
           DISPLAY A B.
           STOP RUN.
      *>--- test
      *> id: pb5074-set-to-negative-at-85
      *> rules: [FMT-14.9.39.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5074 - 1985 VI.6.23.3 SR4: "Integer-1 and integer-2
      *>   may be signed. Integer-1 must be positive." -1 is not.
      *>   Expected: COBOL0900 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5074NST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T VALUE "ABC".
           05  E PIC X OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO -1
           STOP RUN.
      *>--- test
      *> id: pb5074-set-up-by-noninteger-at-85
      *> rules: [FMT-14.9.39.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5074 - the edition half of
      *>   pb5074_set_expression_operand_2002. 1985 VI.6.23.3 SR3:
      *>   "Identifier-3 must reference an elementary numeric integer."
      *>   N PIC 9V9 is no integer. Expected: COBOL0900 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5074NSU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T VALUE "ABC".
           05  E PIC X OCCURS 3 INDEXED BY IX.
       01  N PIC 9V9 VALUE 1.0.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1
           SET IX UP BY N
           STOP RUN.
      *>--- test
      *> id: pb5421-set-down-by-index-data-item-at-85
      *> rules: [FMT-14.9.39.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5421 - 1985 VI.6.23.3 SR3: "Identifier-3 must
      *>   reference an elementary numeric integer." IDX is a USAGE
      *>   INDEX item, no integer. Expected: COBOL0900 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5421ID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T VALUE "ABCDE".
           05  E PIC X OCCURS 5 INDEXED BY IX IY.
       01  IDX USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 3
           SET IY TO 2
           SET IDX TO IY
           SET IX DOWN BY IDX
           STOP RUN.
      *>--- test
      *> id: pb5421-set-up-by-index-name-at-85
      *> rules: [FMT-14.9.39.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5421 - 1985 VI.6.23.3 SR3: "Identifier-3 must
      *>   reference an elementary numeric integer." IY is an
      *>   index-name, no integer. Expected: COBOL0900 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5421IN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T VALUE "ABCDE".
           05  E PIC X OCCURS 5 INDEXED BY IX IY.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1
           SET IY TO 2
           SET IX UP BY IY
           STOP RUN.
      *>--- test
      *> id: pb5074_set_expression_operand_2002
      *> rules: [FMT-14.9.39.2, GR-14.9.39.4-2, GR-14.9.39.4-3]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5074 - 14.9.39.2 prints arithmetic-expression-1 as
      *>   the Format 1 sender and arithmetic-expression-2 as the Format
      *>   2 amount. SET IX TO 1 + 1 selects occurrence 2 and SET IX UP
      *>   BY N with N PIC 9V9 holding 1.0 moves it to 3. Expected:
      *>   "B" then "C". It fails if either operand is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5074SE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T VALUE "ABC".
           05  E PIC X OCCURS 3 INDEXED BY IX.
       01  N PIC 9V9 VALUE 1.0.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1 + 1
           DISPLAY E (IX)
           SET IX UP BY N
           DISPLAY E (IX)
           GOBACK.
       END PROGRAM PB5074SE.
      *>--- test
      *> id: pb5421-set-up-by-index-amount-2002
      *> rules: [FMT-14.9.39.2, GR-14.9.39.4-2, GR-14.9.39.4-3, GR-14.9.39.4-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5421 - the edition half of the 85 refusals. 14.9.39.2
      *>   prints arithmetic-expression-2 as the Format 2 amount, so an
      *>   index-name amount IY (occurrence 2) moves IX from 1 to 3, and
      *>   an index data item IDX set from IY then moves it to 5.
      *>   Expected: "C" then "E". It fails if either amount is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5421OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T VALUE "ABCDE".
           05  E PIC X OCCURS 5 INDEXED BY IX IY.
       01  IDX USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1
           SET IY TO 2
           SET IX UP BY IY
           DISPLAY E (IX)
           SET IDX TO IY
           SET IX UP BY IDX
           DISPLAY E (IX)
           GOBACK.
       END PROGRAM PB5421OK.
