      *>--- conformance-case
      *> id: pb1023_write_advancing_count
      *> rules: [SR-14.9.51.3-14, SR-14.9.51.3-15, 1985-SR-VII.4.7.3-4,
      *>    2014-GR-14.9.47.3-22, 2014-GR-13.18.34.3-7,
      *>     1985-GR-VII.3.7.4-9, 1985-GR-VII.4.7.4-16]
      *> accept: [85, 2002, 2014]
      *> requires: [A.3-23, A.3-37, A.4.11]
      *> source-format: fixed
      *>---
      *> kb/Work PB6904: portable. N-PACK was USAGE COMP-3, which the
      *> 1985 USAGE format does not list (§1985:VI.5.14.2); it is now
      *> PACKED-DECIMAL, "a radix of 10 is used to represent a
      *> numeric item" (§1985:VI.5.14.4 GR9), and only its value, 1,
      *> is read.
      *> Every line follows from the 1985 text: the counter is
      *> "automatically set to one at the time an OPEN statement with
      *> the OUTPUT phrase" (§1985:VII.3.7.4 GR9d), and with ADVANCING
      *> "the LINAGE-COUNTER is incremented by integer-1 or the value of
      *> the data item referenced by identifier-2" (§1985:VII.3.7.4
      *> GR9c.2):
      *> OPEN 1; +3 (N-DISP) 4; +0 (literal zero; "Integer-1 may be
      *> positive or zero", §1985:VII.4.7.3 SR5) 4; +2 (N-BIN) 6; +1
      *> (N-PACK) 7. "Identifier-2 must reference an integer data item"
      *> (§1985:VII.4.7.3 SR4): each of the three is one. LINAGE 20 is
      *> never reached, and each value is shown through ZZ9.
      *> kb/Work PB1023 - the WRITE ... ADVANCING count, both of its
      *> alternatives at their admitted shapes. ISO 14.9.51.3 SR14:
      *> "Identifier-2 shall reference an integer data item." SR15:
      *> "Integer-1 shall be positive or zero." The screen that now
      *> refuses a PIC X or PIC 9V9 identifier-2 and a 1.5 / "2" / -1
      *> integer-1 (COBOL2365, negative/pb1023-write-advancing-count)
      *> must admit every integer USAGE and the zero count.
      *> Expected values: 13.18.34.4 GR7 - "the LINAGE-COUNTER is
      *> incremented by the value of the integer specified in the
      *> ADVANCING phrase or the contents of the data item referenced by
      *> the identifier specified in the ADVANCING phrase", and "set to
      *> one at the time an OPEN statement with the OUTPUT phrase is
      *> executed". So: OPEN -> 1; +3 (DISPLAY integer) -> 4; +0
      *> (integer-1 zero) -> 4; +2 (signed BINARY) -> 6; +1 (PACKED)
      *> -> 7. The page (LINAGE 20) is never exceeded.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1023AC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb1023ac.prt".
       DATA DIVISION.
       FILE SECTION.
       FD PRTF LINAGE IS 20 LINES.
       01 PR PIC X(5).
       WORKING-STORAGE SECTION.
       01 N-DISP PIC 9 VALUE 3.
       01 N-BIN PIC S9(4) COMP VALUE 2.
       01 N-PACK PIC 9(3) PACKED-DECIMAL VALUE 1.
       01 LC PIC 9(3).
       01  LC-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRTF.
           MOVE LINAGE-COUNTER TO LC.
           MOVE LC TO LC-E
           DISPLAY "OPEN LC=" LC-E.
           MOVE "LINE1" TO PR.
           WRITE PR AFTER ADVANCING N-DISP LINES.
           MOVE LINAGE-COUNTER TO LC.
           MOVE LC TO LC-E
           DISPLAY "DISPLAY-ITEM LC=" LC-E.
           WRITE PR AFTER ADVANCING 0 LINES.
           MOVE LINAGE-COUNTER TO LC.
           MOVE LC TO LC-E
           DISPLAY "ZERO-LITERAL LC=" LC-E.
           WRITE PR BEFORE ADVANCING N-BIN LINES.
           MOVE LINAGE-COUNTER TO LC.
           MOVE LC TO LC-E
           DISPLAY "BINARY-ITEM LC=" LC-E.
           WRITE PR AFTER ADVANCING N-PACK LINE.
           MOVE LINAGE-COUNTER TO LC.
           MOVE LC TO LC-E
           DISPLAY "PACKED-ITEM LC=" LC-E.
           CLOSE PRTF.
           STOP RUN.
