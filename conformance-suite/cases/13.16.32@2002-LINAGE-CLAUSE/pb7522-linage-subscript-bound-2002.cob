      *>--- conformance-case
      *> id: pb7522-linage-subscript-bound-2002
      *> rules: [2002-GR-13.16.32.3-6, 2002-GR-8.4.1.2.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7522 - a LINAGE operand's subscript is range-tested
      *> only where the operand is read (cite.py --check
      *> "§2002:13.16.32.3 GR6b" -> OK): a WRITE that neither advances
      *> to a page nor overflows does not reference it, so an
      *> out-of-range subscript raises nothing there. The overflowing
      *> WRITE reads it (OK §2002:13.16.32.3 GR6b.3), and a subscript
      *> "greater than the highest permissible occurrence number" sets
      *> EC-BOUND-SUBSCRIPT (OK §2002:8.4.1.2.3 GR2), a fatal
      *> condition: the declarative runs and the run unit ends
      *> (§2002:14.5.12.1.2 GR2).
      *> DERIVATION. I = 1 at the OPEN OUTPUT: a 3-line page. I = 9
      *> after it (LN has 2 occurrences). WRITE 1 and WRITE 2 reach
      *> lines 2 and 3 and read no operand; WRITE 3 overflows, reads
      *> LN (9): BOUND, and NOT REACHED is never displayed.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7522LB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "P7522LB.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT LINAGE IS LN (I) LINES.
       01  PR PIC X(10).
       WORKING-STORAGE SECTION.
       01  LNS.
           05 LN PIC 9(2) OCCURS 2 TIMES.
       01  I  PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BOUND-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       BOUND-PARA.
           DISPLAY "BOUND " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           MOVE 3 TO LN (1)
           MOVE 5 TO LN (2)
           OPEN OUTPUT PRT
           MOVE 9 TO I
           WRITE PR FROM "ONE"
           DISPLAY "WRITE 1 " LINAGE-COUNTER
           WRITE PR FROM "TWO"
           DISPLAY "WRITE 2 " LINAGE-COUNTER
           WRITE PR FROM "THREE"
           DISPLAY "NOT REACHED"
           STOP RUN.
