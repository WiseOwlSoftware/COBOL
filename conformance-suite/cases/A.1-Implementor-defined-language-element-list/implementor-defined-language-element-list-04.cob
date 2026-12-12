      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb690_line_sequential_byte_image_2023
      *> rules: [DOC-A.1-31]
      *> accept: [2023]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB690LSQ.
      *> ISO/IEC 1989:2023 §2023:12.4.5.10.3 GR2 ("The range of allowable
      *> characters in a line sequential file is implementor-defined")
      *> with §2023:8.1.2 (the encoding is the implementor's): a LINE
      *> SEQUENTIAL file with no CODE-SET clause is UTF-8 TEXT (owner
      *> decision kb/Work R51, which supersedes R47 for this
      *> organization; kb/Work PB1760; docs/CONFORMANCE.md DOC-A.1-31
      *> and DOC-A.1-115). Every character a record area can hold
      *> round-trips; what stays OUTSIDE the set is the C0 controls and
      *> a lone surrogate, which is not a character and has no UTF-8
      *> form - §2023:14.9.51.4 GR23: "the execution of the WRITE statement
      *> is unsuccessful and the I-O status ... is set to '71'".
      *>
      *> §2023:14.9.35.4 GR17b compares BYTES - "If the number of bytes in
      *> ... the record referenced by record-name-1 is greater than the
      *> number of bytes in the record being replaced, the execution of
      *> the REWRITE statement is unsuccessful" ('44'). A line is
      *> replaced in place, so the bytes are the record's UTF-8 bytes on
      *> the medium: "Z€ZZ" (6) replaces "A€BC" (6); "€€€€" (12) cannot
      *> replace "AéBC" (5).
      *>
      *> Why each leg can fail:
      *>  LS-EURO  - '00': U+20AC is a member (it was '71' under R47).
      *>  LS-LONE  - '71': U+D800 alone is outside the set.
      *>  LS-READ* - the two lines come back whole: ORD 8365 (U+20AC)
      *>             and ORD 234 (U+00E9), then at end.
      *>  LS-REWR* - '00' for the equal byte length, '44' for the
      *>             longer one; LS-AGAIN* shows the file.
      *>  NL-*     - a national record area holding U+20AC is written
      *>             and read back whole: '00' and the character itself.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LS ASSIGN TO "pb690lsq-a.txt"
               ORGANIZATION LINE SEQUENTIAL FILE STATUS FL.
           SELECT NL ASSIGN TO "pb690lsq-n.txt"
               ORGANIZATION LINE SEQUENTIAL FILE STATUS FN.
       DATA DIVISION.
       FILE SECTION.
       FD LS.
       01 LR PIC X(4).
       FD NL.
       01 NR PIC N(2).
       WORKING-STORAGE SECTION.
       01 FL PIC XX.
       01 FN PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT LS.
           MOVE "A€BC" TO LR.
           WRITE LR.
           DISPLAY "LS-EURO=" FL.
           MOVE "AéBC" TO LR.
           WRITE LR.
           DISPLAY "LS-E=" FL.
           MOVE FUNCTION CHAR(55297) TO LR.
           WRITE LR.
           DISPLAY "LS-LONE=" FL.
           CLOSE LS.
           OPEN INPUT LS.
           READ LS.
           DISPLAY "LS-READ=" FL " " FUNCTION ORD(LR(2:1)).
           READ LS.
           DISPLAY "LS-READ2=" FL " " FUNCTION ORD(LR(2:1)).
           READ LS AT END DISPLAY "LS-READ3 AT END".
           CLOSE LS.
           OPEN I-O LS.
           READ LS.
           MOVE "Z€ZZ" TO LR.
           REWRITE LR.
           DISPLAY "LS-REWR=" FL.
           READ LS.
           MOVE "€€€€" TO LR.
           REWRITE LR.
           DISPLAY "LS-REWR2=" FL.
           CLOSE LS.
           OPEN INPUT LS.
           READ LS.
           DISPLAY "LS-AGAIN=" FL " " LR.
           READ LS.
           DISPLAY "LS-AGAIN2=" FL " " LR.
           CLOSE LS.
           OPEN OUTPUT NL.
           MOVE N"€A" TO NR.
           WRITE NR.
           DISPLAY "NL-EURO=" FN.
           CLOSE NL.
           OPEN INPUT NL.
           MOVE SPACES TO NR.
           READ NL.
           DISPLAY "NL-READ=" FN " " NR.
           CLOSE NL.
           GOBACK.
       END PROGRAM PB690LSQ.
      *>--- test
      *> id: pb690_file_character_set_85
      *> rules: [DOC-A.1-31, 1985-GR-IX.1.3.4-6]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION ORD) and fixes none: without a
      *> PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD returns "the
      *> ordinal position of argument-1 in the collating sequence for
      *> the program" (§1989:A.2.31.4 RV1). No portable program
      *> observes the expected lines, so the test stays out of the
      *> portable suite and WiseOwl alone runs it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB690FCS.
      *> ISO/IEC 1989:2023 §2023:8.1.2 (the computer's coded character
      *> set, Annex A.1 item 31) and §2023:9.1.13.11 GR1 (I-O status 9x)
      *> — a record character with no byte image in the FILE coded
      *> character set is REFUSED, never written as '?' (kb/Work PB690).
      *>
      *> The determination (owner decision kb/Work R47; docs/
      *> CONFORMANCE.md DOC-A.1-31, -110, -159): a file with no
      *> CODE-SET clause is ISO/IEC 8859-1, one byte per character
      *> position; U+0000-U+00FF are the bytes of the same value; the
      *> WRITE or REWRITE of a record holding a character above U+00FF
      *> is unsuccessful with the implementor-defined I-O status '91'
      *> (§2023:9.1.13.11: "An implementor-defined condition exists. This
      *> condition shall not duplicate any other condition specified
      *> by another I-O status value."), nothing reaches the medium and
      *> the record area is unchanged (§2023:14.9.51.4 GR15: "the write
      *> operation does not take place, the content of the record area
      *> is unaffected").
      *>
      *> Why each leg can fail:
      *>  SQ-EURO  - U+20AC has no Latin-1 byte: '91', and the record
      *>             area still holds it (ORD 8365 = U+20AC + 1). The
      *>             defect wrote '?' with '00'.
      *>  SQ-E     - U+00E9 has one: '00'.
      *>  SQ-READ  - the file holds exactly the one record, its second
      *>             byte 0xE9 (ORD 234), then at end '10'.
      *>  SQ-REWR  - REWRITE of a record holding U+20AC is '91' and the
      *>             record in the file is unchanged (SQ-AGAIN).
      *>  RL-*     - a RELATIVE store's record is the same one-byte
      *>             image: '91', then '00', and the file holds RRN 1
      *>             only (the refused WRITE released nothing, so the
      *>             accepted one is RRN 1).
      *>  IX-*     - an INDEXED store's likewise: '91' and '00', and a
      *>             READ of the refused key is '23'.
      *>  PR-*     - a print-control WRITE (the report writer's line)
      *>             is the same file coded character set: '91' for
      *>             U+20AC; U+00E9 is written as its OWN byte 0xE9 —
      *>             never '?' — and the file holds that line alone.
      *>             The file is six bytes: the second WRITE is AFTER
      *>             ADVANCING 1 LINE (§2023:14.9.51.4 GR25 — kb/Work
      *>             PB1027), so a line end (LF: the line end of a
      *>             record sequential print stream with no LINAGE
      *>             clause, DOC-A.1-146 (c'), kb/Work PB1664) comes
      *>             first, then P 0xE9 0 1 at bytes 2-5, and CLOSE
      *>             ends the open line (byte 6). The refused write
      *>             travelled nowhere (§2023:14.9.51.4 GR15).
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0D SYM-X0A
               ARE 14 11.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ ASSIGN TO "pb690fcs-s.dat"
               ORGANIZATION SEQUENTIAL FILE STATUS FS.
           SELECT RL ASSIGN TO "pb690fcs-r.dat"
               ORGANIZATION RELATIVE ACCESS DYNAMIC
               RELATIVE KEY RK FILE STATUS FR.
           SELECT IX ASSIGN TO "pb690fcs-i.dat"
               ORGANIZATION INDEXED ACCESS DYNAMIC
               RECORD KEY IX-K FILE STATUS FI.
           SELECT PRTF ASSIGN TO "pb690fcs-p.dat"
               ORGANIZATION SEQUENTIAL FILE STATUS FP.
           SELECT CK ASSIGN TO "pb690fcs-p.dat"
               ORGANIZATION SEQUENTIAL FILE STATUS FC.
       DATA DIVISION.
       FILE SECTION.
       FD SQ.
       01 SR PIC X(4).
       FD RL.
       01 RR PIC X(4).
       FD IX.
       01 IX-R.
          05 IX-K PIC X(4).
          05 IX-D PIC X(4).
       FD PRTF.
       01 PR PIC X(4).
       FD CK.
       01 CR PIC X.
       WORKING-STORAGE SECTION.
       01  WORD1              PIC 9(9).
       01 FS PIC XX.
       01 FR PIC XX.
       01 FI PIC XX.
       01 FP PIC XX.
       01 FC PIC XX.
       01 RK PIC 9(4).
       01 N  PIC 99.
       01  WORD1-E PIC ZZZZZZZZ9.
       01  RK-E PIC ZZZ9.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT SQ.
           MOVE "A€BC" TO SR.
           WRITE SR.
           COMPUTE WORD1 = FUNCTION ORD(SR(2:1))
           MOVE WORD1 TO WORD1-E
           DISPLAY "SQ-EURO=" FS " " WORD1-E.
           MOVE "AéBC" TO SR.
           WRITE SR.
           DISPLAY "SQ-E=" FS.
           CLOSE SQ.
           OPEN INPUT SQ.
           READ SQ AT END CONTINUE END-READ
           .
           COMPUTE WORD1 = FUNCTION ORD(SR(2:1))
           MOVE WORD1 TO WORD1-E
           DISPLAY "SQ-READ=" FS " " WORD1-E.
           READ SQ AT END CONTINUE END-READ
           .
           DISPLAY "SQ-READ2=" FS.
           CLOSE SQ.
           OPEN I-O SQ.
           READ SQ AT END CONTINUE END-READ
           .
           MOVE "Z€ZZ" TO SR.
           REWRITE SR.
           DISPLAY "SQ-REWR=" FS.
           CLOSE SQ.
           OPEN INPUT SQ.
           READ SQ AT END CONTINUE END-READ
           .
           COMPUTE WORD1 = FUNCTION ORD(SR(2:1))
           MOVE WORD1 TO WORD1-E
           DISPLAY "SQ-AGAIN=" FS " " WORD1-E.
           CLOSE SQ.
           OPEN OUTPUT RL.
           MOVE 1 TO RK.
           MOVE "R€01" TO RR.
           WRITE RR INVALID KEY DISPLAY "RL-EURO INVALID KEY".
           DISPLAY "RL-EURO=" FR.
           MOVE "Ré01" TO RR.
           WRITE RR INVALID KEY DISPLAY "RL-E INVALID KEY".
           DISPLAY "RL-E=" FR.
           CLOSE RL.
           OPEN INPUT RL.
           READ RL NEXT RECORD AT END CONTINUE END-READ
           .
           COMPUTE WORD1 = FUNCTION ORD(RR(2:1))
           MOVE RK TO RK-E
           MOVE WORD1 TO WORD1-E
           DISPLAY "RL-READ=" FR " " RK-E " " WORD1-E.
           READ RL NEXT RECORD AT END DISPLAY "RL-READ2 AT END".
           CLOSE RL.
           OPEN OUTPUT IX.
           MOVE "K€01DATA" TO IX-R.
           WRITE IX-R INVALID KEY DISPLAY "IX-EURO INVALID KEY".
           DISPLAY "IX-EURO=" FI.
           MOVE "Ké01DATA" TO IX-R.
           WRITE IX-R INVALID KEY DISPLAY "IX-E INVALID KEY".
           DISPLAY "IX-E=" FI.
           CLOSE IX.
           OPEN INPUT IX.
           MOVE "K€01" TO IX-K.
           READ IX INVALID KEY DISPLAY "IX-READ-EURO INVALID KEY".
           DISPLAY "IX-READ-EURO=" FI.
           MOVE "Ké01" TO IX-K.
           READ IX INVALID KEY CONTINUE END-READ
           .
           DISPLAY "IX-READ-E=" FI " " IX-D.
           CLOSE IX.
           OPEN OUTPUT PRTF.
           MOVE "P€01" TO PR.
           WRITE PR AFTER ADVANCING 1 LINE.
           DISPLAY "PR-EURO=" FP.
           MOVE "Pé01" TO PR.
           WRITE PR AFTER ADVANCING 1 LINE.
           DISPLAY "PR-E=" FP.
           CLOSE PRTF.
           OPEN INPUT CK.
           MOVE 0 TO N.
           PERFORM UNTIL FC NOT = "00"
               READ CK AT END CONTINUE END-READ
               IF FC = "00"
                   ADD 1 TO N
                   IF CR NOT = SYM-X0D AND CR NOT = SYM-X0A
                       COMPUTE WORD1 = FUNCTION ORD(CR)
                       MOVE N TO N-E
                       MOVE WORD1 TO WORD1-E
                       DISPLAY "PR-BYTE " N-E "=" WORD1-E
                   END-IF
               END-IF
           END-PERFORM.
           MOVE N TO N-E
           DISPLAY "PR-END=" FC " " N-E.
           CLOSE CK.
           EXIT PROGRAM.
       END PROGRAM PB690FCS.
      *>--- test
      *> id: l1c05_coded_character_values
      *> rules: [DOC-A.1-32]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> ISO §2023:8.1.2 (A.1 item 32) — the alphanumeric coded character
      *>   values of COBOL items
      *> Rule (A.1 item 32): "Computer's coded character set (coded
      *>   character values for certain COBOL items). This item is
      *>   required. This item shall be documented in the implementor's
      *>   user documentation."
      *> cite.py --check 8.1.2 "The implementor shall specify one and
      *>   only one alphanumeric coded character value" -> OK  §2023:8.1.2 GR3
      *>   (Computer's coded character set)
      *> cite.py --check 15.70.4 "the returned value is the ordinal
      *>   position of argument-1 in the current alphanumeric program
      *>   collating sequence" -> OK  §2023:15.70.4 RV1  (Returned value
      *>   rules)
      *> The documented choice pinned (docs/CONFORMANCE.md DOC-A.1-32):
      *>   SPACE U+0020, QUOTE U+0022, ZERO U+0030, space fill U+0020, B
      *>   U+0020, 0 U+0030, digits U+0030-U+0039, C R U+0043 U+0052, D
      *>   B U+0044 U+0042, - U+002D, + U+002B, * U+002A, / U+002F,
      *>   comma U+002C, period U+002E, default currency $ U+0024. They
      *>   are observed through FUNCTION ORD, which with no PROGRAM
      *>   COLLATING SEQUENCE is the code unit plus one
      *>   (docs/CONFORMANCE.md DOC-A.1-8).
      *> Derivation, ORD = code + 1 (decimal; the .out shows each
      *>   value zero-suppressed, 033 as " 33"):
      *>   SPACE 20h 033; QUOTE 22h 035; ZERO 30h 049; fill 20h 033
      *>   9B9 of 12 = "1 2": B 033; 909 of 19 = "109": 0 049, 9 39h 058
      *>   Z9 of 5 = " 5": the suppressed digit space 033
      *>   99CR of -12 = "12CR": C 43h 068, R 52h 083
      *>   99DB of -12 = "12DB": D 44h 069, B 42h 067
      *>   -99 of -5 = "-05": 2Dh 046; +99 of 5 = "+05": 2Bh 044
      *>   *99 of 5 = "*05": 2Ah 043; 9/9 of 12 = "1/2": 2Fh 048
      *>   9,999 of 1234: comma 2Ch 045; 9.9 of 1.5: period 2Eh 047
      *>   $99 of 5 = "$05": 24h 037
      *> SPACE, the space fill, B and the Z space are one value (033);
      *>   ZERO, the 0 insertion and the digit 0 are one value (049), as
      *>   §2023:8.1.2 requires.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C05N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-C    PIC X.
       01 W-L    PIC X(6).
       01 W-O    PIC 9(3).
       01 W-FILL PIC X(4).
       01 W-NEG  PIC S99 VALUE -12.
       01 W-M5   PIC S9  VALUE -5.
       01 E-B    PIC 9B9.
       01 E-Z    PIC 909.
       01 E-SUP  PIC Z9.
       01 E-CR   PIC 99CR.
       01 E-DB   PIC 99DB.
       01 E-MIN  PIC -99.
       01 E-PLS  PIC +99.
       01 E-AST  PIC *99.
       01 E-SL   PIC 9/9.
       01 E-CM   PIC 9,999.
       01 E-PT   PIC 9.9.
       01 E-CUR  PIC $99.
       01  W-O-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE SPACE TO W-C.  MOVE "SPACE" TO W-L. PERFORM SHOW.
           MOVE QUOTE TO W-C.  MOVE "QUOTE" TO W-L. PERFORM SHOW.
           MOVE ZERO TO W-C.   MOVE "ZERO" TO W-L.  PERFORM SHOW.
           MOVE "A" TO W-FILL.
           MOVE W-FILL(2:1) TO W-C. MOVE "FILL" TO W-L. PERFORM SHOW.
           MOVE 12 TO E-B.
           MOVE E-B(2:1) TO W-C. MOVE "B" TO W-L. PERFORM SHOW.
           MOVE 19 TO E-Z.
           MOVE E-Z(2:1) TO W-C. MOVE "0" TO W-L. PERFORM SHOW.
           MOVE E-Z(3:1) TO W-C. MOVE "DIGIT9" TO W-L. PERFORM SHOW.
           MOVE 5 TO E-SUP.
           MOVE E-SUP(1:1) TO W-C. MOVE "ZSPACE" TO W-L. PERFORM SHOW.
           MOVE W-NEG TO E-CR.
           MOVE E-CR(3:1) TO W-C. MOVE "C" TO W-L. PERFORM SHOW.
           MOVE E-CR(4:1) TO W-C. MOVE "R" TO W-L. PERFORM SHOW.
           MOVE W-NEG TO E-DB.
           MOVE E-DB(3:1) TO W-C. MOVE "D" TO W-L. PERFORM SHOW.
           MOVE E-DB(4:1) TO W-C. MOVE "DB-B" TO W-L. PERFORM SHOW.
           MOVE W-M5 TO E-MIN.
           MOVE E-MIN(1:1) TO W-C. MOVE "MINUS" TO W-L. PERFORM SHOW.
           MOVE 5 TO E-PLS.
           MOVE E-PLS(1:1) TO W-C. MOVE "PLUS" TO W-L. PERFORM SHOW.
           MOVE 5 TO E-AST.
           MOVE E-AST(1:1) TO W-C. MOVE "STAR" TO W-L. PERFORM SHOW.
           MOVE 12 TO E-SL.
           MOVE E-SL(2:1) TO W-C. MOVE "SLASH" TO W-L. PERFORM SHOW.
           MOVE 1234 TO E-CM.
           MOVE E-CM(2:1) TO W-C. MOVE "COMMA" TO W-L. PERFORM SHOW.
           MOVE 1.5 TO E-PT.
           MOVE E-PT(2:1) TO W-C. MOVE "POINT" TO W-L. PERFORM SHOW.
           MOVE 5 TO E-CUR.
           MOVE E-CUR(1:1) TO W-C. MOVE "DOLLAR" TO W-L. PERFORM SHOW.
           EXIT PROGRAM.
       SHOW.
           COMPUTE W-O = FUNCTION ORD(W-C).
           MOVE W-O TO W-O-E
           DISPLAY W-L "=" W-O-E.
       END PROGRAM L1C05N.
      *>--- test
      *> id: l1c05_coded_character_values_national
      *> rules: [DOC-A.1-32, GR-8.3.3.6.4-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:8.1.2 (A.1 item 32) — the national coded character values,
      *>   and the editing E
      *> Rule (A.1 item 32): "Computer's coded character set (coded
      *>   character values for certain COBOL items). This item is
      *>   required. This item shall be documented in the implementor's
      *>   user documentation."
      *> cite.py --check 8.1.2 "The implementor shall specify one and
      *>   only one national coded character value associated with each
      *>   of the following COBOL elements" -> OK  §2023:8.1.2 GR3
      *>   (Computer's coded character set)
      *> cite.py --check 8.1.2 "The implementor shall specify one and
      *>   only one alphanumeric coded character value" -> OK  §2023:8.1.2 GR3
      *>   (Computer's coded character set)
      *> cite.py --check 15.70.4 "If the class of argument-1 is
      *>   national, the returned value is the ordinal position of
      *>   argument-1 in the current national program collating
      *>   sequence" -> OK  §2023:15.70.4 RV2  (Returned value rules)
      *> The documented choice pinned (docs/CONFORMANCE.md DOC-A.1-32):
      *>   the national values are the SAME code units as the
      *>   alphanumeric ones
      *>   (conformance:cases/A.1-Implementor-defined-language-element-list/l1c05_coded_character_values), and the
      *>   floating-point editing E is U+0045. ORD = code unit + 1 in
      *>   both native sets (docs/CONFORMANCE.md DOC-A.1-8).
      *> Derivation (ORD, decimal):
      *>   national SPACE 0020h 033; QUOTE 0022h 035; ZERO 0030h 049
      *>   national space fill (N"A" into N(3), position 2) 033
      *>   PIC 9B09 USAGE NATIONAL of 12 = "1 02": B 033, the inserted 0
      *>     049
      *>   PIC 99CR USAGE NATIONAL of -12 = "12CR": C 068, R 083
      *>   alphanumeric +9.9E+99 of 15 = "+1.5E+01": E 45h 070
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C05O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-NC   PIC N.
       01 W-C    PIC X.
       01 W-L    PIC X(6).
       01 W-O    PIC 9(3).
       01 W-NF   PIC N(3).
       01 W-NEG  PIC S99 VALUE -12.
       01 N-B0   PIC 9B09 USAGE NATIONAL.
       01 N-CR   PIC 99CR USAGE NATIONAL.
       01 E-FLT  PIC +9.9E+99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE SPACE TO W-NC. MOVE "NSPACE" TO W-L. PERFORM SHOW-N.
           MOVE QUOTE TO W-NC. MOVE "NQUOTE" TO W-L. PERFORM SHOW-N.
           MOVE ZERO TO W-NC.  MOVE "NZERO" TO W-L.  PERFORM SHOW-N.
           MOVE N"A" TO W-NF.
           MOVE W-NF(2:1) TO W-NC. MOVE "NFILL" TO W-L. PERFORM SHOW-N.
           MOVE 12 TO N-B0.
           MOVE N-B0(2:1) TO W-NC. MOVE "NB" TO W-L. PERFORM SHOW-N.
           MOVE N-B0(3:1) TO W-NC. MOVE "N0" TO W-L. PERFORM SHOW-N.
           MOVE W-NEG TO N-CR.
           MOVE N-CR(3:1) TO W-NC. MOVE "NC" TO W-L. PERFORM SHOW-N.
           MOVE N-CR(4:1) TO W-NC. MOVE "NR" TO W-L. PERFORM SHOW-N.
           MOVE 15 TO E-FLT.
           MOVE E-FLT(5:1) TO W-C. MOVE "E" TO W-L.
           MOVE FUNCTION ORD(W-C) TO W-O.
           DISPLAY W-L "=" W-O.
           GOBACK.
       SHOW-N.
           MOVE FUNCTION ORD(W-NC) TO W-O.
           DISPLAY W-L "=" W-O.
       END PROGRAM L1C05O.
      *>--- test
      *> id: l1c06_currency_non_cobol_symbols
      *> rules: [DOC-A.1-43, DOC-A.1-44, SR-12.3.7.3-20, SR-13.18.40.3-3]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> Accepted at 2014 and 2023, the editions whose text leaves the
      *> equivalence to the implementor (2014 12.3.6.2 SR20; kb/Work
      *> PB6130). Its 2002 twin, l1c06_currency_non_cobol_symbols_2002,
      *> writes every symbol as the CURRENCY clause gives it.
      *> ISO §2023:12.3.7.3 SR20/SR21 + §2023:8.1.2 (A.1 items 43, 44) — non-COBOL
      *>   currency symbols
      *> Item 43 rule: "If the character specified as the currency
      *>   symbol is not a character
      *> in the COBOL character repertoire, any equivalence between that
      *>   character and any
      *> other character in the computer's compile-time coded character
      *>   set is defined by
      *> the implementor."
      *>   cite.py --check 12.3.7.3 "any equivalence between that
      *>     character and any other
      *>   character in the computer's compile-time coded character set
      *>     is defined by the
      *>   implementor"  -> OK  §2023:12.3.7.3 SR20  (Syntax rules)
      *>   cite.py --check 12.3.7.3 "No two CURRENCY SIGN clauses within
      *>     a single source
      *>   unit shall specify equivalent currency symbols unless they
      *>     specify identical
      *>   currency strings"  -> OK  §2023:12.3.7.3 SR21  (Syntax rules)
      *>   cite.py --check 12.3.7.3 "If the PICTURE SYMBOL phrase is
      *>     specified, literal-7
      *>   is the currency string and literal-8 is the associated
      *>     currency symbol."
      *>   -> OK  §2023:12.3.7.3 SR23  (Syntax rules)
      *> Item 44 rule: "the implementor shall specify any such
      *>   additional characters that
      *> are prohibited from use as a currency symbol"
      *>   cite.py --check 8.1.2 "the implementor shall specify any such
      *>     additional
      *>   characters that are prohibited from use as a currency symbol"
      *>   -> OK  §2023:8.1.2 GR3  (Computer's coded character set)
      *>   cite.py --check 12.3.7.3 "Literal-8 may be any character from
      *>     the computer's
      *>   coded character set except for the following"  -> OK
      *>     §2023:12.3.7.3 SR27
      *> Implementor definitions (docs/CONFORMANCE.md): DOC-A.1-43 -
      *>   equivalent to exactly
      *> the characters with the same .NET invariant uppercase mapping
      *>   (é≡É, ω≡Ω, full-width
      *> ｅ≡Ｅ, no width folding); DOC-A.1-44 - the only prohibited
      *>   non-COBOL character is
      *> ſ (U+017F); €, £, full-width letters and full-width digits are
      *>   allowed.
      *> Derivation of each expected line (currency STRING as written is
      *>   inserted):
      *>   EU=[EUR1.50]  symbol é, used as É (equivalent): 1.5 ->
      *>     EUR1.50.
      *>   OM=[OMG1.50]  symbol Ω, used as ω (equivalent): OMG1.50.
      *>   FW=[FWE1.50]  symbol ｅ, used as Ｅ (equivalent): FWE1.50. ｅ is
      *>     NOT
      *>                 equivalent to é (no normalization), so its
      *>                   clause with a
      *>                 different string does not violate SR21 and the
      *>                   program compiles.
      *>   EC=[€1.50]    bare CURRENCY SIGN "€" - non-COBOL, allowed
      *>     (item 44).
      *>   GB=[GBP1.50]  PICTURE SYMBOL "£" - allowed.
      *>   FZ=[FWZ1.50]  PICTURE SYMBOL full-width "ｚ" - allowed
      *>     although its
      *>                 ASCII counterpart z (≡ Z) is excluded by SR27
      *>                   b).
      *>   F0=[FWD1.50]  PICTURE SYMBOL full-width digit "０" - allowed;
      *>     only the
      *>                 digits 0-9 of SR27 a) are excluded.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C06E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "é"
           CURRENCY SIGN IS "OMG" WITH PICTURE SYMBOL "Ω"
           CURRENCY SIGN IS "FWE" WITH PICTURE SYMBOL "ｅ"
           CURRENCY SIGN IS "€"
           CURRENCY SIGN IS "GBP" WITH PICTURE SYMBOL "£"
           CURRENCY SIGN IS "FWZ" WITH PICTURE SYMBOL "ｚ"
           CURRENCY SIGN IS "FWD" WITH PICTURE SYMBOL "０".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-EU PIC É9.99.
       01 WS-OM PIC ω9.99.
       01 WS-FW PIC Ｅ9.99.
       01 WS-EC PIC €9.99.
       01 WS-GB PIC £9.99.
       01 WS-FZ PIC ｚ9.99.
       01 WS-F0 PIC ０9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1.5 TO WS-EU WS-OM WS-FW WS-EC WS-GB WS-FZ WS-F0.
           DISPLAY "EU=[" WS-EU "]".
           DISPLAY "OM=[" WS-OM "]".
           DISPLAY "FW=[" WS-FW "]".
           DISPLAY "EC=[" WS-EC "]".
           DISPLAY "GB=[" WS-GB "]".
           DISPLAY "FZ=[" WS-FZ "]".
           DISPLAY "F0=[" WS-F0 "]".
           GOBACK.
       END PROGRAM L1C06E.
      *>--- test
      *> id: l1c06-currency-non-cobol-equivalent-rebound
      *> rules: [DOC-A.1-43, SR-12.3.7.3-20, SR-13.18.40.3-3]
      *> portable: unverified
      *>---
      *> ISO §2023:12.3.7.3 SR21 via SR20 (A.1 item 43) — equivalent
      *>   non-COBOL symbols, two strings
      *>   cite.py --check 12.3.7.3 "No two CURRENCY SIGN clauses within
      *>     a single source
      *>   unit shall specify equivalent currency symbols unless they
      *>     specify identical
      *>   currency strings"  -> OK  §2023:12.3.7.3 SR21  (Syntax rules)
      *>   cite.py --check 12.3.7.3 "any equivalence between that
      *>     character and any other
      *>   character in the computer's compile-time coded character set
      *>     is defined by the
      *>   implementor"  -> OK  §2023:12.3.7.3 SR20  (Syntax rules)
      *> Under the documented equivalence (docs/CONFORMANCE.md
      *>   DOC-A.1-43) 'é' ≡ 'É', so
      *> binding them to the different strings "EUR" and "USD" violates
      *>   SR21 -> COBOL0891.
      *> Each clause alone is legal (companion:
      *>   2002/l1c06_currency_non_cobol_symbols).
      *> Edition floor 2002: COBOL-85 has a single CURRENCY SIGN clause
      *>   and no PICTURE SYMBOL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C06F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "é"
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "É".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC é9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
      *>--- test
      *> id: l1c06-currency-long-s-prohibited
      *> rules: [DOC-A.1-44]
      *> portable: unverified
      *>---
      *> ISO §2023:8.1.2 (A.1 item 44) — the implementor-prohibited non-COBOL
      *>   currency symbol ſ
      *>   cite.py --check 8.1.2 "the implementor shall specify any such
      *>     additional
      *>   characters that are prohibited from use as a currency symbol"
      *>   -> OK  §2023:8.1.2 GR3  (Computer's coded character set)
      *>   cite.py --check 12.3.7.3 "alphabetic characters A, B, C, D,
      *>     E, N, P, R, S, V,
      *>   X, Z, or their lowercase equivalents"  -> OK  §2023:12.3.7.3 SR22
      *>     (Syntax rules)
      *> docs/CONFORMANCE.md DOC-A.1-44: exactly one non-COBOL character
      *>   is prohibited, ſ
      *> (U+017F LATIN SMALL LETTER LONG S), because its invariant
      *>   uppercase is the picture
      *> letter S excluded by SR22 b); it is refused with COBOL0891.
      *>   The bare
      *> single-character form exists in every edition, but the implementor's
      *>   prohibition of additional characters (§2014:8.1.1, §2023:8.1.2) exists from 2014, so
      *>   2014 and 2023 reject; at 85 and 2002 the symbol is legal (kb/Work PB5647,
      *>   pb5647-currency-bare-long-s-85).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C06G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "ſ".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC 9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
      *>--- test
      *> id: l1c06_currency_non_cobol_symbols_2002
      *> rules: [DOC-A.1-44, SR-12.3.7.3-20, SR-13.18.40.3-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> Currency symbols outside the COBOL character repertoire at
      *> COBOL 2002, each written in its PICTURE exactly as its CURRENCY
      *> clause gives it. 2002 leaves no equivalence between such a
      *> symbol and another character (it has no counterpart of 2014
      *> 12.3.6.2 SR20; kb/Work PB6130), so this test writes none; the
      *> equivalence arms are l1c06_currency_non_cobol_symbols (2014,
      *> 2023). DOC-A.1-44: none of these characters is prohibited.
      *> Derivation: 1.5 edits as 1.50 under 9.99 and the currency
      *> STRING, as written in the clause, is inserted before it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C06F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "é"
           CURRENCY SIGN IS "OMG" WITH PICTURE SYMBOL "Ω"
           CURRENCY SIGN IS "FWE" WITH PICTURE SYMBOL "ｅ"
           CURRENCY SIGN IS "€"
           CURRENCY SIGN IS "GBP" WITH PICTURE SYMBOL "£"
           CURRENCY SIGN IS "FWZ" WITH PICTURE SYMBOL "ｚ"
           CURRENCY SIGN IS "FWD" WITH PICTURE SYMBOL "０".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-EU PIC é9.99.
       01 WS-OM PIC Ω9.99.
       01 WS-FW PIC ｅ9.99.
       01 WS-EC PIC €9.99.
       01 WS-GB PIC £9.99.
       01 WS-FZ PIC ｚ9.99.
       01 WS-F0 PIC ０9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1.5 TO WS-EU WS-OM WS-FW WS-EC WS-GB WS-FZ WS-F0.
           DISPLAY "EU=[" WS-EU "]".
           DISPLAY "OM=[" WS-OM "]".
           DISPLAY "FW=[" WS-FW "]".
           DISPLAY "EC=[" WS-EC "]".
           DISPLAY "GB=[" WS-GB "]".
           DISPLAY "FZ=[" WS-FZ "]".
           DISPLAY "F0=[" WS-F0 "]".
           GOBACK.
       END PROGRAM L1C06F.
      *>--- test
      *> id: l1c01_group_start_coincident
      *> rules: [DOC-A.1-6]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> ISO §2023:8.5.1.6.1 — an alphanumeric group starts at its first
      *> item, with no slack bytes (A.1 item 6)
      *> THE RULE (implementor-defined, A.1 item 6; documented choice:
      *> docs/CONFORMANCE.md row DOC-A.1-6, "Always coincident", no
      *> slack bytes before or between items):
      *>   cite.py --check 8.5.1.6.1 "The alignment of the start of an
      *>     alphanumeric group item relative to the first item within
      *>     that group is defined by the implementor" -> OK §2023:8.5.1.6.1
      *>   cite.py --check 8.5.1.6.1 "Alignment of alphanumeric groups
      *>     and of data items of usage display is at a natural
      *>     alphanumeric character boundary and is coincident with a
      *>     byte boundary" -> OK §2023:8.5.1.6.1
      *> The documented layout: 05 G1 PIC 9(4) COMP then 05 G2 PIC X "is
      *> a 3-byte group whose first two bytes are G1". T REDEFINES G, so
      *> T(n:1) is byte n of G.
      *> DERIVATION of every .out line:
      *>   LENGTH(G) = 2 (G1) + 1 (G2), no slack         -> LEN-G= 3
      *>   G1 := 0 is binary zero in either byte order, and
      *>   G1 is bytes 1-2 of G -> T(1:2) = LOW-VALUES   -> G1-AT-1
      *>   G2 := "Z" directly after G1 -> T(3:1) = "Z"   -> G2-AT-3
      *>   D (X(2), 9(3)) <- "XY123": D1 is bytes 1-2, D2 bytes 3-5
      *>                         -> D1=XY D2=123 LEN-D= 5
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C01O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 G1 PIC 9(4) COMP.
          05 G2 PIC X.
       01 T REDEFINES G PIC X(3).
       01 D.
          05 D1 PIC X(2).
          05 D2 PIC 9(3).
       01 N PIC 99.
       01  N-E PIC Z9.
       01  D2-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE N = FUNCTION LENGTH(G)
           MOVE N TO N-E
           DISPLAY "LEN-G=" N-E
           MOVE 0 TO G1
           MOVE "Z" TO G2
           IF T(1:2) = LOW-VALUES
               DISPLAY "G1-AT-1"
           ELSE
               DISPLAY "G1-NOT-AT-1"
           END-IF
           IF T(3:1) = "Z"
               DISPLAY "G2-AT-3"
           ELSE
               DISPLAY "G2-NOT-AT-3"
           END-IF
           MOVE "XY123" TO D
           COMPUTE N = FUNCTION LENGTH(D)
           MOVE D2 TO D2-E
           MOVE N TO N-E
           DISPLAY "D1=" D1 " D2=" D2-E " LEN-D=" N-E
           EXIT PROGRAM.
       END PROGRAM L1C01O.
      *>--- test
      *> id: l1c01_group_start_typed_national_bit
      *> rules: [DOC-A.1-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:8.5.1.6.5 — strongly-typed, national-first and bit-item
      *> groups start at their first item (A.1 item 6)
      *> THE RULE (implementor-defined, A.1 item 6; documented choice:
      *> docs/CONFORMANCE.md row DOC-A.1-6: every group, alphanumeric
      *> or strongly-typed, is coincident with its first item and no
      *> slack is inserted; the only implicit filler is the filler bits
      *> that reach the next byte after a bit item):
      *>   cite.py --check 8.5.1.6.5 "The alignment of the start of a
      *>     strongly-typed group item relative to the first item within
      *>     that group is defined by the implementor" -> OK §2023:8.5.1.6.5
      *>   cite.py --check 8.5.1.6.1 "The alignment of the start of an
      *>     alphanumeric group item relative to the first item within
      *>     that group is defined by the implementor" -> OK §2023:8.5.1.6.1
      *>   cite.py --check 8.5.1.6.1 "Alignment of alphanumeric groups
      *>     and of data items of usage display is at a natural
      *>     alphanumeric character boundary and is coincident with a
      *>     byte boundary" -> OK §2023:8.5.1.6.1 (so a PIC X after a bit
      *>     item starts a new byte)
      *> 2002 dir: TYPEDEF STRONG, national items, USAGE BIT and
      *> BYTE-LENGTH are 2002. A national character position is 2 bytes
      *> (UTF-16, docs/CONFORMANCE.md item 33).
      *> DERIVATION of every .out line:
      *>   SG strongly-typed (N, X): 2 + 1, no slack      -> SG=3
      *>   K  alphanumeric   (N, X): 2 + 1                -> K=3
      *>   BG (1(3) BIT, X): B1 in byte 1, the display
      *>      item B2 on the next byte boundary            -> BG=2
      *>   DG strongly-typed (X(2), X(3)): 2 + 3          -> DG=5
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C01P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST TYPEDEF STRONG.
          05 S1 PIC N.
          05 S2 PIC X.
       01 DT TYPEDEF STRONG.
          05 T1 PIC X(2).
          05 T2 PIC X(3).
       01 SG TYPE ST.
       01 DG TYPE DT.
       01 K.
          05 K1 PIC N.
          05 K2 PIC X.
       01 BG.
          05 B1 PIC 1(3) USAGE BIT.
          05 B2 PIC X.
       01 N PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION BYTE-LENGTH(SG) TO N
           DISPLAY "SG=" N
           MOVE FUNCTION BYTE-LENGTH(K) TO N
           DISPLAY "K=" N
           MOVE FUNCTION BYTE-LENGTH(BG) TO N
           DISPLAY "BG=" N
           MOVE FUNCTION BYTE-LENGTH(DG) TO N
           DISPLAY "DG=" N
           GOBACK.
       END PROGRAM L1C01P.
      *>--- test
      *> id: l1c11_sharing_not_fixed_attribute
      *> rules: [DOC-A.1-78]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:9.1.6 (A.1 item 78) — whether the ability to share a
      *>   physical file is a fixed file attribute: documented "No"
      *> Rule: "The implementor shall specify whether the ability to
      *>   share a physical file is a fixed file attribute."
      *>   cite.py --check 9.1.6 "The implementor shall specify whether
      *>   the ability to share a physical file is a fixed file
      *>   attribute" -> OK  §2023:9.1.6   (Fixed file attributes)
      *>   cite.py --check 9.1.15 "The sharing with all other mode
      *>   allows concurrent access to a physical file through other
      *>   file connectors specifying input, I-O, or extend mode"
      *>   -> OK  §2023:9.1.15 GR3  (Sharing mode)
      *>   cite.py --check 9.1.15 "Associating this file connector with
      *>   the physical file will be unsuccessful if the physical file
      *>   is currently open through other file connectors"
      *>   -> OK  §2023:9.1.15 GR1  (Sharing mode)
      *>   cite.py --check 9.1.13.9 "I-O status = 61"
      *>   -> OK  §2023:9.1.13.9 GR1
      *>   cite.py --check 14.9.27.3 "the LOCK MODE clause shall be
      *>   specified in the file control entry for file-name-1"
      *>   -> OK  §2023:14.9.27.3 SR8  (why the ALL OTHER entries carry one)
      *> Documented choice (docs/CONFORMANCE.md DOC-A.1-78): NO. The
      *> sharing mode belongs to each file connector (its SHARING
      *> clause or the OPEN's SHARING phrase), is checked against the
      *> connectors open at that moment, and is gone at CLOSE; the
      *> physical file records nothing about sharing.
      *> F-NO: SHARING WITH NO OTHER; F-A1, F-A2: SHARING WITH ALL
      *> OTHER; all three name the same physical file.
      *> Derivation:
      *>   NO-CREATE=00    F-NO creates the file (OPEN OUTPUT), writes,
      *>                   closes. Were NO OTHER fixed in the file,
      *>                   the next two OPENs would fail.
      *>   A1=00 A2=00     both ALL OTHER connectors open it INPUT at
      *>                   once (rule 3).
      *>   NO-WHILE=61     NO OTHER while others have it open (rule 1).
      *>   NO-ALONE=00     after both CLOSE, NO OTHER opens alone.
      *>   A1-WHILE=61     an ALL OTHER OPEN while the NO OTHER
      *>                   connector has it open (rule 1).
      *>   A1-CREATE=00    F-A1 re-creates the file (OPEN OUTPUT),
      *>                   writes, closes.
      *>   NO-AFTER=00     F-NO still opens it: ALL OTHER was not kept
      *>                   by the file either.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C11M.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-NO ASSIGN TO "L1C11M.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS NO-ST
               SHARING WITH NO OTHER.
           SELECT F-A1 ASSIGN TO "L1C11M.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS A1-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F-A2 ASSIGN TO "L1C11M.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS A2-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD F-NO.
       01 NO-REC PIC X(5).
       FD F-A1.
       01 A1-REC PIC X(5).
       FD F-A2.
       01 A2-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 NO-ST PIC XX.
       01 A1-ST PIC XX.
       01 A2-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F-NO.
           MOVE "NO001" TO NO-REC.
           WRITE NO-REC.
           CLOSE F-NO.
           DISPLAY "NO-CREATE=" NO-ST.
           OPEN INPUT F-A1.
           OPEN INPUT F-A2.
           DISPLAY "A1=" A1-ST " A2=" A2-ST.
           OPEN INPUT F-NO.
           DISPLAY "NO-WHILE=" NO-ST.
           CLOSE F-A1 F-A2.
           OPEN INPUT F-NO.
           DISPLAY "NO-ALONE=" NO-ST.
           OPEN INPUT F-A1.
           DISPLAY "A1-WHILE=" A1-ST.
           CLOSE F-NO.
           OPEN OUTPUT F-A1.
           MOVE "AL001" TO A1-REC.
           WRITE A1-REC.
           CLOSE F-A1.
           DISPLAY "A1-CREATE=" A1-ST.
           OPEN INPUT F-NO.
           DISPLAY "NO-AFTER=" NO-ST.
           CLOSE F-NO.
           GOBACK.
       END PROGRAM L1C11M.
      *>--- test
      *> id: l1_formatted_current_date_accuracy
      *> rules: [DOC-A.1-87]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO 15.38.4 r2 FORMATTED-CURRENT-DATE - the ACCURACY of the
      *> time portion of the returned value (Annex A.1 item 87, which
      *> cites "Returned value rule 1"; the obligation's text is r2, and
      *> r2 is what this file cites).
      *> r2: "The implementor shall define the accuracy of the portion
      *> of the returned value that corresponds to the time format
      *> portion of the argument."  The standard states no accuracy, so
      *> the values below are derived from the implementor's own
      *> documentation (docs/CONFORMANCE.md row 87) read against the
      *> 15.3.3 format geometry, which is what an A.1 documentation item
      *> can be derived from: THE ACCURACY IS THE RUN UNIT'S CLOCK TICK,
      *> 100 ns - seven significant fraction digits, and ZEROS beyond
      *> them up to the 15.3.3.2 implementor maximum ("The implementor
      *> defines the maximum number of digit positions that may be
      *> specified in the decimal fraction portion of the seconds
      *> subfield of a time format; that maximum shall be greater than
      *> or equal to nine"), which WiseOwl COBOL sets at 18.
      *>
      *> NO LITERAL CLOCK VALUE IS PINNED HERE, AND NONE CAN BE: the
      *> corpus runner injects no environment, so the clock is the
      *> host's. What IS deterministic is the ACCURACY CEILING, and that
      *> is the half of the determination this golden measures - at the
      *> maximum fraction width the digits BEYOND the seventh are zero
      *> on every run, for every instant. The other half, that the first
      *> seven digits are the clock tick and nothing is lost, needs an
      *> injected clock and is pinned by the unit test
      *> FormattedCurrentDate_PinnedClock_ClockTickThenZeros of the
      *> class CobolDateAccuracyTests, which renders this same 18-digit
      *> field from a fixed instant. Neither test alone verifies r2's
      *> determination; the pair does.
      *>
      *> THE GEOMETRY, character by character. 15.3.3.7: an extended
      *> combined format is an extended date, then T, then an extended
      *> time. 15.3.3.2: in an extended common time format with
      *> fractional seconds "the two colon characters and the decimal
      *> separator appear in the data". 15.3.3.6.1: the extended offset
      *> subformat is +hh:mm and "the colon character in the offset
      *> subformat of an extended offset time format appears in the
      *> data". So the 44-character value is 1..10 YYYY-MM-DD, 11 T,
      *> 12..19 hh:mm:ss, 20 the decimal separator, 21..38 the eighteen
      *> fraction digits, 39 the sign, 40..41 the offset hours, 42 a
      *> colon, 43..44 the offset minutes.
      *> TAIL11  fraction digits 8..18 = positions 28..38. Eleven zeros:
      *>         an implementation with a finer clock, or one that
      *>         padded the field with anything but zeros, fails here.
      *>         THE LEG.
      *> PAD6    positions 45..50 of a PIC X(50) receiver are spaces, so
      *>         the returned value is exactly 44 positions - the
      *>         fraction field was honoured at its full requested
      *>         width, not truncated.
      *> SEPT    the three separators the rules above place IN the data,
      *>         at 11, 20 and 42 (SEPT, SEPDOT, OFFCOL); they fix the
      *>         frame that makes TAIL11's positions mean what they say.
      *> FRAC7   digits 1..7 are digits - a class condition, not a
      *>         value: the accurate part of the field is present and
      *>         numeric.
      *> OFFSIGN 15.3.3.6.1 admits +, - or 0 in the sign position; the
      *>         clock always carries an offset, so it is + or -.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FCDACC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-S PIC X(50).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION FORMATTED-CURRENT-DATE
               ("YYYY-MM-DDThh:mm:ss.ssssssssssssssssss+hh:mm") TO W-S
           DISPLAY "TAIL11=[" W-S(28:11) "]"
           DISPLAY "PAD6=[" W-S(45:6) "]"
           DISPLAY "SEPT=[" W-S(11:1) "]"
           DISPLAY "SEPDOT=[" W-S(20:1) "]"
           DISPLAY "OFFCOL=[" W-S(42:1) "]"
           IF W-S(21:7) IS NUMERIC
               DISPLAY "FRAC7=NUMERIC"
           ELSE
               DISPLAY "FRAC7=NOT-NUMERIC"
           END-IF
           IF W-S(39:1) = "+" OR W-S(39:1) = "-"
               DISPLAY "OFFSIGN=OK"
           ELSE
               DISPLAY "OFFSIGN=BAD"
           END-IF
           GOBACK.
       END PROGRAM L1FCDACC.
