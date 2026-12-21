      *>--- conformance-case
      *> id: pb7510-file-status-subscript-bound-2002
      *> rules: [2002-GR-12.3.4.7.3-1, 2002-GR-8.4.1.2.3-2, 2002-GR-14.5.12.1.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB7510 - a FILE STATUS subscript read at run time is
      *> range-tested like any other subscript when the input-output
      *> statement stores the I-O status into the element it names.
      *> §2002:8.4.1.2.3 GR2: if the value of the subscript is "greater
      *> than the highest permissible occurrence number, the
      *> EC-BOUND-SUBSCRIPT exception condition is set to exist".
      *> EC-BOUND-SUBSCRIPT is fatal (§2002:14.5.12.1.5 Table 14), and
      *> §2002:14.5.12.1.2 GR2: with checking enabled and an applicable
      *> USE statement "the associated declarative is executed. If
      *> execution of the declarative completes normally the execution
      *> of the run unit is terminated abnormally".
      *> cite.py: OK  §2002:8.4.1.2.3 GR2, §2002:14.5.12.1.2 GR2
      *>
      *> Derived. OPEN OUTPUT with J = 2 stores "00" in FS (2):
      *> OPEN --00--. The WRITE with J = 4 stores its status into
      *> FS (4), and FS has 3 occurrences: EC-BOUND-SUBSCRIPT exists,
      *> the declarative displays BOUND and the exception-name
      *> (§2002:15.28 EXCEPTION-STATUS), and the run unit ends, so
      *> NOT REACHED is never displayed.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7510FB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb7510-file-status-bound.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS (J).
       DATA DIVISION.
       FILE SECTION.
       FD  SQF.
       01  SQ-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS-TAB.
           05  FS PIC XX OCCURS 3 TIMES.
       01  J  PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BOUND-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       BOUND-PARA.
           DISPLAY "BOUND " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           MOVE ALL "-" TO FS-TAB
           OPEN OUTPUT SQF
           DISPLAY "OPEN " FS-TAB
           MOVE 4 TO J
           MOVE "ABCD" TO SQ-REC
           WRITE SQ-REC
           DISPLAY "NOT REACHED " FS-TAB
           STOP RUN.
