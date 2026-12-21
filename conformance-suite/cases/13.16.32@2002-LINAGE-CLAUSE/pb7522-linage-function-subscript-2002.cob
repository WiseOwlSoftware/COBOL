      *>--- conformance-case
      *> id: pb7522-linage-function-subscript-2002
      *> rules: [2002-GR-13.16.32.3-6, 2002-SR-13.16.32.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7522 - the clause's subscript is written as a
      *> function-identifier, FUNCTION MOD (V, 10), where the source
      *> test writes V. A subscript is an arithmetic expression
      *> (§2002:8.4.1.2.1), and an arithmetic expression may be an
      *> identifier referencing a numeric data item (§2002:8.8.1 p1),
      *> which a numeric function-identifier is. The subscript is
      *> evaluated where the clause identifies its operand, each time,
      *> as the data-name V was: V holds one digit, so MOD (V, 10) is V
      *> and every line below is the source test's.
      *> cite.py: OK  §2002:8.4.1.2.1, §2002:8.8.1 p1
      *>
      *> kb/Work PB7522 - at COBOL-2002 a LINAGE operand may be a table
      *> element with any subscript: "Data-name-1 ... may be qualified
      *> and shall reference elementary unsigned numeric integer data
      *> items" (§2002:13.16.32.2 SR1) refuses no subscript. Its value
      *> is read only "at the following times when the indicated
      *> statement references the associated file" (cite.py --check
      *> "§2002:13.16.32.3 GR6b" -> OK): "At the completion of an OPEN
      *> statement with the OUTPUT phrase" (OK GR6b.1) and "During the
      *> execution of a WRITE statement that causes a page overflow
      *> condition" (OK GR6b.3); a value read "applies to the next
      *> logical page" (OK §2002:13.16.32.3 GR6). The subscript is
      *> evaluated each time the item is read (§2002:14.5.4).
      *> DERIVATION. LN (1) = 3, LN (2) = 5, I = 1 at the OPEN OUTPUT,
      *> so the first page has 3 lines; I = 2 from then on. Each WRITE
      *> advances one line: LINAGE-COUNTER 2, 3; the third WRITE
      *> overflows, the page size is read again as LN (2) = 5, and the
      *> record is written on line 1 of the new page: 1, 2, 3, 4, 5;
      *> the eighth overflows again: 1, 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7522LV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "P7522LV.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT LINAGE IS LN (FUNCTION MOD (I, 10)) LINES.
       01  PR PIC X(10).
       WORKING-STORAGE SECTION.
       01  LNS.
           05 LN PIC 9(2) OCCURS 2 TIMES.
       01  I  PIC 9 VALUE 1.
       01  K  PIC 99.
       PROCEDURE DIVISION.
           MOVE 3 TO LN (1)
           MOVE 5 TO LN (2)
           OPEN OUTPUT PRT
           MOVE 2 TO I
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 9
               MOVE K TO PR
               WRITE PR
               DISPLAY "WRITE " K " LINAGE-COUNTER " LINAGE-COUNTER
           END-PERFORM
           CLOSE PRT
           STOP RUN.
