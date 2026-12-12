      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb339_into_current_record_2023
      *> rules: [GR-13.18.32.4-1, GR-13.18.32.4-2, GR-13.18.43.4-13, GR-13.18.43.4-15, GR-13.18.43.4-16, GR-14.9.30.4-4, GR-14.9.34.4-5]
      *> accept: [85, 2002, 2023]
      *>---
      *> kb/Work PB339 — the sending operand of a READ … INTO / RETURN … INTO
      *> implicit MOVE is THE CURRENT RECORD, not the padded record area.
      *> The 2023 leg.
      *>
      *> ISO §2023:14.9.30.4 GR4b (and its RETURN twin §2023:14.9.34.4 GR5b, word
      *> for word bar one preposition): "The current record is moved from the
      *> record area to the area specified by identifier-1 according to the
      *> rules for the MOVE statement without the CORRESPONDING phrase.  The
      *> size of the current record is determined by rules specified in the
      *> RECORD clause.  If the file description entry contains a RECORD IS
      *> VARYING clause, the implied move is an alphanumeric group move."
      *>
      *> §2023:13.18.43.4 GR16 supplies that size for a FORMAT 2 RECORD clause:
      *> "If the INTO phrase is specified in the READ or RETURN statement,
      *> the number of bytes in the current record that participate as the
      *> sending operands in the implicit MOVE statement is determined by the
      *> following conditions:  a) If data-name-1 is specified, by the content
      *> of the data item referenced by data-name-1.  b) If data-name-1 is not
      *> specified, by the value that would have been moved into the data item
      *> referenced by data-name-1 had data-name-1 been specified."
      *> GR15 has just put the just-read length there, so both arms name the
      *> record's own byte count — never the area's width.
      *>
      *> A LEFT-justified receiver cannot tell the two apart (both space-fill
      *> on the right).  The discriminators below are the JUSTIFIED clause,
      *> whose truncation takes the LEFTMOST characters, and the group-move
      *> designation, which forbids editing.
      *>
      *> EXPECTED VALUES, each derived before it was run:
      *>  A  F holds the 5-byte record "ABCDE" (WS-LEN = 5 at the WRITE, so
      *>     §2023:13.18.43.4 GR13a wrote five bytes).  GR15 restores WS-LEN = 5,
      *>     GR16 a) makes the sender those five bytes.  Receiver X(10)
      *>     JUSTIFIED: §2023:13.18.32.4 GR2 — "the data is aligned at the rightmost
      *>     character position … with … space fill for the leftmost character
      *>     positions" => "     ABCDE".  Sending the 20-byte area instead
      *>     yields ten spaces (that is the defect).
      *>  B  Receiver X(3) JUSTIFIED, sender five bytes: §2023:13.18.32.4 GR1 —
      *>     "the leftmost character positions … of the sending operand shall
      *>     be truncated" => "CDE".  From the padded area it would be three
      *>     spaces.
      *>  C  Receiver X(10) plain: §2023:14.6.8.5 left-aligned, right space fill =>
      *>     "ABCDE     ".  The control leg: identical either way.
      *>  D  Receiver PIC XXBXXBXX (eight character positions).  GR4 b) makes
      *>     the move an alphanumeric GROUP move, and §2023:14.9.25.4 GR4 treats a
      *>     group move "exactly as if it were an alphanumeric to alphanumeric
      *>     elementary move, except that there is no conversion of data from
      *>     one form of internal representation to another", the receiving
      *>     area "filled without consideration for the individual elementary
      *>     or group items" — so NO editing: "ABCDE   ".  Editing the sender
      *>     would give "AB CD E " (or, from the padded area, "AB CD E ").
      *>  E  Receiver X(3) plain: §2023:14.6.8.5 right truncation => "ABC".
      *>  F  GR16 b), the arm with no DEPENDING ON phrase: G has two record
      *>     descriptions and WRITE G-SHORT wrote its own five bytes
      *>     (§2023:13.18.43.4 GR13b.  The sender is still five bytes, so the
      *>     X(10) JUSTIFIED receiver gets "     ABCDE".
      *>  G  RETURN … INTO, §2023:14.9.34.4 GR5b + §2023:13.18.43.4 GR16a: the SD
      *>     released eight bytes "K01PQRST"; receiver X(12) JUSTIFIED =>
      *>     "    K01PQRST".
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB339C4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb339c4f.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS F-ST.
           SELECT G ASSIGN TO "pb339c4g.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS G-ST.
           SELECT SRTF ASSIGN TO "pb339c4s.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 20
              DEPENDING ON WS-LEN.
       01 F-REC PIC X(20).
       FD G RECORD IS VARYING IN SIZE FROM 3 TO 20.
       01 G-LONG PIC X(20).
       01 G-SHORT PIC X(5).
       SD SRTF RECORD IS VARYING IN SIZE FROM 3 TO 20
              DEPENDING ON WS-SLEN.
       01 S-REC.
          05 S-KEY PIC X(3).
          05 S-DATA PIC X(17).
       WORKING-STORAGE SECTION.
       01 F-ST PIC XX.
       01 G-ST PIC XX.
       01 WS-LEN PIC 9(4) VALUE 5.
       01 WS-SLEN PIC 9(4) VALUE 8.
       01 WS-J10 PIC X(10) JUSTIFIED RIGHT.
       01 WS-J3 PIC X(3) JUSTIFIED RIGHT.
       01 WS-P10 PIC X(10).
       01 WS-P3 PIC X(3).
       01 WS-ED PIC XXBXXBXX.
       01 WS-J12 PIC X(12) JUSTIFIED RIGHT.
       01  WS-LEN-E PIC ZZZ9.
       01  WS-SLEN-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN SECTION.
       MAIN-P.
           MOVE 5 TO WS-LEN.
           OPEN OUTPUT F.
           MOVE "ABCDE" TO F-REC.
           WRITE F-REC.
           CLOSE F.
           PERFORM LEG-A.
           PERFORM LEG-B.
           PERFORM LEG-C.
           PERFORM LEG-D.
           PERFORM LEG-E.
           PERFORM LEG-F.
           SORT SRTF ON ASCENDING KEY S-KEY
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P.
           DISPLAY "DONE".
           EXIT PROGRAM.
       LEG-A.
           MOVE 0 TO WS-LEN.
           MOVE ALL "." TO WS-J10.
           OPEN INPUT F.
           READ F INTO WS-J10 AT END DISPLAY "A-ATEND" END-READ.
           CLOSE F.
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY "LEN=" WS-LEN-E.
           DISPLAY "A=[" WS-J10 "]".
       LEG-B.
           MOVE ALL "." TO WS-J3.
           OPEN INPUT F.
           READ F INTO WS-J3 AT END DISPLAY "B-ATEND" END-READ.
           CLOSE F.
           DISPLAY "B=[" WS-J3 "]".
       LEG-C.
           MOVE ALL "." TO WS-P10.
           OPEN INPUT F.
           READ F INTO WS-P10 AT END DISPLAY "C-ATEND" END-READ.
           CLOSE F.
           DISPLAY "C=[" WS-P10 "]".
       LEG-D.
           MOVE ALL "." TO WS-ED.
           OPEN INPUT F.
           READ F INTO WS-ED AT END DISPLAY "D-ATEND" END-READ.
           CLOSE F.
           DISPLAY "D=[" WS-ED "]".
       LEG-E.
           MOVE ALL "." TO WS-P3.
           OPEN INPUT F.
           READ F INTO WS-P3 AT END DISPLAY "E-ATEND" END-READ.
           CLOSE F.
           DISPLAY "E=[" WS-P3 "]".
       LEG-F.
           OPEN OUTPUT G.
           MOVE "ABCDE" TO G-SHORT.
           WRITE G-SHORT.
           CLOSE G.
           MOVE ALL "." TO WS-J10.
           OPEN INPUT G.
           READ G INTO WS-J10 AT END DISPLAY "F-ATEND" END-READ.
           CLOSE G.
           DISPLAY "F=[" WS-J10 "]".
       IN-P SECTION.
       IN-P1.
           MOVE 8 TO WS-SLEN.
           MOVE "K01" TO S-KEY.
           MOVE "PQRST" TO S-DATA.
           RELEASE S-REC.
       OUT-P SECTION.
       OUT-P1.
           MOVE 0 TO WS-SLEN.
           MOVE ALL "." TO WS-J12.
           RETURN SRTF INTO WS-J12
               AT END DISPLAY "G-ATEND"
           END-RETURN.
           MOVE WS-SLEN TO WS-SLEN-E
           DISPLAY "SLEN=" WS-SLEN-E.
           DISPLAY "G=[" WS-J12 "]".
       END PROGRAM PB339C4.
      *>--- test
      *> id: pb339_into_current_record_85
      *> rules: [GR-13.18.32.4-1, GR-13.18.32.4-2, GR-13.18.43.4-16, GR-14.9.30.4-4, 1985-GR-VI.5.6.4-1]
      *> accept: [85]
      *>---
      *> kb/Work PB339 — the sending operand of a READ … INTO / RETURN … INTO
      *> implicit MOVE is THE CURRENT RECORD, not the padded record area.
      *> The 1985 leg.
      *>
      *> ISO §2023:14.9.30.4 GR4b (and its RETURN twin §2023:14.9.34.4 GR5b, word
      *> for word bar one preposition): "The current record is moved from the
      *> record area to the area specified by identifier-1 according to the
      *> rules for the MOVE statement without the CORRESPONDING phrase.  The
      *> size of the current record is determined by rules specified in the
      *> RECORD clause.  If the file description entry contains a RECORD IS
      *> VARYING clause, the implied move is an alphanumeric group move."
      *>
      *> §2023:13.18.43.4 GR16 supplies that size for a FORMAT 2 RECORD clause:
      *> "If the INTO phrase is specified in the READ or RETURN statement,
      *> the number of bytes in the current record that participate as the
      *> sending operands in the implicit MOVE statement is determined by the
      *> following conditions:  a) If data-name-1 is specified, by the content
      *> of the data item referenced by data-name-1.  b) If data-name-1 is not
      *> specified, by the value that would have been moved into the data item
      *> referenced by data-name-1 had data-name-1 been specified."
      *> GR15 has just put the just-read length there, so both arms name the
      *> record's own byte count — never the area's width.
      *>
      *> A LEFT-justified receiver cannot tell the two apart (both space-fill
      *> on the right).  The discriminators below are the JUSTIFIED clause,
      *> whose truncation takes the LEFTMOST characters, and the group-move
      *> designation, which forbids editing.
      *>
      *> EXPECTED VALUES, each derived before it was run:
      *>  A  F holds the 5-byte record "ABCDE" (WS-LEN = 5 at the WRITE, so
      *>     §2023:13.18.43.4 GR13a wrote five bytes).  GR15 restores WS-LEN = 5,
      *>     GR16 a) makes the sender those five bytes.  Receiver X(10)
      *>     JUSTIFIED: §2023:13.18.32.4 GR2 — "the data is aligned at the rightmost
      *>     character position … with … space fill for the leftmost character
      *>     positions" => "     ABCDE".  Sending the 20-byte area instead
      *>     yields ten spaces (that is the defect).
      *>  B  Receiver X(3) JUSTIFIED, sender five bytes: §2023:13.18.32.4 GR1 —
      *>     "the leftmost character positions … of the sending operand shall
      *>     be truncated" => "CDE".  From the padded area it would be three
      *>     spaces.
      *>  C  Receiver X(10) plain: §2023:14.6.8.5 left-aligned, right space fill =>
      *>     "ABCDE     ".  The control leg: identical either way.
      *>  D  Receiver PIC XXBXXBXX (eight character positions).  GR4 b) makes
      *>     the move an alphanumeric GROUP move, and §2023:14.9.25.4 GR4 treats a
      *>     group move "exactly as if it were an alphanumeric to alphanumeric
      *>     elementary move, except that there is no conversion of data from
      *>     one form of internal representation to another", the receiving
      *>     area "filled without consideration for the individual elementary
      *>     or group items" — so NO editing: "ABCDE   ".  Editing the sender
      *>     would give "AB CD E " (or, from the padded area, "AB CD E ").
      *>  E  Receiver X(3) plain: §2023:14.6.8.5 right truncation => "ABC".
      *>  F  GR16 b), the arm with no DEPENDING ON phrase: G has two record
      *>     descriptions and WRITE G-SHORT wrote its own five bytes
      *>     (§2023:13.18.43.4 GR13b.  The sender is still five bytes, so the
      *>     X(10) JUSTIFIED receiver gets "     ABCDE".
      *>  G  RETURN … INTO, §2023:14.9.34.4 GR5b + §2023:13.18.43.4 GR16a: the SD
      *>     released eight bytes "K01PQRST"; receiver X(12) JUSTIFIED =>
      *>     "    K01PQRST".
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB339C1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb339c1f.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS F-ST.
           SELECT G ASSIGN TO "pb339c1g.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS G-ST.
           SELECT SRTF ASSIGN TO "pb339c1s.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 20
              DEPENDING ON WS-LEN.
       01 F-REC PIC X(20).
       FD G RECORD IS VARYING IN SIZE FROM 3 TO 20.
       01 G-LONG PIC X(20).
       01 G-SHORT PIC X(5).
       SD SRTF RECORD IS VARYING IN SIZE FROM 3 TO 20
              DEPENDING ON WS-SLEN.
       01 S-REC.
          05 S-KEY PIC X(3).
          05 S-DATA PIC X(17).
       WORKING-STORAGE SECTION.
       01 F-ST PIC XX.
       01 G-ST PIC XX.
       01 WS-LEN PIC 9(4) VALUE 5.
       01 WS-SLEN PIC 9(4) VALUE 8.
       01 WS-J10 PIC X(10) JUSTIFIED RIGHT.
       01 WS-J3 PIC X(3) JUSTIFIED RIGHT.
       01 WS-P10 PIC X(10).
       01 WS-P3 PIC X(3).
       01 WS-ED PIC XXBXXBXX.
       01 WS-J12 PIC X(12) JUSTIFIED RIGHT.
       01  WS-LEN-E PIC ZZZ9.
       01  WS-SLEN-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN SECTION.
       MAIN-P.
           MOVE 5 TO WS-LEN.
           OPEN OUTPUT F.
           MOVE "ABCDE" TO F-REC.
           WRITE F-REC.
           CLOSE F.
           PERFORM LEG-A.
           PERFORM LEG-B.
           PERFORM LEG-C.
           PERFORM LEG-D.
           PERFORM LEG-E.
           PERFORM LEG-F.
           SORT SRTF ON ASCENDING KEY S-KEY
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P.
           DISPLAY "DONE".
           EXIT PROGRAM.
       LEG-A.
           MOVE 0 TO WS-LEN.
           MOVE ALL "." TO WS-J10.
           OPEN INPUT F.
           READ F INTO WS-J10 AT END DISPLAY "A-ATEND" END-READ.
           CLOSE F.
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY "LEN=" WS-LEN-E.
           DISPLAY "A=[" WS-J10 "]".
       LEG-B.
           MOVE ALL "." TO WS-J3.
           OPEN INPUT F.
           READ F INTO WS-J3 AT END DISPLAY "B-ATEND" END-READ.
           CLOSE F.
           DISPLAY "B=[" WS-J3 "]".
       LEG-C.
           MOVE ALL "." TO WS-P10.
           OPEN INPUT F.
           READ F INTO WS-P10 AT END DISPLAY "C-ATEND" END-READ.
           CLOSE F.
           DISPLAY "C=[" WS-P10 "]".
       LEG-D.
           MOVE ALL "." TO WS-ED.
           OPEN INPUT F.
           READ F INTO WS-ED AT END DISPLAY "D-ATEND" END-READ.
           CLOSE F.
           DISPLAY "D=[" WS-ED "]".
       LEG-E.
           MOVE ALL "." TO WS-P3.
           OPEN INPUT F.
           READ F INTO WS-P3 AT END DISPLAY "E-ATEND" END-READ.
           CLOSE F.
           DISPLAY "E=[" WS-P3 "]".
       LEG-F.
           OPEN OUTPUT G.
           MOVE "ABCDE" TO G-SHORT.
           WRITE G-SHORT.
           CLOSE G.
           MOVE ALL "." TO WS-J10.
           OPEN INPUT G.
           READ G INTO WS-J10 AT END DISPLAY "F-ATEND" END-READ.
           CLOSE G.
           DISPLAY "F=[" WS-J10 "]".
       IN-P SECTION.
       IN-P1.
           MOVE 8 TO WS-SLEN.
           MOVE "K01" TO S-KEY.
           MOVE "PQRST" TO S-DATA.
           RELEASE S-REC.
       OUT-P SECTION.
       OUT-P1.
           MOVE 0 TO WS-SLEN.
           MOVE ALL "." TO WS-J12.
           RETURN SRTF INTO WS-J12
               AT END DISPLAY "G-ATEND"
           END-RETURN.
           MOVE WS-SLEN TO WS-SLEN-E
           DISPLAY "SLEN=" WS-SLEN-E.
           DISPLAY "G=[" WS-J12 "]".
       END PROGRAM PB339C1.
      *>--- test
      *> id: l1c16_justified_omitted_national_boolean
      *> rules: [GR-13.18.32.4-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.32.4 GR3 — JUSTIFIED omitted: standard alignment for
      *>   the
      *> national and boolean categories (the COBOL-2002 categories)
      *> GR3 "When the JUSTIFIED clause is omitted, the standard rules
      *>   for
      *>   aligning data within an elementary item apply (see 14.6.8,
      *>     ...)"
      *>   cite.py: OK  §2023:13.18.32.4 GR3  (General rules)
      *> §2023:14.6.8.5 (national): "aligned at the leftmost character
      *>   position in
      *>   the data item with space fill or truncation to the right"
      *>   cite.py: OK  §2023:14.6.8.5
      *> §2023:14.6.8.6 (boolean): "into the corresponding boolean positions
      *>   of the
      *>   receiving data item, with zero fill or truncation to the
      *>     right"
      *>   cite.py: OK  §2023:14.6.8.6
      *> Contrast (the clause present), GR2 "aligned at the rightmost
      *>   character
      *>   position or boolean position ... with zero fill for the
      *>     leftmost
      *>   boolean positions and space fill for the leftmost character
      *>     positions"
      *>   cite.py: OK  §2023:13.18.32.4 GR2  (General rules)
      *> and GR1 "the leftmost character positions or boolean positions
      *>   of the
      *>   sending operand shall be truncated"
      *>   cite.py: OK  §2023:13.18.32.4 GR1  (General rules)
      *> DERIVATION (receivers are 4 positions):
      *>   N"XY"     -> NL  (omitted) [XY  ]   NJ  (JUST) [  XY]
      *>   N"ABCDEF" -> NL  [ABCD]  (right truncated)   NJ [CDEF] (left)
      *>   B"11"     -> BO  (omitted) [1100]   BJ  (JUST) [0011]
      *>   B"101101" -> BO  [1011]  (right truncated)   BJ [1101] (left)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C16K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NL PIC N(4).
       01 NJ PIC N(4) JUST.
       01 BO PIC 1(4).
       01 BJ PIC 1(4) JUST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE N"XY" TO NL NJ.
           DISPLAY "SHORT NL [" NL "] NJ [" NJ "]".
           MOVE N"ABCDEF" TO NL NJ.
           DISPLAY "LONG  NL [" NL "] NJ [" NJ "]".
           MOVE B"11" TO BO BJ.
           DISPLAY "SHORT BO [" BO "] BJ [" BJ "]".
           MOVE B"101101" TO BO BJ.
           DISPLAY "LONG  BO [" BO "] BJ [" BJ "]".
           GOBACK.
       END PROGRAM L1C16K.
      *>--- test
      *> id: l1c16_justified_spellings
      *> rules: [SR-13.18.32.3-2, GR-13.18.32.4-3, FMT-13.18.32.2, 1985-FMT-VI.5.6.2, 1985-SR-VI.5.6.3-2, 1985-GR-VI.5.6.4-2]
      *> accept: [85]
      *>---
      *> ISO §2023:13.18.32.2 / §2023:13.18.32.3 SR2 / §2023:13.18.32.4 GR3 — every
      *>   spelling
      *> of the JUSTIFIED clause, and its omission, on
      *>   alphanumeric/alphabetic
      *> General format: "{ JUSTIFIED | JUST } RIGHT" (RIGHT not
      *>   underlined:
      *>   optional; the braces require one of JUSTIFIED / JUST)
      *>   cite.py: OK  §2023:13.18.32.2   (General format)
      *> SR2 "JUST is an abbreviation for JUSTIFIED."
      *>   cite.py: OK  §2023:13.18.32.3 SR2  (Syntax rules)
      *> GR3 "When the JUSTIFIED clause is omitted, the standard rules
      *>   for
      *>   aligning data within an elementary item apply (see 14.6.8,
      *>     ...)"
      *>   cite.py: OK  §2023:13.18.32.4 GR3  (General rules)
      *> §2023:14.6.8.5: "aligned at the leftmost character position in the
      *>   data item
      *>   with space fill or truncation to the right"
      *>   cite.py: OK  §2023:14.6.8.5
      *> GR2 (JUSTIFIED, receiver larger): "aligned at the rightmost
      *>   character
      *>   position ... space fill for the leftmost character positions"
      *>   cite.py: OK  §2023:13.18.32.4 GR2  (General rules)
      *> GR1 (JUSTIFIED, sender larger): "the leftmost character
      *>   positions ...
      *>   of the sending operand shall be truncated"
      *>   cite.py: OK  §2023:13.18.32.4 GR1  (General rules)
      *> DERIVATION. J1 JUST, J2 JUSTIFIED, J3 JUSTIFIED RIGHT, J4 JUST
      *>   RIGHT
      *> are the four arms of the format; by SR2 all four mean the one
      *>   clause,
      *> so each behaves per GR1/GR2. N5, N6 omit the clause, so GR3
      *>   sends them
      *> to §2023:14.6.8.5 (left alignment, right fill/truncation).
      *>   MOVE "AB" (2 chars) to 5-char items:
      *>     J1..J4 -> GR2 right-aligned, 3 leading spaces  -> [   AB]
      *>     N5, N6 -> §2023:14.6.8.5 left-aligned, 3 trailing   -> [AB   ]
      *>   MOVE "ABCDEFG" (7 chars) to 5-char items:
      *>     J1..J3 -> GR1 leftmost 2 truncated             -> [CDEFG]
      *>     N5     -> §2023:14.6.8.5 truncation to the right    -> [ABCDE]
      *>   MOVE "ABCDEFG" to J4/N6 (alphabetic): J4 [CDEFG], N6 [ABCDE].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C16J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 J1 PIC X(5) JUST.
       01 J2 PIC X(5) JUSTIFIED.
       01 J3 PIC X(5) JUSTIFIED RIGHT.
       01 J4 PIC A(5) JUST RIGHT.
       01 N5 PIC X(5).
       01 N6 PIC A(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO J1 J2 J3 J4 N5 N6.
           DISPLAY "SHORT J1 [" J1 "] J2 [" J2 "] J3 [" J3 "]".
           DISPLAY "SHORT J4 [" J4 "] N5 [" N5 "] N6 [" N6 "]".
           MOVE "ABCDEFG" TO J1 J2 J3 J4 N5 N6.
           DISPLAY "LONG  J1 [" J1 "] J2 [" J2 "] J3 [" J3 "]".
           DISPLAY "LONG  J4 [" J4 "] N5 [" N5 "] N6 [" N6 "]".
           EXIT PROGRAM.
       END PROGRAM L1C16J.
