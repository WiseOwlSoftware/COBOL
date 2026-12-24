      *>--- conformance-case
      *> id: pb7840_code_set_record_less_display_from
      *> rules: [GR-13.18.13.4-4, 2014-GR-13.18.13.3-4, 2002-GR-13.16.13.3-4]
      *> accept: {from: 2002}
      *> requires: [A.1-184-ebcdic, A.3-27, A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 13.18.13.4 GR4 (2014 13.18.13.3 GR4, 2002 13.16.13.3 GR4): "If there are no record description
      *> entries associated with the file, the record description used for conversion is the description of the
      *> identifier or literal specified in the FROM phrase of a WRITE or REWRITE statement specifying the FILE phrase.",
      *> "Alphabet-name-1 is used for code-set conversion of each data item described with usage display in the selected
      *> record description entry.", "Alphabet-name-2 is used for code-set conversion of each data item described with
      *> usage national in the selected record description entry.", and its NOTE: "There is no conversion of data items
      *> described with other usages unless a FORMAT clause applies."
      *> The control of pb7840_code_set_record_less_from_items: an alphanumeric literal and a usage display item are
      *> converted whole, on WRITE FILE and on REWRITE FILE, and the READ converts back. A B C are X'C1' X'C2' X'C3',
      *> X Y 1 are X'E7' X'E8' X'F1', D E F are X'C4' X'C5' X'C6' in EBCDIC, each displayed as its ordinal position.
      *> Why it can fail: a literal operand, which has no data description entry, left unconverted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7840B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-EBC IS EBCDIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB7840B.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT R ASSIGN TO "PB7840B.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS A-EBC RECORD CONTAINS 3 CHARACTERS.
       FD  R RECORD CONTAINS 3 CHARACTERS.
       01  R-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  W PIC X(3) VALUE "XY1".
       01  X PIC X(3).
       01  I PIC 9.
       01  O PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           WRITE FILE F FROM "ABC".
           CLOSE F.
           PERFORM SHOW.
           OPEN I-O F.
           READ F INTO X.
           DISPLAY "READ [" X "]".
           REWRITE FILE F FROM W.
           CLOSE F.
           PERFORM SHOW.
           OPEN I-O F.
           READ F INTO X.
           REWRITE FILE F FROM "DEF".
           CLOSE F.
           PERFORM SHOW.
           STOP RUN.
       SHOW.
           OPEN INPUT R.
           READ R.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               MOVE FUNCTION ORD(R-REC(I:1)) TO O
               DISPLAY "M " O
           END-PERFORM.
           CLOSE R.
