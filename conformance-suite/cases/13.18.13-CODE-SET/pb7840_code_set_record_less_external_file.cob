      *>--- conformance-case
      *> id: pb7840_code_set_record_less_external_file
      *> rules: [GR-13.18.13.4-4, 2014-GR-13.18.13.3-4, 2002-GR-13.16.13.3-4]
      *> accept: {from: 2002}
      *> requires: [A.1-184-ebcdic, A.3-27, A.3-34, A.4.13]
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
      *> Two programs describe one external file, each with FROM operands of its own; the conversion follows the operand
      *> of each statement, in whichever program it is. The records, as ordinal positions of their bytes: G1 with two
      *> occurrences of its OCCURS DEPENDING ON table (A 2, the binary item's efgh as they are, AA BB converted); the
      *> reference-modified W2 (1:3), an alphanumeric item (8.4.3.3.4), converted whole; W2, its binary item as it is; a
      *> literal; and the called program's W3, whose binary item is first (abcd as they are) and whose AB is converted.
      *> Why it can fail: a plan kept for one program and used for the other's operand, or a table's places taken at its
      *> maximum although the record is shorter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7840D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-EBC IS EBCDIC
           ALPHABET A-NAT FOR NATIONAL IS UTF-16.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB7840D.dat" FILE STATUS IS FS.
           SELECT R ASSIGN TO "PB7840D.dat" FILE STATUS IS RS.
       DATA DIVISION.
       FILE SECTION.
       FD  F IS EXTERNAL CODE-SET FOR ALPHANUMERIC IS A-EBC
           FOR NATIONAL IS A-NAT
           RECORD IS VARYING FROM 1 TO 20 CHARACTERS DEPENDING ON L.
       FD  R RECORD IS VARYING FROM 1 TO 20 CHARACTERS
           DEPENDING ON L.
       01  R-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  FS PIC XX EXTERNAL.
       01  RS PIC XX.
       01  L PIC 99 EXTERNAL.
       01  G1.
           05 G1-T PIC X VALUE "A".
           05 G1-N PIC 9 VALUE 2.
           05 G1-B PIC 9(8) COMP.
           05 G1-C REDEFINES G1-B PIC X(4).
           05 G1-E OCCURS 1 TO 4 TIMES DEPENDING ON G1-N PIC XX.
       01  W2.
           05  W2-T PIC X VALUE "B".
           05  W2-B PIC 9(8) COMP.
       01  W2-X REDEFINES W2 PIC X(5).
       01  I PIC 99.
       01  O PIC ZZ9.
       01  LN PIC X(80).
       01  P PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "BCD23" TO W2-X.
           MOVE "efgh" TO G1-C.
           MOVE "AA" TO G1-E(1) MOVE "BB" TO G1-E(2).
           OPEN OUTPUT F.
           MOVE 10 TO L WRITE FILE F FROM G1 DISPLAY FS.
           MOVE 3 TO L WRITE FILE F FROM W2(1:3) DISPLAY FS.
           MOVE 5 TO L WRITE FILE F FROM W2 DISPLAY FS.
           MOVE 3 TO L WRITE FILE F FROM "ABC" DISPLAY FS.
           CLOSE F.
           CALL "PB7840E".
           PERFORM SHOW.
           STOP RUN.
       SHOW.
           OPEN INPUT R.
           MOVE "00" TO RS.
           PERFORM UNTIL RS(1:1) NOT = "0"
             READ R AT END CONTINUE NOT AT END
               MOVE SPACES TO LN MOVE 1 TO P
               PERFORM VARYING I FROM 1 BY 1 UNTIL I > L
                 MOVE FUNCTION ORD(R-REC(I:1)) TO O
                 MOVE O TO LN(P:3) ADD 4 TO P
               END-PERFORM
               DISPLAY L ":" LN
             END-READ
           END-PERFORM
           CLOSE R.
       END PROGRAM PB7840D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7840E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-EBC IS EBCDIC
           ALPHABET A-NAT FOR NATIONAL IS UTF-16.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB7840D.dat" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F IS EXTERNAL CODE-SET FOR ALPHANUMERIC IS A-EBC
           FOR NATIONAL IS A-NAT
           RECORD IS VARYING FROM 1 TO 20 CHARACTERS DEPENDING ON L.
       WORKING-STORAGE SECTION.
       01  FS PIC XX EXTERNAL.
       01  L PIC 99 EXTERNAL.
       01  W3.
           05  W3-B PIC 9(8) COMP.
           05  W3-T PIC XX.
       01  W3-X REDEFINES W3 PIC X(6).
       PROCEDURE DIVISION.
           MOVE "abcdAB" TO W3-X.
           OPEN EXTEND F.
           MOVE 6 TO L.
           WRITE FILE F FROM W3.
           CLOSE F.
           GOBACK.
       END PROGRAM PB7840E.
