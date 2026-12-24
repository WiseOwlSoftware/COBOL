      *>--- conformance-case
      *> id: initial_sequences_of_literal_alphabets
      *> rules: [2002-FMT-12.2.5.1, 2002-GR-12.2.5.3-9,
      *>    2002-GR-12.2.5.3-11, 2002-GR-12.2.5.3-12,
      *>    2002-SR-12.2.6.2-13]
      *> accept: [2002]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:12.2.5: both clauses of the paragraph, the
      *> classification naming the system default and the collating
      *> sequence two alphabets of literals. AREV has no
      *> ALPHANUMERIC phrase, so it is alphanumeric (§2002:12.2.6.2
      *> SR13).
      *> In AREV the ascending order is C, B, then A with X (ALSO);
      *> in NREV it is C, B, A (§2002:12.2.6.3 GR7k). GR9: they are
      *> the initial sequences, in effect from the first statement
      *> (GR12).
      *> GR11 a) relation conditions: A is greater than B, A equals
      *> X, and N"A" is greater than N"B". b) a condition-name: B
      *> is in C THRU A, in each class. c) the control break: from
      *> A to X the control item has not changed, from X to B it
      *> has, so the footing is printed once before the last
      *> GENERATE and once by TERMINATE.
      *> Under any usual sequence A is less than B, A and X differ,
      *> and C THRU A holds nothing: each line has another text.
      *> A contained program has the same sequences (§2002:12.2.5.3
      *> GR1): the relation is the same there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION IS SYSTEM-DEFAULT
           PROGRAM COLLATING SEQUENCE IS AREV NREV.
       SPECIAL-NAMES.
           ALPHABET AREV IS "C" "B" "A" ALSO "X"
           ALPHABET NREV FOR NATIONAL IS N"C" N"B" N"A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "OBJSEQ.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-A             PIC X VALUE "A".
       01  W-B             PIC X VALUE "B".
           88 B-IN-RANGE   VALUE "C" THRU "A".
       01  N-A             PIC N VALUE N"A".
       01  N-B             PIC N VALUE N"B".
           88 N-IN-RANGE   VALUE N"C" THRU N"A".
       01  CK              PIC X VALUE "A".
       REPORT SECTION.
       RD  R1 CONTROL IS CK.
       01  R1-DET TYPE DETAIL.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X SOURCE CK.
       01  R1-CF TYPE CONTROL FOOTING CK.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(5) VALUE "BREAK".
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-SECT SECTION.
           USE BEFORE REPORTING R1-CF.
       CF-PARA.
           DISPLAY "CONTROL BREAK".
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           IF W-A > "B"
               DISPLAY "A AFTER B"
           ELSE
               DISPLAY "WRONG: A AFTER B"
           END-IF
           IF W-A = "X"
               DISPLAY "A WITH X"
           ELSE
               DISPLAY "WRONG: A WITH X"
           END-IF
           IF N-A > N-B
               DISPLAY "NATIONAL A AFTER B"
           ELSE
               DISPLAY "WRONG: NATIONAL A AFTER B"
           END-IF
           IF B-IN-RANGE
               DISPLAY "B IN C THRU A"
           ELSE
               DISPLAY "WRONG: B IN C THRU A"
           END-IF
           IF N-IN-RANGE
               DISPLAY "NATIONAL B IN C THRU A"
           ELSE
               DISPLAY "WRONG: NATIONAL B IN C THRU A"
           END-IF
           CALL "OBJSEQI"
           OPEN OUTPUT RPT
           INITIATE R1
           GENERATE R1-DET
           MOVE "X" TO CK
           GENERATE R1-DET
           DISPLAY "X GENERATED"
           MOVE "B" TO CK
           GENERATE R1-DET
           DISPLAY "B GENERATED"
           TERMINATE R1
           CLOSE RPT
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJSEQI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  I-A             PIC X VALUE "A".
       PROCEDURE DIVISION.
       INNER-PARA.
           IF I-A > "B"
               DISPLAY "CONTAINED A AFTER B"
           ELSE
               DISPLAY "WRONG: CONTAINED A AFTER B"
           END-IF
           EXIT PROGRAM.
       END PROGRAM OBJSEQI.
       END PROGRAM OBJSEQ.
