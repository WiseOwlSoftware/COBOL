      *>--- conformance-case
      *> id: inspect_signed_and_edited_operands
      *> rules: [1985-GR-VI.6.18.4-3, 2002-GR-14.8.21.3-3,
      *>    2014-GR-14.9.21.3-4, GR-14.9.22.4-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:14.9.22.4 GR4, §2014:14.9.21.3 GR4, §2002:14.8.21.3 GR3
      *> and §1985:VI.6.18.4 GR3, under ALL FORMATS: an edited or an
      *> unsigned numeric identifier-1 and identifier-3 to identifier-7
      *> is inspected "as though it had been redefined as
      *> alphanumeric"; a signed one "as though it had been moved to an
      *> unsigned numeric data item with length equal to the length of
      *> the signed item excluding any separate sign position".
      *> S and SL are -12, T is -34, U is 2, E is a space and 7. X is
      *> A12B12 before each statement.
      *> 1, identifier-3 signed: 12 occurs twice. 2, identifier-4
      *> signed, with a separate sign: one character stands before the
      *> first 12. 3, identifier-4 unsigned: three characters stand
      *> after the first 2.
      *> 4, identifier-5 signed: A34B12. 5, format 3 with signed
      *> identifier-3 and identifier-5: 2, A34B34. 6, identifier-6 and
      *> identifier-7 signed: A34B34. 7, identifier-7 signed: A34B34.
      *> 8, identifier-3 edited: A 7 holds E once. 9, identifier-5
      *> edited: A 7B12.
      *> 10, format 3 over the signed item -121: 1 occurs twice, also
      *> at the last position, and becomes 5; the sign is kept: -525.
      *> A compiler that compares or moves the stored characters of a
      *> signed operand finds no 12 (the last digit or a character of
      *> its own holds the sign) or stores the sign with it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSSGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(6) VALUE "A12B12".
       01  Y PIC X(3) VALUE "A 7".
       01  S PIC S9(2) VALUE -12.
       01  SL PIC S9(2) SIGN IS LEADING SEPARATE CHARACTER
           VALUE -12.
       01  T PIC S9(2) VALUE -34.
       01  U PIC 9 VALUE 2.
       01  E PIC Z9.
       01  S3 PIC S9(3) VALUE -121.
       01  SE PIC -999.
       01  N PIC 9 VALUE 0.
       01  NE PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 7 TO E.
           INSPECT X TALLYING N FOR ALL S.
           MOVE N TO NE.
           DISPLAY "1 " NE.
           MOVE 0 TO N.
           INSPECT X TALLYING N FOR CHARACTERS BEFORE INITIAL SL.
           MOVE N TO NE.
           DISPLAY "2 " NE.
           MOVE 0 TO N.
           INSPECT X TALLYING N FOR CHARACTERS AFTER INITIAL U.
           MOVE N TO NE.
           DISPLAY "3 " NE.
           MOVE 0 TO N.
           INSPECT X REPLACING FIRST "12" BY T.
           DISPLAY "4 " X.
           MOVE "A12B12" TO X.
           INSPECT X TALLYING N FOR ALL S REPLACING ALL S BY T.
           MOVE N TO NE.
           DISPLAY "5 " NE " " X.
           MOVE 0 TO N.
           MOVE "A12B12" TO X.
           INSPECT X CONVERTING S TO T.
           DISPLAY "6 " X.
           MOVE "A12B12" TO X.
           INSPECT X CONVERTING "12" TO T.
           DISPLAY "7 " X.
           MOVE "A12B12" TO X.
           INSPECT Y TALLYING N FOR ALL E.
           MOVE N TO NE.
           DISPLAY "8 " NE.
           MOVE 0 TO N.
           INSPECT X REPLACING FIRST "12" BY E.
           DISPLAY "9 " X.
           INSPECT S3 TALLYING N FOR ALL "1" REPLACING ALL "1" BY "5"
           MOVE N TO NE.
           MOVE S3 TO SE.
           DISPLAY "10 " NE " " SE.
           STOP RUN.
