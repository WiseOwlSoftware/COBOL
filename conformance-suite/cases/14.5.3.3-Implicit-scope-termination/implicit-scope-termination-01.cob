      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1528_device_operand_yields_phrase
      *> rules: [GR-14.5.3.3-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB1528. ISO 14.5.3.3 (its closing paragraph, after list item 4):
      *> "Any phrase encountered is the next phrase of the most-recently
      *> preceding unterminated statement with which that phrase may be
      *> syntactically associated." (cite.py --check 14.5.3.3 -> OK.)
      *> Only the screen formats of ACCEPT (14.9.1.2 Format 3) and DISPLAY
      *> (14.9.11.2 Format 2) print [NOT] ON EXCEPTION, and their operand is a
      *> screen-name. WS-MSG and WS-X are data items, so neither inner device
      *> statement may take the phrase that follows it: the phrase is the
      *> enclosing CALL's, and END-CALL closes the CALL. Why it can fail: a
      *> compiler that gives the phrase to the inner statement refuses the
      *> program (a screen format whose operand is no screen-name) or runs
      *> the CALL without its arm.
      *> Expected values: a CALL of a program that does not exist sets an
      *> EC-PROGRAM exception condition, and 14.9.4.4 3) h) 1.: "an ON
      *> EXCEPTION phrase is specified in the CALL statement, control is
      *> transferred to imperative-statement-1" (cite.py --check 14.9.4.4 ->
      *> OK), so leg 1 displays WS-MSG and leg 2 never runs its ACCEPT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1528DY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(5) VALUE "1 EXC".
       01 WS-X   PIC X VALUE "-".
       PROCEDURE DIVISION.
       MAIN-P.
      * 1. NOT ON EXCEPTION after a device DISPLAY of a data item.
           CALL "PB1528XX"
               ON EXCEPTION DISPLAY WS-MSG
               NOT ON EXCEPTION DISPLAY "1 NOT REACHED"
           END-CALL
      * 2. ON EXCEPTION after a device ACCEPT of a data item.
           CALL "PB1528XX"
               NOT ON EXCEPTION ACCEPT WS-X
               ON EXCEPTION DISPLAY "2 EXC X=" WS-X
           END-CALL
           GOBACK.
       END PROGRAM PB1528DY.
      *>--- test
      *> id: pb3830-at-end-binds-inward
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
      *> AT END / NOT AT END: the inner statement is the most-recently preceding
      *> unterminated statement that may take the NOT (or the second) phrase,
      *> so the phrase is ITS phrase; with no END- of its own it is then a
      *> conditional statement inside an imperative-statement, which 14.5.1
      *> does not allow. Refused COBOL2796 at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3830N6.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB3830N6S.TMP"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RELF ASSIGN TO "PB3830N6R.TMP"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
           SELECT PRTF ASSIGN TO "PB3830N6P.TMP"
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
           READ SF
               AT END READ SF
               NOT AT END MOVE "N" TO F
           STOP RUN.
      *>--- test
      *> id: pb3830-call-not-on-overflow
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
      *> no CALL format prints a NOT ON OVERFLOW phrase, and no other statement is open, so the phrase may be
      *> syntactically associated with no statement. Refused COBOL2269
      *> (the statement-format-shape code) at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3830U1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB3830U1S.TMP"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RELF ASSIGN TO "PB3830U1R.TMP"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
           SELECT PRTF ASSIGN TO "PB3830U1P.TMP"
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
           CALL "PB3830XX"
               NOT ON OVERFLOW MOVE "N" TO F
           END-CALL
           STOP RUN.
      *>--- test
      *> id: pb3830-call-on-overflow-85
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
      *> CALL prints [ ON OVERFLOW imperative-statement-1 ] in its 85-2014
      *> format only (ISO/IEC 1989:2002 14.8.4.1 Format 1; removed at 2023,
      *> Annex E.2 item 1c). At 2023 no CALL format prints it, so the ON
      *> OVERFLOW below may not be syntactically associated with the CALL and
      *> is the STRING's: "ABCD" overflows S2 and F becomes "O". Below 2023
      *> it is the CALL's, which makes that CALL a conditional statement in
      *> NOT ON OVERFLOW's imperative-statement (pb3830-call-on-overflow-85).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3830CN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB3830CNS.TMP"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RELF ASSIGN TO "PB3830CNR.TMP"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
           SELECT PRTF ASSIGN TO "PB3830CNP.TMP"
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
           STOP RUN.
      *>--- test
      *> id: pb3830-compute-boolean-size-error
      *> rules: [GR-14.5.3.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB3830, branch review R1-1. ISO 14.5.3.3: "Any phrase
      *> encountered is the next phrase of the most-recently preceding
      *> unterminated statement with which that phrase may be syntactically
      *> associated." (cite.py --check 14.5.3.3 -> OK.) A phrase may be
      *> associated with a statement only when a general format of the
      *> statement prints it beside everything the statement already wrote.
      *> A COMPUTE whose right side is a boolean-expression is Format 2
      *> (boolean-compute, 14.9.8.2), which prints no SIZE ERROR phrase.
      *> No other statement is open, so the phrase may be syntactically
      *> associated with no statement: refused COBOL2269 (the
      *> statement-format-shape code) from 2002. (Boolean operators
      *> are a COBOL 2002 introduction; 1985 prints no boolean
      *> COMPUTE, so at 85 the operator's COBOL0900 is the refusal,
      *> kb/Work PB6868: pb6868-compute-boolean-operator-size-error-85.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3830S4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B1   PIC 1(4) VALUE B"1100".
       01  B2   PIC 1(4) VALUE B"1010".
       01  B3   PIC 1(4).
       01  F    PIC X VALUE "-".
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE B3 = B1 B-AND B2
               ON SIZE ERROR MOVE "E" TO F
           END-COMPUTE
           STOP RUN.
      *>--- test
      *> id: pb3830-compute-zero-binds-inward
      *> rules: [GR-14.5.3.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB3830, branch review R2-1. ISO 8.8.1.1: "An arithmetic
      *> expression may be ... the figurative constant ZERO (ZEROS, ZEROES)"
      *> (cite.py --check 8.8.1.1 -> OK), so the inner COMPUTE X = ZERO is a
      *> Format 1 COMPUTE that may take NOT ON SIZE ERROR (14.9.8.2), exactly
      *> as COMPUTE X = 0 may. ISO 14.5.3.3: "Any phrase encountered is the
      *> next phrase of the most-recently preceding unterminated statement
      *> with which that phrase may be syntactically associated" (cite.py
      *> --check 14.5.3.3 -> OK), so the phrase is the COMPUTE's; with no
      *> END-COMPUTE the COMPUTE is then a conditional statement (14.5.1:
      *> "Any statement with a conditional phrase that is not terminated by
      *> its explicit scope terminator is a conditional statement", cite.py
      *> OK) inside the ADD's imperative-statement. Refused COBOL2796 at
      *> every edition. Before the fix the phrase silently went to the ADD
      *> and the program printed F=-, while COMPUTE X = 0 was refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3830N7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F    PIC X VALUE "-".
       01  N    PIC 9 VALUE 9.
       01  X    PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 1 TO N
               ON SIZE ERROR COMPUTE X = ZERO
               NOT ON SIZE ERROR MOVE "N" TO F
           END-ADD
           DISPLAY "F=" F
           STOP RUN.
      *>--- test
      *> id: pb3830-end-of-page-binds-inward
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
      *> AT END-OF-PAGE / NOT AT END-OF-PAGE: the inner statement is the most-recently preceding
      *> unterminated statement that may take the NOT (or the second) phrase,
      *> so the phrase is ITS phrase; with no END- of its own it is then a
      *> conditional statement inside an imperative-statement, which 14.5.1
      *> does not allow. Refused COBOL2796 at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3830N7.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB3830N7S.TMP"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RELF ASSIGN TO "PB3830N7R.TMP"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
           SELECT PRTF ASSIGN TO "PB3830N7P.TMP"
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
           OPEN OUTPUT PRTF
           WRITE PRT-REC
               AT END-OF-PAGE WRITE PRT-REC
               NOT AT END-OF-PAGE MOVE "N" TO F
           STOP RUN.
      *>--- test
      *> id: pb3830-exception-binds-inward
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
      *> ON EXCEPTION / NOT ON EXCEPTION: the inner statement is the most-recently preceding
      *> unterminated statement that may take the NOT (or the second) phrase,
      *> so the phrase is ITS phrase; with no END- of its own it is then a
      *> conditional statement inside an imperative-statement, which 14.5.1
      *> does not allow. Refused COBOL2796 at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3830N4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB3830N4S.TMP"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RELF ASSIGN TO "PB3830N4R.TMP"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
           SELECT PRTF ASSIGN TO "PB3830N4P.TMP"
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
           CALL "PB3830XX"
               ON EXCEPTION CALL "PB3830YY"
               NOT ON EXCEPTION MOVE "N" TO F
           STOP RUN.
      *>--- test
      *> id: pb3830-invalid-key-binds-inward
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
      *> INVALID KEY / NOT INVALID KEY: the inner statement is the most-recently preceding
      *> unterminated statement that may take the NOT (or the second) phrase,
      *> so the phrase is ITS phrase; with no END- of its own it is then a
      *> conditional statement inside an imperative-statement, which 14.5.1
      *> does not allow. Refused COBOL2796 at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3830N5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB3830N5S.TMP"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RELF ASSIGN TO "PB3830N5R.TMP"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
           SELECT PRTF ASSIGN TO "PB3830N5P.TMP"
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
           OPEN I-O RELF
           READ RELF
               INVALID KEY DELETE RELF RECORD
               NOT INVALID KEY MOVE "N" TO F
           END-READ
           STOP RUN.
      *>--- test
      *> id: pb3830-overflow-binds-inward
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
      *> ON OVERFLOW / NOT ON OVERFLOW: the inner statement is the most-recently preceding
      *> unterminated statement that may take the NOT (or the second) phrase,
      *> so the phrase is ITS phrase; with no END- of its own it is then a
      *> conditional statement inside an imperative-statement, which 14.5.1
      *> does not allow. Refused COBOL2796 at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3830N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB3830N3S.TMP"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RELF ASSIGN TO "PB3830N3R.TMP"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
           SELECT PRTF ASSIGN TO "PB3830N3P.TMP"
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
               ON OVERFLOW UNSTRING S1 INTO S2
               NOT ON OVERFLOW MOVE "N" TO F
           END-STRING
           STOP RUN.
      *>--- test
      *> id: pb3830-read-at-end-beside-invalid-key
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
      *> no READ format prints INVALID KEY beside AT END (14.9.30.2), and no other statement is open, so the phrase may be
      *> syntactically associated with no statement. Refused COBOL2269
      *> (the statement-format-shape code) at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3830U2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB3830U2S.TMP"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RELF ASSIGN TO "PB3830U2R.TMP"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
           SELECT PRTF ASSIGN TO "PB3830U2P.TMP"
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
           OPEN I-O RELF
           READ RELF
               AT END MOVE "E" TO F
               INVALID KEY MOVE "I" TO F
           END-READ
           STOP RUN.
      *>--- test
      *> id: pb3830-read-key-at-end
      *> rules: [GR-14.5.3.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB3830, branch review R1-1. ISO 14.5.3.3: "Any phrase
      *> encountered is the next phrase of the most-recently preceding
      *> unterminated statement with which that phrase may be syntactically
      *> associated." (cite.py --check 14.5.3.3 -> OK.) A phrase may be
      *> associated with a statement only when a general format of the
      *> statement prints it beside everything the statement already wrote.
      *> READ ... KEY IS is Format 2 only (14.9.30.2), which prints no AT
      *> END phrase.
      *> No other statement is open, so the phrase may be syntactically
      *> associated with no statement: refused COBOL2269 (the
      *> statement-format-shape code) at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3830S2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXG ASSIGN TO "PB3830S2G.TMP"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IXG-KEY.
           SELECT PRT ASSIGN TO "PB3830S2P.TMP"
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
           READ IXG KEY IS IXG-KEY
               AT END MOVE "E" TO F
           END-READ
           STOP RUN.
