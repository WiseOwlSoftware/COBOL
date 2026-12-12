      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb859_integer_n_zero_permitted
      *> rules: [SR-5.5-1]
      *> accept: [85]
      *>---
      *> ISO/IEC 1989:2023 §2023:5.5 SR1 (kb/Work PB859): "When the term 'integer-n' (n = 1, 2, ...) is used in a
      *> general format and associated rules, it refers to a fixed-point integer literal that shall be unsigned
      *> and nonzero unless otherwise specified in the associated rules." This is the POSITIVE control: every
      *> position below is one whose associated rule DOES otherwise-specify, so each zero is legal and the new
      *> NONZERO screen (COBOL2386) must not touch it:
      *>   LINAGE ... LINES AT TOP 0 / AT BOTTOM 0 - §2023:13.18.34.3 SR4 "Integer-3, integer-4 may be zero."
      *>   (the RECORD clause's zero minimums, §2023:13.18.43.3 SR7 and SR8, are from 2002 and COBOL-85 refuses them,
      *>   kb/Work PB5196, so this edition-85 control writes 1 where they stood; pb5196_record_contains_zero_minimum_2002
      *>   and pb721_zero_length_record_2002 carry the zero positives)
      *>   OCCURS 0 TO 3 TIMES DEPENDING ON     - §2023:13.18.38.3 SR16 "Integer-1 shall be greater than or equal to zero"
      *>   WRITE ... AFTER ADVANCING 0 LINES    - §2023:14.9.51.3 SR15 "Integer-1 shall be positive or zero."
      *> Expected values, from the general rules: OPEN OUTPUT sets LINAGE-COUNTER to one and a WRITE with an
      *> ADVANCING phrase increments it by the integer (§2023:13.18.34.4 GR7), so ADVANCING 0 leaves it at 1 and a
      *> following ADVANCING 2 makes it 3. The ODO table holds N = 0 occurrences, then 2 after MOVE 2 TO N.
      *> Fails if: any of these zeros draws COBOL2386 (an exception row missing from the one table in
      *> Validation/IntegerOperandPass.cs), or ADVANCING 0 moves the counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W56IZPOS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "w56izpos-p.tmp"
               ORGANIZATION IS SEQUENTIAL.
           SELECT VARF ASSIGN TO "w56izpos-v.tmp"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF
           RECORD CONTAINS 1 TO 80 CHARACTERS
           LINAGE IS 10 LINES WITH FOOTING AT 8
               LINES AT TOP 0 LINES AT BOTTOM 0.
       01  PR                 PIC X(80).
       FD  VARF
           RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS.
       01  VR                 PIC X(20).
       WORKING-STORAGE SECTION.
       01  N                  PIC 9 VALUE 0.
       01  LC                 PIC 99.
       01  T.
           05 E               PIC X OCCURS 0 TO 3 TIMES DEPENDING ON N.
       01  N-E PIC X.
       01  LC-E PIC Z9.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           MOVE N TO N-E
           DISPLAY "N=" N-E
           MOVE 2 TO N
           MOVE "A" TO E (1)
           MOVE "B" TO E (2)
           DISPLAY "T=" T
           OPEN OUTPUT PRTF
           MOVE LINAGE-COUNTER TO LC
           MOVE LC TO LC-E
           DISPLAY "LC-OPEN=" LC-E
           MOVE "LINE" TO PR
           WRITE PR AFTER ADVANCING 0 LINES
           MOVE LINAGE-COUNTER TO LC
           MOVE LC TO LC-E
           DISPLAY "LC-ADV0=" LC-E
           WRITE PR AFTER ADVANCING 2 LINES
           MOVE LINAGE-COUNTER TO LC
           MOVE LC TO LC-E
           DISPLAY "LC-ADV2=" LC-E
           CLOSE PRTF
           OPEN OUTPUT VARF
           MOVE "V" TO VR
           WRITE VR
           CLOSE VARF
           DISPLAY "DONE"
           EXIT PROGRAM.
       END PROGRAM W56IZPOS.
      *>--- test
      *> id: pb86-perform-times-non-integer-item
      *> rules: [SR-5.5-2, SR-14.9.28.3-2]
      *> portable: unverified
      *>---
      *> ISO 14.9.28.3 SR2: "Identifier-1 shall be an integer." A PIC 9V9 item has a digit position to the
      *> right of the decimal point, so it is not an integer count. kb/Work PB86: this was ACCEPTED, and the
      *> emitter read the item's UNSCALED digits - X = 1.2 iterated the body 12 times.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB86NEGITEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9V9 VALUE 1.2.
       01 CNT PIC 99 VALUE 0.
       PROCEDURE DIVISION.
           PERFORM COUNT-IT X TIMES.
           STOP RUN.
       COUNT-IT.
           ADD 1 TO CNT.
