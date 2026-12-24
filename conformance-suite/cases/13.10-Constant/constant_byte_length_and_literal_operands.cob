      *>--- conformance-case
      *> id: constant_byte_length_and_literal_operands
      *> rules: [SR-13.10.3-3, SR-13.10.3-4, SR-13.10.3-5,
      *>    SR-13.10.3-11, 2014-SR-13.10.2-3, 2014-SR-13.10.2-4,
      *>    2014-SR-13.10.2-5, 2014-SR-13.10.2-11, 2002-SR-13.9.2-4,
      *>    2002-SR-13.9.2-5, 2002-SR-13.9.2-11]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.10.2: data-name-1 is the operand of BYTE-LENGTH and
      *> data-name-2 that of LENGTH; literal-1 is an operand of its
      *> own. This program has the operands the tests of LENGTH and of
      *> arithmetic-expression-1 leave out.
      *> SR3: data-name-1 with a literal subscript, E(2). SR4: its
      *> length depends on another constant, C-N. SR5: literal-1 is a
      *> constant-name, C-WORD and C-N. SR11: data-name-1 is an
      *> elementary report item.
      *> The number of bytes of a character is the implementor's, so
      *> each constant is compared with the BYTE-LENGTH function of an
      *> item of the same description (§2023:13.10.4 GR5).
      *> Fails if one of the operands is refused or has another value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONBYTE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "CONBYTE.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT-A.
       WORKING-STORAGE SECTION.
       01  C-N    CONSTANT AS 7.
       01  C-COPY CONSTANT AS C-N.
       01  C-WORD CONSTANT AS "AB".
       01  C-TEXT CONSTANT AS C-WORD.
       01  T.
           05  E PIC X(C-N) OCCURS 3 TIMES.
       01  C-SUB  CONSTANT AS BYTE-LENGTH OF E (2).
       01  W-7 PIC X(7).
       01  W-5 PIC X(5) VALUE "ABCDE".
       01  W-N PIC Z9.
       REPORT SECTION.
       RD  RPT-A.
       01  RPT-LINE TYPE DETAIL LINE PLUS 1.
           05  R-NAME COLUMN 1 PIC X(5) SOURCE W-5.
       01  C-REP  CONSTANT AS BYTE-LENGTH OF R-NAME.
       PROCEDURE DIVISION.
       MAIN-P.
           IF C-SUB = FUNCTION BYTE-LENGTH (W-7)
               DISPLAY "ONE OCCURRENCE"
           ELSE DISPLAY "ANOTHER LENGTH" END-IF
           IF C-REP = FUNCTION BYTE-LENGTH (W-5)
               DISPLAY "THE REPORT ITEM"
           ELSE DISPLAY "ANOTHER LENGTH" END-IF
           MOVE C-COPY TO W-N
           DISPLAY W-N
           DISPLAY C-TEXT
           STOP RUN.
