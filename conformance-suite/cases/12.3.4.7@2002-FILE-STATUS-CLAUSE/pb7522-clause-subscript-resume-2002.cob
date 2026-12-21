      *>--- conformance-case
      *> id: pb7522-clause-subscript-resume-2002
      *> rules: [2002-GR-12.3.4.7.3-1, 2002-GR-8.4.1.2.3-1,
      *>    2002-GR-13.16.36.3-7, 2002-GR-14.8.31.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7522 - a clause operand's subscript written as an
      *> arithmetic expression is evaluated where the clause identifies
      *> its operand, inside the statement that does, so an exception
      *> condition its evaluation raises is raised in that statement,
      *> and a RESUME AT NEXT STATEMENT continues after it.
      *> §2002:8.4.1.2.3 GR1b: "If the evaluation of
      *> arithmetic-expression-1 does not result in an integer, the
      *> EC-BOUND-SUBSCRIPT exception condition is set to exist", and
      *> §2002:14.8.31.3 GR2: "control is transferred to an implicit
      *> CONTINUE statement that immediately follows the end of the
      *> statement that was executing when control was transferred to
      *> the declarative".
      *> cite.py: OK  §2002:8.4.1.2.3 GR1b, §2002:14.8.31.3 GR2
      *>
      *> Derived. FILE STATUS IS FS (N / 2): OPEN OUTPUT with N = 2
      *> stores "00" in FS (1): OPEN 00--. WRITE with N = 3 writes the
      *> record, and the status store's subscript 3 / 2 is no integer:
      *> EC-BOUND-SUBSCRIPT is raised in the WRITE, its declarative
      *> displays BOUND and the name, RESUME continues after the WRITE,
      *> and no element was stored: WRITE 00--. CLOSE with N = 4 stores
      *> "00" in FS (2): CLOSE 0000. E OCCURS DEPENDING ON CNT (N / 2),
      *> CNT (1) = 2 and CNT (2) = 3: with N = 2 the length of T is
      *> 2 + 2 = 4 and with N = 4 it is 2 + 3 = 5 (§2002:13.16.36.3 GR7,
      *> the count read at each reference): LEN 04, LEN 05. With N = 3
      *> the reference to T evaluates 3 / 2 and raises EC-BOUND-SUBSCRIPT
      *> in the MOVE, which RESUME leaves before it stores: LEN 00.
      *> cite.py: OK  §2002:13.16.36.3 GR7
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7522RS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb7522-resume.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS (N / 2).
       DATA DIVISION.
       FILE SECTION.
       FD  SQF.
       01  SQ-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS-TAB.
           05  FS PIC XX OCCURS 2 TIMES.
       01  N  PIC 9 VALUE 2.
       01  L  PIC 99 VALUE 0.
       01  T.
           05  CNT PIC 9 OCCURS 2 TIMES.
           05  E PIC X OCCURS 1 TO 4 TIMES DEPENDING ON CNT (N / 2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       BOUND-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       BOUND-PARA.
           DISPLAY "BOUND " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           MOVE ALL "-" TO FS-TAB
           OPEN OUTPUT SQF
           DISPLAY "OPEN " FS-TAB
           MOVE 3 TO N
           MOVE "AAAA" TO SQ-REC
           WRITE SQ-REC
           DISPLAY "WRITE " FS-TAB
           MOVE 4 TO N
           CLOSE SQF
           DISPLAY "CLOSE " FS-TAB
           MOVE 2 TO CNT (1)
           MOVE 3 TO CNT (2)
           MOVE 2 TO N
           MOVE FUNCTION LENGTH (T) TO L
           DISPLAY "LEN " L
           MOVE 4 TO N
           MOVE FUNCTION LENGTH (T) TO L
           DISPLAY "LEN " L
           MOVE 0 TO L
           MOVE 3 TO N
           MOVE FUNCTION LENGTH (T) TO L
           DISPLAY "LEN " L
           STOP RUN.
