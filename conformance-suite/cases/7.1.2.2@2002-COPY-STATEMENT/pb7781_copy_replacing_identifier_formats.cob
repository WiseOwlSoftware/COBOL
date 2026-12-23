      *>--- conformance-case
      *> id: pb7781_copy_replacing_identifier_formats
      *> rules: [2002-SR-7.1.2.2-9, 2014-SR-7.2.2.2-9,
      *>    2014-FMT-8.4.2.15.1]
      *> files: [PB7781K.cpy]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR9 (§2014:7.2.2.2 SR9, the same words) -
      *> "Text-1 and text-2 shall be one of the following
      *> formats of identifiers: function-identifier,
      *> qualified-data-name-with-subscripts, reference-modification,
      *> qualified-linage-counter, or qualified-report-counter", and
      *> the same five "in subscripts, reference modifiers, or function
      *> arguments". Every operand below is one of them, so each line of
      *> the library text is replaced; an unreplaced line prints
      *> another character or names what the program does not declare:
      *>   z  an intrinsic function reference in a subscript;
      *>   e  one in a reference modifier;
      *>   Y  a subscripted data-name as the argument;
      *>   x  an argument that is an arithmetic expression: SR9 bars one
      *>      as a subscript only, and MIN (I * 3 2) is no subscript;
      *>   1  a qualified linage-counter;
      *>   1  a qualified report-counter;
      *>   xyz  ==pseudo-text== has no rule of formats, so the reference
      *>      to a user-defined function may be replaced that way;
      *>   1  MYUF (I) has the form of a subscripted data-name: no word
      *>      of it shows another format (kb/Work PB7781).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7781K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 T PIC X OCCURS 3.
       01 G2.
          05 T PIC X OCCURS 3.
       01 S PIC X(5) VALUE "abcde".
       01 I PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO G1.
           MOVE "xyz" TO G2.
           COPY PB7781K REPLACING
             T OF G1 (FUNCTION INTEGER (2)) BY T OF G2 (3)
             S (FUNCTION LENGTH (G1): 1) BY S (5: 1)
             FUNCTION UPPER-CASE (T OF G1 (1)) BY
               FUNCTION UPPER-CASE (T OF G2 (2))
             T OF G1 (FUNCTION MIN (I * 3 2)) BY T OF G2 (1)
             LINAGE-COUNTER OF F BY I
             PAGE-COUNTER IN R BY I
             ==FUNCTION MYUF (G1)== BY ==G2==
             MYUF (I) BY I.
           STOP RUN.
