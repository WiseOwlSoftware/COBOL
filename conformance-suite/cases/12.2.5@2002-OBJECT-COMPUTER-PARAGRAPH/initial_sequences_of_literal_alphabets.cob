      *>--- conformance-case
      *> id: initial_sequences_of_literal_alphabets
      *> rules: [2002-FMT-12.2.5.1, 2002-GR-12.2.5.3-9,
      *>    2002-GR-12.2.5.3-11, 2002-GR-12.2.5.3-12,
      *>    2002-SR-12.2.6.2-13, GR-12.3.6.4-11, 2014-GR-12.3.5.3-11,
      *>    2014-FMT-12.3.5.1, GR-12.3.6.4-9, GR-12.3.6.4-12,
      *>    2002-GR-14.5.6-4]
      *> accept: {from: 2002}
      *> requires: [A.4.9, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:12.2.5: both clauses of the paragraph, the
      *> classification naming the system default and the collating
      *> sequence two alphabets of literals. AREV has no
      *> ALPHANUMERIC phrase, so it is alphanumeric (§2002:12.2.6.2
      *> SR13).
      *> In AREV the ascending order is C, B, then A with X (ALSO);
      *> in NREV it is the same (§2002:12.2.6.3 GR7k). GR9: they
      *> are the initial sequences, in effect from the first
      *> statement (GR12).
      *> GR11 a) relation conditions: A is greater than B, A equals
      *> X, and N"A" is greater than N"B". b) a condition-name: an
      *> item that holds A has the value X, in each class (a range
      *> with no IN phrase would read a sequence the implementor
      *> defines, §2002:14.6.7 GR2). c) the control break: from A
      *> to X the control item has not changed, from X to B it has,
      *> so the footing is printed once before the last GENERATE
      *> and once by TERMINATE.
      *> Under any usual sequence A is less than B and A and X
      *> differ: each line of the relations has another text, and
      *> the footing is printed once more, before the second
      *> GENERATE ends.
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
           ALPHABET NREV FOR NATIONAL IS N"C" N"B"
               N"A" ALSO N"X".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "OBJSEQ.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-A             PIC X VALUE "A".
           88 A-IS-X       VALUE "X".
       01  W-B             PIC X VALUE "B".
       01  N-A             PIC N VALUE N"A".
           88 N-IS-X       VALUE N"X".
       01  N-B             PIC N VALUE N"B".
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
           IF A-IS-X
               DISPLAY "A HAS THE VALUE X"
           ELSE
               DISPLAY "WRONG: A HAS THE VALUE X"
           END-IF
           IF N-IS-X
               DISPLAY "NATIONAL A HAS THE VALUE X"
           ELSE
               DISPLAY "WRONG: NATIONAL A NOT X"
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
