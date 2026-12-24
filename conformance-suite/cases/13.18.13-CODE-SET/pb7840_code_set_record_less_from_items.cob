      *>--- conformance-case
      *> id: pb7840_code_set_record_less_from_items
      *> rules: [GR-13.18.13.4-4, 2014-GR-13.18.13.3-4, 2002-GR-13.16.13.3-4,
      *>    2014-GR-13.18.13.3-2]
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
      *> W2 is a display character and a binary item whose four bytes are the letters CD23. WRITE FILE FROM W2 converts
      *> the character alone: B is EBCDIC X'C2' (ORD 195) and the binary bytes stay 67 68 50 51 (ORD 68 69 51 52).
      *> REWRITE FILE FROM W2-X, the same bytes described as display, converts all five (ORD 195 196 197 243 244), and
      *> REWRITE FILE FROM W2 puts the first image back. W3's national item crosses as it is under UTF-16.
      *> Why it can fail: every character of the record converted whatever the operand's items are, so the binary value
      *> on the medium is another number, or the description of one statement's operand used for another's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7840A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-EBC IS EBCDIC
           ALPHABET A-NAT FOR NATIONAL IS UTF-16.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB7840A.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT R ASSIGN TO "PB7840A.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET FOR ALPHANUMERIC IS A-EBC
           FOR NATIONAL IS A-NAT
           RECORD CONTAINS 5 CHARACTERS.
       FD  R.
       01  R-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  W2.
           05  W2-T PIC X.
           05  W2-B PIC 9(8) COMP.
       01  W2-X REDEFINES W2 PIC X(5).
       01  W3.
           05  W3-T PIC X VALUE "B".
           05  W3-N PIC N(2) VALUE N"xy".
       01  W3-SAVE PIC X(5).
       01  I PIC 9.
       01  O PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "BCD23" TO W2-X.
           OPEN OUTPUT F.
           WRITE FILE F FROM W2.
           CLOSE F.
           PERFORM SHOW.
           OPEN I-O F.
           READ F INTO W3-SAVE.
           REWRITE FILE F FROM W2-X.
           CLOSE F.
           PERFORM SHOW.
           OPEN I-O F.
           READ F INTO W3-SAVE.
           REWRITE FILE F FROM W2.
           CLOSE F.
           PERFORM SHOW.
           OPEN OUTPUT F.
           WRITE FILE F FROM W3.
           CLOSE F.
           OPEN INPUT R.
           READ R.
           MOVE FUNCTION ORD(R-REC(1:1)) TO O.
           DISPLAY "M " O.
           IF R-REC(2:4) = W3(2:4)
               DISPLAY "NATIONAL AS IT IS"
           ELSE
               DISPLAY "NATIONAL CHANGED"
           END-IF.
           CLOSE R.
           STOP RUN.
       SHOW.
           OPEN INPUT R.
           READ R AT END DISPLAY "NO RECORD" END-READ.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               MOVE FUNCTION ORD(R-REC(I:1)) TO O
               DISPLAY "M " O
           END-PERFORM.
           CLOSE R.
