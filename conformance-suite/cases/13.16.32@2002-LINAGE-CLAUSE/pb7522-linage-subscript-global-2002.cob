      *>--- conformance-case
      *> id: pb7522-linage-subscript-global-2002
      *> rules: [2002-GR-13.16.32.3-6, 2002-SR-13.16.32.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7522 - a GLOBAL file whose LINAGE operand is a
      *> subscripted table element, written by a contained program. The
      *> operand is read "at the following times when the indicated
      *> statement references the associated file" (cite.py --check
      *> "§2002:13.16.32.3 GR6b" -> OK), so the contained program's
      *> overflowing WRITE reads LN (I) in the element that declares
      *> them; I is not GLOBAL and is still the subscript the clause
      *> names.
      *> DERIVATION. As pb7522-linage-varying-subscript-2002: the
      *> OPEN OUTPUT reads LN (1) = 3, each overflow reads LN (2) = 5;
      *> LINAGE-COUNTER after each WRITE 02 03 01 02 03 04 05 01 02.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINGO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "P7522LG.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT IS GLOBAL LINAGE IS LN (I) LINES.
       01  PR PIC X(10).
       WORKING-STORAGE SECTION.
       01  LNS GLOBAL.
           05 LN PIC 9(2) OCCURS 2 TIMES.
       01  I  PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           MOVE 3 TO LN (1)
           MOVE 5 TO LN (2)
           OPEN OUTPUT PRT
           MOVE 2 TO I
           CALL "INNER"
           CLOSE PRT
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K  PIC 99.
       PROCEDURE DIVISION.
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 9
               WRITE PR FROM K
               DISPLAY LINAGE-COUNTER " " WITH NO ADVANCING
           END-PERFORM
           DISPLAY "."
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM LINGO.
