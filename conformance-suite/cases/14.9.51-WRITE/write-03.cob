      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5412-write-from-same-area-peer-record
      *> rules: [GR-14.9.51.4-5]
      *> portable: unverified
      *>---
      *> kb/Work PB5412 - 1985:VII.4.7.3 SR1: "Record-name-1 and identifier-1
      *>   must not reference the same storage area." With SAME AREA FOR F1
      *>   F2, "The area being shared includes all storage areas assigned
      *>   to the files" (1985:VII.2.13.4 GR1), so F2's record R2 is F1's
      *>   storage; refused COBOL6827 at 85 and 2002, as a SAME RECORD
      *>   AREA peer's record already is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5412N5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB5412N5.DAT".
           SELECT F2 ASSIGN TO "PB5412N5.OTH".
       I-O-CONTROL.
           SAME AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       FD  F2.
       01  R2 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           WRITE R1 FROM R2.
           CLOSE F1.
           STOP RUN.
      *>--- test
      *> id: pb5412_from_part_of_the_record_area
      *> rules: [GR-14.9.51.4-5]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5412 - the LEGAL side of 1985:VII.4.7.3 SR1 ("Record-
      *>   name-1 and identifier-1 must not reference the same storage
      *>   area"): each FROM operand below names PART of the record area
      *>   or a storage the compiler cannot place as the whole of it, so
      *>   none is "the same storage area" and every WRITE compiles at
      *>   every edition: a slice shorter than the record (1:5), a slice
      *>   starting past its first position (2:), a slice whose length
      *>   is a run-time quantity (1:L), one occurrence of a table of
      *>   two, an alias of a part (66 without and with THROUGH), and a
      *>   Working-Storage item. The refused side is the six
      *>   pb5412-* negatives.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5412P1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB5412P1.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1.
           05 R1-A PIC X(4).
           05 R1-B PIC X(3).
           05 R1-C PIC X(3).
       66  R1-HALF RENAMES R1-A.
       66  R1-PART RENAMES R1-A THRU R1-B.
       01  R1-T.
           05 R1-E PIC X(5) OCCURS 2 TIMES.
       WORKING-STORAGE SECTION.
       01  L PIC 99 VALUE 10.
       01  W PIC X(10) VALUE "ABCDEFGHIJ".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           MOVE W TO R1.
           WRITE R1 FROM R1 (1:5).
           WRITE R1 FROM R1 (2:).
           WRITE R1 FROM R1 (1:L).
           WRITE R1 FROM R1-E (1).
           WRITE R1 FROM R1-HALF.
           WRITE R1 FROM R1-PART.
           WRITE R1 FROM W.
           CLOSE F1.
           DISPLAY "WRITE FROM PART OK".
           EXIT PROGRAM.
       END PROGRAM PB5412P1.
      *>--- test
      *> id: pb5579_write_file_from_own_record
      *> rules: [GR-14.9.51.4-7]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5579 - §2023:14.9.51.4 GR7 "For a WRITE statement with the FILE phrase in which identifier-1 references
      *> a record description entry that is associated with file-name-1, then the result of execution of the WRITE
      *> statement is equivalent to the result of execution of WRITE record-name-1, where record-name-1 is identified by
      *> identifier-1." The file has two records, R1 (10 characters) and R2 (4), sharing the record area (§2023:13.18.33.4
      *> GR3), and each is 10 bytes on the file (RECORD CONTAINS 10). R1 holds "REC1-ABCDE"; R2 redefines its first four
      *> positions. WRITE FILE F FROM R2 therefore writes what WRITE R2 does: the record area's first 10 positions, which
      *> are "REC1-ABCDE" (the bytes past R2 are the area's content, §2023:14.9.51.4 GR13 leaves them to the implementor and
      *> docs/conformance D-WRT1 states the area). EXPECTED: both records read back "REC1-ABCDE".
      *> COBOL-2002 states the same rules: §2002:14.8.47.3 GR12 (WRITE)
      *> and §2002:14.8.33.3 GR15 (REWRITE), 2002 Annex B.2 items 68, 48.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5579OR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb5579or.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD CONTAINS 10 CHARACTERS.
       01 R1 PIC X(10).
       01 R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 BUF PIC X(10).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE "REC1-ABCDE" TO R1.
           WRITE FILE F FROM R2.
           DISPLAY "R2 " FS.
           WRITE FILE F FROM R1.
           DISPLAY "R1 " FS.
           CLOSE F.
           OPEN INPUT F.
           READ F INTO BUF.
           DISPLAY FS " [" BUF "]".
           READ F INTO BUF.
           DISPLAY FS " [" BUF "]".
           CLOSE F.
           GOBACK.
       END PROGRAM PB5579OR.
      *>--- test
      *> id: pb5579-write-file-numeric-function
      *> rules: [SR-14.9.51.3-10, 2002-SR-14.8.47.2-10]
      *> portable: unverified
      *>---
      *> kb/Work PB5579 - §2002:14.8.47.2 SR10 "If identifier-1 references an intrinsic function and the FILE phrase is
      *> specified, identifier-1 shall reference an alphanumeric or national function." FUNCTION LENGTH is numeric. Expected: COBOL1914.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5579N07.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5579N07.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       WORKING-STORAGE SECTION.
       01 W10 PIC X(10) VALUE "EXACT-TEN!".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           WRITE FILE F FROM FUNCTION LENGTH(W10).
           CLOSE F.
           STOP RUN.
      *>--- test
      *> id: pb5579-write-file-report-file
      *> rules: [SR-14.9.51.3-12]
      *> portable: unverified
      *>---
      *> kb/Work PB5579 - §2002:14.8.47.2 SR12 "The file description entry associated with the write file shall not contain
      *> the REPORT clause" (§2023:14.9.51.3 SR12): WRITE FILE names a report file. Expected: COBOL2577.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5579R01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5579R01.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT RPF ASSIGN TO "r.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       FD RPF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 W10 PIC X(10) VALUE "EXACT-TEN!".
       REPORT SECTION.
       RD RPT.
       01 LN TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN.
           WRITE FILE RPF FROM W10.
           STOP RUN.
      *>--- test
      *> id: pb5579-write-file-sort-merge-file
      *> rules: [SR-14.9.51.3-12, 2002-SR-13.3.5.2-3, 2002-SR-13.3.5.2-4, SR-13.4.6.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5579 - §2002:13.3.5.2 SR3 "File-name-1 shall not be specified in an input-output statement" and SR4 "A
      *> record description entry associated with file-name-1 shall not be specified in an input-output statement other than
      *> following the word FROM or the word INTO" (the sort-merge file description entry): WRITE FILE S and WRITE RS are
      *> both refused. Expected: COBOL1692.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5579N13.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5579N13.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT S ASSIGN TO "P5579N13s.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       SD S.
       01 RS PIC X(10).
       WORKING-STORAGE SECTION.
       01 W10 PIC X(10) VALUE "EXACT-TEN!".
       PROCEDURE DIVISION.
       MAIN.
           WRITE FILE S FROM W10.
           WRITE RS FROM W10.
           STOP RUN.
      *>--- test
      *> id: pb1023-write-advancing-count
      *> rules: [SR-14.9.51.3-14, SR-14.9.51.3-15]
      *> portable: unverified
      *>---
      *> kb/Work PB1023 - the WRITE ... ADVANCING count outside both of
      *> its alternatives. ISO 14.9.51.3 SR14: "Identifier-2 shall
      *> reference an integer data item." SR15: "Integer-1 shall be
      *> positive or zero." Each statement below compiled clean before
      *> PB1023: the PIC X item holding "2" advanced two lines, the PIC
      *> 9V9 item holding 1.5 advanced one, and the three literals are
      *> not unsigned integer literals (8.3.3.3.2: "An integer literal
      *> is a fixed-point numeric literal that contains no decimal
      *> point"). The rules are the same at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1023NG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb1023ng.prt".
       DATA DIVISION.
       FILE SECTION.
       FD PRTF.
       01 PR PIC X(5).
       WORKING-STORAGE SECTION.
       01 N-X PIC X VALUE "2".
       01 N-V PIC 9V9 VALUE 1.5.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRTF.
           MOVE "LINE1" TO PR.
           WRITE PR AFTER ADVANCING N-X LINES.
           WRITE PR AFTER ADVANCING N-V LINES.
           WRITE PR AFTER ADVANCING 1.5 LINES.
           WRITE PR AFTER ADVANCING "2" LINES.
           WRITE PR AFTER ADVANCING -1 LINES.
           CLOSE PRTF.
           STOP RUN.
      *>--- test
      *> id: pb1023_write_advancing_count
      *> rules: [SR-14.9.51.3-14, SR-14.9.51.3-15, 1985-SR-VII.4.7.3-4]
      *> accept: [85]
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
           EXIT PROGRAM.
       END PROGRAM PB1023AC.
      *>--- test
      *> id: pb5805-write-advancing-plus-sign
      *> rules: [SR-14.9.51.3-15]
      *> portable: unverified
      *>---
      *> kb/Work PB5805. §2023:5.5: "When the term 'integer-n' (n = 1,
      *> 2, ...) is used in a general format and associated rules, it
      *> refers to a fixed-point integer literal that shall be unsigned
      *> and nonzero unless otherwise specified in the associated
      *> rules." §2023:14.9.51.3 SR15: "Integer-1 shall be positive or
      *> zero." SR15 lifts the nonzero default only; integer-1 stays
      *> unsigned, so '+3' below is refused although its value is
      *> positive; a compiler that judges the value alone accepts it
      *> and fails. Refused with COBOL7737, the one integer-n screen
      *> (kb/Work PB6021; 2014: §2014:5.5 and §2014:14.9.47.2 SR15,
      *> the same words).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5805B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5805b.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           MOVE "X" TO R1.
           WRITE R1 AFTER ADVANCING +3 LINES.
           CLOSE F1.
           STOP RUN.
      *>--- test
      *> id: pb578-write-advancing-page-at-and-not-eop
      *> rules: [SR-14.9.51.3-18]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.51.3 SR18: "The phrases ADVANCING PAGE and END-OF-PAGE shall not both be specified in a
      *> single WRITE statement." The END-OF-PAGE phrase is GR27 b)'s imperative-statement-1 (the AT phrase);
      *> SR19 names it and the NOT END-OF-PAGE phrase separately, so a NOT-only phrase beside ADVANCING PAGE
      *> is legal (conformance-suite/cases/8.4.3.14-LINAGE-COUNTER/pb578_advancing_page_overflow_85.cob) -- but the PAIR still carries the
      *> END-OF-PAGE phrase, and writing NOT END-OF-PAGE next to it does not lift SR18. Rejected at every
      *> edition (COBOL0861); kb/Work PB578.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB578NEG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "pb578neg.prt".
       DATA DIVISION.
       FILE SECTION.
       FD LPF LINAGE IS 4 LINES.
       01 P-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LPF.
           MOVE "AAAA" TO P-REC.
           WRITE P-REC AFTER ADVANCING PAGE
               AT END-OF-PAGE DISPLAY "EOP"
               NOT AT END-OF-PAGE DISPLAY "NOT-EOP"
           END-WRITE.
           CLOSE LPF.
           STOP RUN.
      *>--- test
      *> id: l1c37_write_eop_spelling
      *> rules: [SR-14.9.51.3-20, 1985-SR-VII.4.7.3-9]
      *> accept: [85]
      *>---
      *> ISO §2023:14.9.51.3 SR20 — EOP and END-OF-PAGE are equivalent
      *> Rule: "The words END-OF-PAGE and EOP are equivalent."
      *>   cite.py --check 14.9.51.3 "The words END-OF-PAGE and EOP
      *>   are equivalent" -> OK  §2023:14.9.51.3 SR20  (Syntax rules)
      *> Supporting rules (cite.py mislabels list items, PB1554; the
      *> numbers below were re-read from specs/ISO_COBOL_2023.md):
      *>   cite.py --check 14.9.51.4 "If the END-OF-PAGE phrase is
      *>   specified, control is transferred to imperative-statement-1"
      *>   -> OK  §2023:14.9.51.4 GR27b
      *>   cite.py --check 14.9.51.4 "control is transferred to
      *>   imperative-statement-2 of the NOT END-OF-PAGE phrase"
      *>   -> OK  §2023:14.9.51.4 GR28
      *>   cite.py --check 14.9.51.4 "This occurs when the associated
      *>   LINAGE-COUNTER is equal to or exceeds the current value of
      *>   the footing start and is less than the page size"
      *>   -> OK  §2023:14.9.51.4 GR26b
      *>   cite.py --check 13.18.34.4 "The value of LINAGE-COUNTER is
      *>   automatically set to one at the time an OPEN statement with
      *>   the OUTPUT phrase is executed for the associated file"
      *>   -> OK  §2023:13.18.34.4 GR7d  (cite.py prints "7) a)")
      *>   cite.py --check 13.18.34.4 "When the ADVANCING phrase of the
      *>   WRITE statement is not specified, the LINAGE-COUNTER is
      *>   incremented by the value one"
      *>   -> OK  §2023:13.18.34.4 GR7c.3  (cite.py prints "7) a)")
      *> DERIVATION. LINAGE 5 WITH FOOTING AT 3: OPEN OUTPUT sets the
      *> counter to 1; each WRITE (no ADVANCING) adds one. The counter
      *> never reaches the page size 5, so only GR26 b) can raise EOP
      *> (no page-size boundary question arises).
      *>   W1 -> 2: 2 < footing 3, no EOP; NOT phrase (spelled EOP)
      *>         runs (GR28)                         -> "W1 NOT 2"
      *>   W2 -> 3: 3 >= 3 and < 5, EOP; AT phrase (spelled EOP) runs
      *>         (GR27 b))                           -> "W2 AT 3"
      *>   W3 -> 4: EOP; AT phrase (spelled EOP, NOT spelled EOP)
      *>                                             -> "W3 AT 4"
      *> LINAGE-COUNTER's size is implementor-defined, so it is MOVEd
      *> to a PIC 9 item before display.
      *> Each statement mixes the two spellings, so an implementation
      *> that did not treat EOP as END-OF-PAGE rejects the program or
      *> routes a phrase to the wrong branch.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C37A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "L1C37A.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD PRTF LINAGE IS 5 LINES WITH FOOTING AT 3.
       01 PREC PIC X(8).
       WORKING-STORAGE SECTION.
       01 LC PIC 9.
       01  LC-E PIC X.
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT PRTF
           MOVE "LINE1" TO PREC
           WRITE PREC
               AT END-OF-PAGE
                   MOVE LINAGE-COUNTER TO LC
                   MOVE LC TO LC-E
                   DISPLAY "W1 AT " LC-E
               NOT AT EOP
                   MOVE LINAGE-COUNTER TO LC
                   MOVE LC TO LC-E
                   DISPLAY "W1 NOT " LC-E
           END-WRITE
           MOVE "LINE2" TO PREC
           WRITE PREC
               AT EOP
                   MOVE LINAGE-COUNTER TO LC
                   MOVE LC TO LC-E
                   DISPLAY "W2 AT " LC-E
               NOT AT END-OF-PAGE
                   MOVE LINAGE-COUNTER TO LC
                   MOVE LC TO LC-E
                   DISPLAY "W2 NOT " LC-E
           END-WRITE
           MOVE "LINE3" TO PREC
           WRITE PREC
               AT EOP
                   MOVE LINAGE-COUNTER TO LC
                   MOVE LC TO LC-E
                   DISPLAY "W3 AT " LC-E
               NOT EOP
                   MOVE LINAGE-COUNTER TO LC
                   MOVE LC TO LC-E
                   DISPLAY "W3 NOT " LC-E
           END-WRITE
           CLOSE PRTF
           EXIT PROGRAM.
       END PROGRAM L1C37A.
      *>--- test
      *> id: pb6752-seq-status-refused
      *> rules: [SR-14.9.51.3-21]
      *> portable: unverified
      *>---
      *> kb/Work PB6752 - the control of the 85 tests of this folder
      *> named pb6752-*-write-rewrite-status: the same WRITE of a
      *> global record under an FD with no GLOBAL clause, with FILE
      *> STATUS, is refused from 2002 by §2023:14.9.51.3 SR21: "If
      *> record-name-1 is defined in a containing program and is
      *> referenced in a contained program, the file description entry
      *> for the file-name associated with record-name-1 shall contain
      *> a GLOBAL clause." WiseOwl refuses it with COBOL1757.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb6752n.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SST.
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  SREC IS GLOBAL PIC X(8).
       WORKING-STORAGE SECTION.
       01  SST PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SF.
           CALL "PB6752NI".
           CLOSE SF.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752NI.
       PROCEDURE DIVISION.
       IN-PARA.
           MOVE "INNERREC" TO SREC.
           WRITE SREC.
           EXIT PROGRAM.
       END PROGRAM PB6752NI.
       END PROGRAM PB6752N.
