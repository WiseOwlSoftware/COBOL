      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb3830-read-next-invalid-key
      *> rules: [GR-14.5.3.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB3830, branch review R1-1. ISO 14.5.3.3: "Any phrase
      *> encountered is the next phrase of the most-recently preceding
      *> unterminated statement with which that phrase may be syntactically
      *> associated." (cite.py --check 14.5.3.3 -> OK.) A phrase may be
      *> associated with a statement only when a general format of the
      *> statement prints it beside everything the statement already wrote.
      *> READ NEXT is Format 1 only (14.9.30.2), which prints no INVALID
      *> KEY phrase; the file's dynamic access does not change the format
      *> the statement wrote.
      *> No other statement is open, so the phrase may be syntactically
      *> associated with no statement: refused COBOL2269 (the
      *> statement-format-shape code) at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3830S1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXG ASSIGN TO "PB3830S1G.TMP"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IXG-KEY.
           SELECT PRT ASSIGN TO "PB3830S1P.TMP"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  IXG.
       01  IXG-REC.
           05 IXG-KEY PIC X(4).
       FD  PRT.
       01  PRT-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  F    PIC X VALUE "-".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN INPUT IXG
           READ IXG NEXT RECORD
               INVALID KEY MOVE "I" TO F
           END-READ
           STOP RUN.
      *>--- test
      *> id: pb3830-search-at-end-binds-inward
      *> rules: [GR-14.5.3.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB3830. ISO 14.5.3.3 (its closing paragraph, after list item 4):
      *> "Any phrase encountered is the next phrase of the most-recently
      *> preceding unterminated statement with which that phrase may be
      *> syntactically associated. If all permitted occurrences of a phrase
      *> have already been specified for a given statement, a subsequent
      *> occurrence of that phrase is not syntactically associated with that
      *> statement." (cite.py --check 14.5.3.3 -> OK; cite.py labels the
      *> paragraph "4)", the rendered page prints it unindented after 4) b).)
      *> ISO 14.5.1: "Any statement with a conditional phrase that is not
      *> terminated by its explicit scope terminator is a conditional
      *> statement" (cite.py --check 14.5.1 -> OK).
      *>
      *> SEARCH's AT END holding a READ: the inner statement is the most-recently preceding
      *> unterminated statement that may take the NOT (or the second) phrase,
      *> so the phrase is ITS phrase; with no END- of its own it is then a
      *> conditional statement inside an imperative-statement, which 14.5.1
      *> does not allow. Refused COBOL2796 at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3830N8.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB3830N8S.TMP"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RELF ASSIGN TO "PB3830N8R.TMP"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
           SELECT PRTF ASSIGN TO "PB3830N8P.TMP"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD SF.
       01 SF-REC PIC X(4).
       FD RELF.
       01 RELF-REC PIC X(4).
       FD PRTF LINAGE IS 2 LINES.
       01 PRT-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK   PIC 9(4) VALUE 5.
       01 A    PIC 9 VALUE 5.
       01 B    PIC 9 VALUE 9.
       01 C    PIC 9 VALUE 0.
       01 D    PIC 9 VALUE 0.
       01 F    PIC X VALUE "-".
       01 G    PIC X VALUE "-".
       01 S1   PIC X(4) VALUE "ABCD".
       01 S2   PIC X(2) VALUE SPACES.
       01 T-AREA VALUE "ABC".
          05 T-E PIC X OCCURS 3 INDEXED BY TI.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN INPUT SF
           SET TI TO 1
           SEARCH T-E
               AT END READ SF
               NOT AT END MOVE "N" TO F
               WHEN T-E (TI) = "C" MOVE "W" TO G
           END-SEARCH
           STOP RUN.
      *>--- test
      *> id: pb3830-second-on-size-error
      *> rules: [GR-14.5.3.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB3830. ISO 14.5.3.3 (its closing paragraph, after list item 4):
      *> "Any phrase encountered is the next phrase of the most-recently
      *> preceding unterminated statement with which that phrase may be
      *> syntactically associated. If all permitted occurrences of a phrase
      *> have already been specified for a given statement, a subsequent
      *> occurrence of that phrase is not syntactically associated with that
      *> statement." (cite.py --check 14.5.3.3 -> OK; cite.py labels the
      *> paragraph "4)", the rendered page prints it unindented after 4) b).)
      *> ISO 14.5.1: "Any statement with a conditional phrase that is not
      *> terminated by its explicit scope terminator is a conditional
      *> statement" (cite.py --check 14.5.1 -> OK).
      *>
      *> all permitted occurrences of ON SIZE ERROR are written, and no other statement is open, so the phrase may be
      *> syntactically associated with no statement. Refused COBOL2269
      *> (the statement-format-shape code) at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3830U3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB3830U3S.TMP"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RELF ASSIGN TO "PB3830U3R.TMP"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
           SELECT PRTF ASSIGN TO "PB3830U3P.TMP"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD SF.
       01 SF-REC PIC X(4).
       FD RELF.
       01 RELF-REC PIC X(4).
       FD PRTF LINAGE IS 2 LINES.
       01 PRT-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK   PIC 9(4) VALUE 5.
       01 A    PIC 9 VALUE 5.
       01 B    PIC 9 VALUE 9.
       01 C    PIC 9 VALUE 0.
       01 D    PIC 9 VALUE 0.
       01 F    PIC X VALUE "-".
       01 G    PIC X VALUE "-".
       01 S1   PIC X(4) VALUE "ABCD".
       01 S2   PIC X(2) VALUE SPACES.
       01 T-AREA VALUE "ABC".
          05 T-E PIC X OCCURS 3 INDEXED BY TI.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD A TO B
               ON SIZE ERROR MOVE "S" TO F
               ON SIZE ERROR MOVE "T" TO F
           END-ADD
           STOP RUN.
      *>--- test
      *> id: pb3830-size-error-binds-inward
      *> rules: [GR-14.5.3.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB3830. ISO 14.5.3.3 (its closing paragraph, after list item 4):
      *> "Any phrase encountered is the next phrase of the most-recently
      *> preceding unterminated statement with which that phrase may be
      *> syntactically associated. If all permitted occurrences of a phrase
      *> have already been specified for a given statement, a subsequent
      *> occurrence of that phrase is not syntactically associated with that
      *> statement." (cite.py --check 14.5.3.3 -> OK; cite.py labels the
      *> paragraph "4)", the rendered page prints it unindented after 4) b).)
      *> ISO 14.5.1: "Any statement with a conditional phrase that is not
      *> terminated by its explicit scope terminator is a conditional
      *> statement" (cite.py --check 14.5.1 -> OK).
      *>
      *> the SUBTRACT/ADD shape of the fuzz finding: the inner statement is the most-recently preceding
      *> unterminated statement that may take the NOT (or the second) phrase,
      *> so the phrase is ITS phrase; with no END- of its own it is then a
      *> conditional statement inside an imperative-statement, which 14.5.1
      *> does not allow. Refused COBOL2796 at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3830N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB3830N1S.TMP"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RELF ASSIGN TO "PB3830N1R.TMP"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
           SELECT PRTF ASSIGN TO "PB3830N1P.TMP"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD SF.
       01 SF-REC PIC X(4).
       FD RELF.
       01 RELF-REC PIC X(4).
       FD PRTF LINAGE IS 2 LINES.
       01 PRT-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK   PIC 9(4) VALUE 5.
       01 A    PIC 9 VALUE 5.
       01 B    PIC 9 VALUE 9.
       01 C    PIC 9 VALUE 0.
       01 D    PIC 9 VALUE 0.
       01 F    PIC X VALUE "-".
       01 G    PIC X VALUE "-".
       01 S1   PIC X(4) VALUE "ABCD".
       01 S2   PIC X(2) VALUE SPACES.
       01 T-AREA VALUE "ABC".
          05 T-E PIC X OCCURS 3 INDEXED BY TI.
       PROCEDURE DIVISION.
       MAIN-P.
           SUBTRACT A FROM C
               ON SIZE ERROR ADD 1 TO D
               NOT ON SIZE ERROR MOVE "N" TO F
           END-SUBTRACT
           STOP RUN.
      *>--- test
      *> id: pb3830-size-error-reversed-binds-inward
      *> rules: [GR-14.5.3.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB3830. ISO 14.5.3.3 (its closing paragraph, after list item 4):
      *> "Any phrase encountered is the next phrase of the most-recently
      *> preceding unterminated statement with which that phrase may be
      *> syntactically associated. If all permitted occurrences of a phrase
      *> have already been specified for a given statement, a subsequent
      *> occurrence of that phrase is not syntactically associated with that
      *> statement." (cite.py --check 14.5.3.3 -> OK; cite.py labels the
      *> paragraph "4)", the rendered page prints it unindented after 4) b).)
      *> ISO 14.5.1: "Any statement with a conditional phrase that is not
      *> terminated by its explicit scope terminator is a conditional
      *> statement" (cite.py --check 14.5.1 -> OK).
      *>
      *> the reversed order (5.2.6.4 choice indicators): the inner statement is the most-recently preceding
      *> unterminated statement that may take the NOT (or the second) phrase,
      *> so the phrase is ITS phrase; with no END- of its own it is then a
      *> conditional statement inside an imperative-statement, which 14.5.1
      *> does not allow. Refused COBOL2796 at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3830N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB3830N2S.TMP"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RELF ASSIGN TO "PB3830N2R.TMP"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
           SELECT PRTF ASSIGN TO "PB3830N2P.TMP"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD SF.
       01 SF-REC PIC X(4).
       FD RELF.
       01 RELF-REC PIC X(4).
       FD PRTF LINAGE IS 2 LINES.
       01 PRT-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK   PIC 9(4) VALUE 5.
       01 A    PIC 9 VALUE 5.
       01 B    PIC 9 VALUE 9.
       01 C    PIC 9 VALUE 0.
       01 D    PIC 9 VALUE 0.
       01 F    PIC X VALUE "-".
       01 G    PIC X VALUE "-".
       01 S1   PIC X(4) VALUE "ABCD".
       01 S2   PIC X(2) VALUE SPACES.
       01 T-AREA VALUE "ABC".
          05 T-E PIC X OCCURS 3 INDEXED BY TI.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD A TO B
               NOT ON SIZE ERROR DIVIDE A INTO D
               ON SIZE ERROR MOVE "S" TO F
           END-ADD
           STOP RUN.
      *>--- test
      *> id: pb3830-write-advancing-invalid-key
      *> rules: [GR-14.5.3.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB3830, branch review R1-1. ISO 14.5.3.3: "Any phrase
      *> encountered is the next phrase of the most-recently preceding
      *> unterminated statement with which that phrase may be syntactically
      *> associated." (cite.py --check 14.5.3.3 -> OK.) A phrase may be
      *> associated with a statement only when a general format of the
      *> statement prints it beside everything the statement already wrote.
      *> WRITE ... ADVANCING is Format 1 only (14.9.51.2), which prints no
      *> INVALID KEY phrase.
      *> No other statement is open, so the phrase may be syntactically
      *> associated with no statement: refused COBOL2269 (the
      *> statement-format-shape code) at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3830S3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXG ASSIGN TO "PB3830S3G.TMP"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IXG-KEY.
           SELECT PRT ASSIGN TO "PB3830S3P.TMP"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  IXG.
       01  IXG-REC.
           05 IXG-KEY PIC X(4).
       FD  PRT.
       01  PRT-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  F    PIC X VALUE "-".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           WRITE PRT-REC AFTER ADVANCING 1 LINE
               INVALID KEY MOVE "I" TO F
           END-WRITE
           STOP RUN.
      *>--- test
      *> id: pb3830_call_on_overflow_2023
      *> rules: [GR-14.5.3.3-4]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB3830. ISO 14.5.3.3 (its closing paragraph, after list item 4):
      *> "Any phrase encountered is the next phrase of the most-recently
      *> preceding unterminated statement with which that phrase may be
      *> syntactically associated. If all permitted occurrences of a phrase
      *> have already been specified for a given statement, a subsequent
      *> occurrence of that phrase is not syntactically associated with that
      *> statement." (cite.py --check 14.5.3.3 -> OK; cite.py labels the
      *> paragraph "4)", the rendered page prints it unindented after 4) b).)
      *> ISO 14.5.1: "Any statement with a conditional phrase that is not
      *> terminated by its explicit scope terminator is a conditional
      *> statement" (cite.py --check 14.5.1 -> OK).
      *>
      *> CALL prints [ ON OVERFLOW imperative-statement-1 ] in its 85-2014
      *> format only (ISO/IEC 1989:2002 14.8.4.1 Format 1; removed at 2023,
      *> Annex E.2 item 1c). At 2023 no CALL format prints it, so the ON
      *> OVERFLOW below may not be syntactically associated with the CALL and
      *> is the STRING's: "ABCD" overflows S2 and F becomes "O". Below 2023
      *> it is the CALL's, which makes that CALL a conditional statement in
      *> NOT ON OVERFLOW's imperative-statement (pb3830-call-on-overflow-85).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3830CO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB3830COS.TMP"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RELF ASSIGN TO "PB3830COR.TMP"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
           SELECT PRTF ASSIGN TO "PB3830COP.TMP"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD SF.
       01 SF-REC PIC X(4).
       FD RELF.
       01 RELF-REC PIC X(4).
       FD PRTF LINAGE IS 2 LINES.
       01 PRT-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK   PIC 9(4) VALUE 5.
       01 A    PIC 9 VALUE 5.
       01 B    PIC 9 VALUE 9.
       01 C    PIC 9 VALUE 0.
       01 D    PIC 9 VALUE 0.
       01 F    PIC X VALUE "-".
       01 G    PIC X VALUE "-".
       01 S1   PIC X(4) VALUE "ABCD".
       01 S2   PIC X(2) VALUE SPACES.
       01 T-AREA VALUE "ABC".
          05 T-E PIC X OCCURS 3 INDEXED BY TI.
       PROCEDURE DIVISION.
       MAIN-P.
           STRING S1 DELIMITED BY SIZE INTO S2
               NOT ON OVERFLOW CALL "PB3830YY"
               ON OVERFLOW MOVE "O" TO F
           END-STRING
           DISPLAY "F=" F
           GOBACK.
       END PROGRAM PB3830CO.
      *>--- test
      *> id: pb3830_compute_zero_size_error
      *> rules: [GR-14.5.3.3-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB3830, branch review R2-1. ISO 8.8.1.1: "An arithmetic
      *> expression may be ... the figurative constant ZERO (ZEROS, ZEROES)"
      *> (cite.py --check 8.8.1.1 -> OK), so COMPUTE X = ZERO is a Format 1
      *> (arithmetic-compute) COMPUTE, whose general format prints the SIZE
      *> ERROR pair (14.9.8.2). ISO 14.5.3.3: "Any phrase encountered is the
      *> next phrase of the most-recently preceding unterminated statement
      *> with which that phrase may be syntactically associated" (cite.py
      *> --check 14.5.3.3 -> OK): each phrase after COMPUTE X = ZERO is the
      *> COMPUTE's. The compiler parses a bare ZERO through COMPUTE's
      *> boolean-expression alternative, and refused legs 1-3 (COBOL2269)
      *> until the phrase association asked what the source wrote.
      *> Expected values: ZERO is the numeric value 0 here (8.3.3.6.4 4),
      *> cite.py OK), which fits PIC 9(4): no size error, so NOT ON SIZE
      *> ERROR runs and X becomes 0. Leg 4: 9 + 1 is "further from zero than
      *> permitted for the associated resultant data item" PIC 9 (14.7.5
      *> 3), cite.py OK): the ADD takes ON SIZE ERROR, whose COMPUTE, closed
      *> by END-COMPUTE, takes its own NOT ON SIZE ERROR; the ADD's NOT ON
      *> SIZE ERROR follows the END-COMPUTE and is the ADD's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3830CZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F    PIC X VALUE "-".
       01  N    PIC 9 VALUE 9.
       01  X    PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
      *> Leg 1: both phrases, in the standard's order.
           COMPUTE X = ZERO
               ON SIZE ERROR MOVE "S" TO F
               NOT ON SIZE ERROR MOVE "N" TO F
           END-COMPUTE
           DISPLAY "1 F=" F " X=" X.
      *> Leg 2: NOT ON SIZE ERROR alone, spelled ZEROES.
           MOVE "-" TO F
           MOVE 7 TO X
           COMPUTE X = ZEROES
               NOT ON SIZE ERROR MOVE "N" TO F
           END-COMPUTE
           DISPLAY "2 F=" F " X=" X.
      *> Leg 3: the two phrases reversed, spelled ZEROS.
           MOVE "-" TO F
           MOVE 7 TO X
           COMPUTE X = ZEROS
               NOT ON SIZE ERROR MOVE "N" TO F
               ON SIZE ERROR MOVE "S" TO F
           END-COMPUTE
           DISPLAY "3 F=" F " X=" X.
      *> Leg 4: nested in the ADD's ON SIZE ERROR, closed by END-COMPUTE.
           MOVE "-" TO F
           MOVE 7 TO X
           ADD 1 TO N
               ON SIZE ERROR
                   COMPUTE X = ZERO
                       ON SIZE ERROR MOVE "S" TO F
                       NOT ON SIZE ERROR MOVE "Z" TO F
                   END-COMPUTE
               NOT ON SIZE ERROR MOVE "N" TO F
           END-ADD
           DISPLAY "4 F=" F " X=" X.
           GOBACK.
       END PROGRAM PB3830CZ.
      *>--- test
      *> id: pb3830_phrase_association
      *> rules: [GR-14.5.3.3-4]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB3830. ISO 14.5.3.3 (its closing paragraph, after list item 4):
      *> "Any phrase encountered is the next phrase of the most-recently
      *> preceding unterminated statement with which that phrase may be
      *> syntactically associated. If all permitted occurrences of a phrase
      *> have already been specified for a given statement, a subsequent
      *> occurrence of that phrase is not syntactically associated with that
      *> statement." (cite.py --check 14.5.3.3 -> OK; cite.py labels the
      *> paragraph "4)", the rendered page prints it unindented after 4) b).)
      *> ISO 14.5.1: "Any statement with a conditional phrase that is not
      *> terminated by its explicit scope terminator is a conditional
      *> statement" (cite.py --check 14.5.1 -> OK).
      *>
      *> Each leg nests a statement in a [NOT] phrase of another. Legs 1-6:
      *> the inner statement cannot take the phrase that follows it (STRING
      *> has no SIZE ERROR phrase, ADD no OVERFLOW, EXCEPTION, AT END or WHEN
      *> phrase), so the phrase is the OUTER statement's and the program is
      *> legal; a compiler that gave it to the inner statement refuses it.
      *> Legs 7-8: the inner ADD CAN take NOT ON SIZE ERROR, so the phrase
      *> and the END-ADD after it are the INNER ADD's, and the outer ADD's
      *> ON SIZE ERROR runs to the period (14.5.3.3 3)). The outward reading
      *> prints "7 C=1 F=-" and "8 NOT REACHED"; the rule prints the .out.
      *> Expected values: 5 + 9 is too large for PIC 9, so ADD A TO B takes
      *> ON SIZE ERROR and leaves B unchanged (14.7.5); "ABCD" overflows the
      *> two-character S2 (14.9.43.4); a CALL of a program that does not
      *> exist takes ON EXCEPTION (14.9.4.4); READ of an empty file takes
      *> AT END; the SEARCH finds "C" at the third element.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3830PA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB3830PAS.TMP"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RELF ASSIGN TO "PB3830PAR.TMP"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
           SELECT PRTF ASSIGN TO "PB3830PAP.TMP"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD SF.
       01 SF-REC PIC X(4).
       FD RELF.
       01 RELF-REC PIC X(4).
       FD PRTF LINAGE IS 2 LINES.
       01 PRT-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK   PIC 9(4) VALUE 5.
       01 A    PIC 9 VALUE 5.
       01 B    PIC 9 VALUE 9.
       01 C    PIC 9 VALUE 0.
       01 D    PIC 9 VALUE 0.
       01 F    PIC X VALUE "-".
       01 G    PIC X VALUE "-".
       01 S1   PIC X(4) VALUE "ABCD".
       01 S2   PIC X(2) VALUE SPACES.
       01 T-AREA VALUE "ABC".
          05 T-E PIC X OCCURS 3 INDEXED BY TI.
       01  B-E PIC X.
       01  C-E PIC X.
       01  D-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
      * 1-2. NOT ON SIZE ERROR after a STRING is the ADD's phrase.
           ADD A TO B
               ON SIZE ERROR STRING S1 DELIMITED BY SIZE INTO S2
               NOT ON SIZE ERROR MOVE "N" TO F
           END-ADD
           MOVE B TO B-E
           DISPLAY "1 B=" B-E " F=" F " S2=" S2
           ADD 1 TO C
               ON SIZE ERROR STRING S1 DELIMITED BY SIZE INTO S2
               NOT ON SIZE ERROR MOVE "N" TO F
           END-ADD
           MOVE C TO C-E
           DISPLAY "2 C=" C-E " F=" F
      * 3. NOT ON OVERFLOW after an ADD is the STRING's phrase.
           MOVE SPACES TO S2
           STRING S1 DELIMITED BY SIZE INTO S2
               ON OVERFLOW ADD 1 TO D
               NOT ON OVERFLOW MOVE "N" TO G
           END-STRING
           MOVE D TO D-E
           DISPLAY "3 D=" D-E " G=" G
      * 4. NOT ON EXCEPTION after an ADD is the CALL's phrase.
           CALL "PB3830XX"
               ON EXCEPTION ADD 1 TO D
               NOT ON EXCEPTION MOVE "N" TO G
           END-CALL
           MOVE D TO D-E
           DISPLAY "4 D=" D-E " G=" G
      * 5. NOT AT END after an ADD is the READ's phrase.
           OPEN OUTPUT SF
           CLOSE SF
           OPEN INPUT SF
           READ SF
               AT END ADD 1 TO D
               NOT AT END MOVE "N" TO G
           END-READ
           CLOSE SF
           MOVE D TO D-E
           DISPLAY "5 D=" D-E " G=" G
      * 6. WHEN after an ADD in SEARCH's AT END is the SEARCH's phrase.
           SET TI TO 1
           SEARCH T-E
               AT END ADD 1 TO D
               WHEN T-E (TI) = "C" MOVE "W" TO G
           END-SEARCH
           MOVE D TO D-E
           DISPLAY "6 D=" D-E " G=" G
           MOVE 0 TO C
           MOVE "-" TO F.
      * 7. The inner ADD takes NOT ON SIZE ERROR and END-ADD; the
      *    DISPLAY is in the outer ON SIZE ERROR (size error here).
           ADD A TO B
               ON SIZE ERROR ADD 1 TO C
                   NOT ON SIZE ERROR MOVE "N" TO F
               END-ADD
               MOVE C TO C-E
               DISPLAY "7 C=" C-E " F=" F.
      * 8. The same shape with no size error: nothing in the outer
      *    ON SIZE ERROR runs, so F keeps "N" and no line 8 prints.
           MOVE 1 TO B.
           ADD A TO B
               ON SIZE ERROR ADD 1 TO C
                   NOT ON SIZE ERROR MOVE "Y" TO F
               END-ADD
               DISPLAY "8 NOT REACHED".
           MOVE B TO B-E
           DISPLAY "8 B=" B-E " F=" F.
           EXIT PROGRAM.
       END PROGRAM PB3830PA.
      *>--- test
      *> id: pb3830_phrase_format_selectors
      *> rules: [GR-14.5.3.3-4]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB3830, branch review R1-1. ISO 14.5.3.3: "Any phrase
      *> encountered is the next phrase of the most-recently preceding
      *> unterminated statement with which that phrase may be syntactically
      *> associated." (cite.py --check 14.5.3.3 -> OK.) Whether a phrase MAY
      *> be associated with a statement is decided by the statement's
      *> general formats, and a format is chosen by everything the statement
      *> wrote, not by its phrases alone: READ NEXT is Format 1 only, which
      *> prints no INVALID KEY phrase, and READ ... KEY IS is Format 2 only,
      *> which prints no AT END phrase (14.9.30.2); WRITE ... ADVANCING is
      *> Format 1 only, which prints no INVALID KEY phrase (14.9.51.2).
      *> So in each leg the inner statement may NOT take the phrase that
      *> follows it, the phrase and the END- after it are the OUTER
      *> statement's, and the program is legal.
      *> Expected values: RELF holds record 1 only. Leg 1: the random READ
      *> of record 1 succeeds, so NOT INVALID KEY runs (14.9.30.4 GR13 c)).
      *> Leg 2: after a fresh OPEN the READ NEXT returns record 1, so NOT AT
      *> END runs (the same GR13 c)). Leg 3: record 2 does not exist, so the
      *> WRITE succeeds and NOT INVALID KEY runs (9.1.14 2)). A compiler
      *> that gave the phrase to the inner statement runs neither phrase in
      *> legs 1 and 3 and refuses leg 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3830FS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "PB3830FSR.TMP"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
           SELECT IXG ASSIGN TO "PB3830FSG.TMP"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IXG-KEY
               FILE STATUS IS FS2.
           SELECT PRT ASSIGN TO "PB3830FSP.TMP"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS3.
       DATA DIVISION.
       FILE SECTION.
       FD  RELF.
       01  RELF-REC PIC X(4).
       FD  IXG.
       01  IXG-REC.
           05 IXG-KEY PIC X(4).
       FD  PRT.
       01  PRT-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK   PIC 9(4) VALUE 1.
       01  FS   PIC XX.
       01  FS2  PIC XX.
       01  FS3  PIC XX.
       01  F    PIC X VALUE "-".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U1 SECTION.
      *> COBOL-85 (1985:IX.4.5.3 SR7) makes AT END or INVALID KEY mandatory where no applicable USE procedure is
      *> specified: the inner READ and WRITE below are the statements under test and name no such phrase, so this
      *> procedure is their applicable one. It does nothing.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RELF IXG PRT.
       U1-P.
           CONTINUE.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT RELF
           MOVE "AAAA" TO RELF-REC
           WRITE RELF-REC INVALID KEY CONTINUE END-WRITE
           CLOSE RELF
           OPEN OUTPUT IXG
           CLOSE IXG
           OPEN I-O RELF
           OPEN INPUT IXG
           OPEN OUTPUT PRT.
      *> Leg 1: READ NEXT selects Format 1, which prints no INVALID KEY.
           MOVE 1 TO RK
           READ RELF
               INVALID KEY READ IXG NEXT RECORD
               NOT INVALID KEY MOVE "N" TO F
           END-READ.
           DISPLAY "1 F=" F.
      *> Leg 2: KEY IS selects Format 2, which prints no AT END.
           MOVE "-" TO F
           CLOSE RELF
           OPEN I-O RELF
           READ RELF NEXT RECORD
               AT END READ IXG KEY IS IXG-KEY
               NOT AT END MOVE "N" TO F
           END-READ.
           DISPLAY "2 F=" F.
      *> Leg 3: ADVANCING selects WRITE Format 1: no INVALID KEY.
           MOVE "-" TO F
           MOVE 2 TO RK
           WRITE RELF-REC
               INVALID KEY WRITE PRT-REC AFTER ADVANCING 1 LINE
               NOT INVALID KEY MOVE "N" TO F
           END-WRITE.
           DISPLAY "3 F=" F.
           CLOSE RELF IXG PRT.
           EXIT PROGRAM.
       END PROGRAM PB3830FS.
      *>--- test
      *> id: pb3830_phrase_format_selectors_2002
      *> rules: [GR-14.5.3.3-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB3830, branch review R1-1: the format selectors COBOL 2002
      *> introduced. ISO 14.5.3.3: "Any phrase encountered is the next
      *> phrase of the most-recently preceding unterminated statement with
      *> which that phrase may be syntactically associated." (cite.py
      *> --check 14.5.3.3 -> OK.) READ PREVIOUS and READ ... ADVANCING ON
      *> LOCK are Format 1 only, which prints no INVALID KEY phrase
      *> (14.9.30.2); a COMPUTE whose right side is a boolean-expression is
      *> Format 2 (boolean-compute), which prints no SIZE ERROR phrase
      *> (14.9.8.2). So in each leg the phrase after the inner statement and
      *> the END- after it are the OUTER statement's: the program is legal.
      *> Expected values: RELF holds record 1 only, so the random READ
      *> succeeds and NOT INVALID KEY runs (14.9.30.4 GR13 c)); 0 + 1 fits
      *> PIC 9, so the ADD has no size error and NOT ON SIZE ERROR runs
      *> (14.7.5). The inner statements never execute.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3830F2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "PB3830F2R.TMP"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
           SELECT IXG ASSIGN TO "PB3830F2G.TMP"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IXG-KEY
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD  RELF.
       01  RELF-REC PIC X(4).
       FD  IXG.
       01  IXG-REC.
           05 IXG-KEY PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK   PIC 9(4) VALUE 1.
       01  FS   PIC XX.
       01  FS2  PIC XX.
       01  F    PIC X VALUE "-".
       01  N    PIC 9 VALUE 0.
       01  B1   PIC 1(4) VALUE B"1100".
       01  B2   PIC 1(4) VALUE B"1010".
       01  B3   PIC 1(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RELF
           MOVE "AAAA" TO RELF-REC
           WRITE RELF-REC
           CLOSE RELF
           OPEN OUTPUT IXG
           CLOSE IXG
           OPEN I-O RELF
           OPEN INPUT IXG.
      *> Leg 1: READ PREVIOUS selects Format 1: no INVALID KEY.
           READ RELF
               INVALID KEY READ IXG PREVIOUS RECORD
               NOT INVALID KEY MOVE "N" TO F
           END-READ.
           DISPLAY "1 F=" F.
      *> Leg 2: ADVANCING ON LOCK selects Format 1: no INVALID KEY.
           MOVE "-" TO F
           READ RELF
               INVALID KEY READ IXG ADVANCING ON LOCK
               NOT INVALID KEY MOVE "N" TO F
           END-READ.
           DISPLAY "2 F=" F.
      *> Leg 3: a boolean-expression selects COMPUTE Format 2: no SIZE
      *> ERROR phrase.
           MOVE "-" TO F
           ADD 1 TO N
               ON SIZE ERROR COMPUTE B3 = B1 B-AND B2
               NOT ON SIZE ERROR MOVE "N" TO F
           END-ADD.
           DISPLAY "3 F=" F " N=" N.
           CLOSE RELF IXG.
           GOBACK.
       END PROGRAM PB3830F2.
