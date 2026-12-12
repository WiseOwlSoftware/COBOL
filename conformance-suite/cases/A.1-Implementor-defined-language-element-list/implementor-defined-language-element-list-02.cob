      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1_margin_r_program_text_area
      *> rules: [DOC-A.1-158]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:6.3.1 margin R — the rightmost character position of the
      *> program-text area (Annex A.1 item 158; docs/CONFORMANCE.md
      *> DOC-A.1-158). ⛔ THIS FILE IS FIXED-FORM ON PURPOSE: columns 1-6
      *> carry a sequence number and columns 73+ carry text that is NOT
      *> program text and shall be ignored.
      *
      *> THE RULE. §2023:6.3.1: "Margin R is immediately to the right of
      *> the rightmost character position of the program-text area. The
      *> rightmost character position of the program-text area is a
      *> fixed position defined by the implementor." and "The
      *> program-text area begins in character position 8 and
      *> terminates with the character position immediately to the left
      *> of margin R." §2023:6.3.4 lists what the program-text area may
      *> contain; nothing in §2023:6.3 gives any meaning to characters
      *> outside it, and nothing makes them an error.
      *> WiseOwl COBOL's determination: the rightmost character position is
      *> COLUMN 72, so the program-text area is columns 8-72 and columns
      *> 73 onward are outside the program text and are DISCARDED.
      *
      *> STILL-IN / no PAST-R line - the DISCRIMINATOR. Line 000900
      *>   carries a complete, output-producing DISPLAY statement that
      *>   starts at column 73. If margin R stood anywhere to the right
      *>   of column 72 that statement would be program text and the run
      *>   would print PAST-R; the expected output has no such line.
      *>   (A margin R to the LEFT of 72 is refuted by the next leg.)
      *> AT-COL-72 - the BOUNDARY. Line 001000's statement ENDS exactly
      *>   at column 72: its closing period is the 72nd character.
      *>   Column 72 is therefore INSIDE the program-text area; a margin
      *>   R at column 71 or below would cut the period and the program
      *>   would not compile. The two legs pin the rightmost position
      *>   at 72 from both sides.
      *> T - a literal that ENDS inside the area, with characters
      *>   immediately past column 72: they neither extend the literal
      *>   nor become tokens. W-T is PIC X(10) and receives exactly the
      *>   10 in-area characters.
000100 IDENTIFICATION DIVISION.                                         IGNORED1
000200 PROGRAM-ID. L1MRG01.                                             IGNORED2
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 W-T PIC X(10) VALUE "unset".
000600 PROCEDURE DIVISION.
000700 MAIN.
000800     DISPLAY "IN-AREA".
000900     DISPLAY "STILL-IN".                                          DISPLAY "PAST-R".
001000                                              DISPLAY "AT-COL-72".+++ IGNORED PAST MARGIN R
001100     MOVE "abcdefghij" TO W-T.                                    ZZZZZZZZ
001200     DISPLAY "T=[" W-T "]".
001300     GOBACK.
       END PROGRAM L1MRG01.
      *>--- test
      *> id: pb2555-statement-cut-at-margin-r
      *> rules: [DOC-A.1-158]
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 6.3.1 (Annex A.1 item 158): margin R is position 72 here, and text past it is not
      *> program text. The CALL below is complete only with BY CONTENT WS-REPLY, which stands from position
      *> 73 and is therefore ignored: the statement ends after BY, and the parse fails at STOP (kb/Work PB2555
      *> adds the note COBOL5788 beside the error, pinned by unit:MarginRCutNoteTests).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2555N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(8) VALUE "MSG".
       01 WS-REPLY PIC X(8).
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING WS-MSG                               BY CONTENT WS-REPLY
           STOP RUN.
      *>--- test
      *> id: pb2555-word-cut-by-margin-r
      *> rules: [DOC-A.1-158]
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 6.3.1 (Annex A.1 item 158): margin R is position 72 here. END-SEND begins at
      *> position 66, so the program-text area holds END-SEN and the D. stands past margin R, ignored: the
      *> statement is followed by the word END-SEN (kb/Work PB2555 adds the note COBOL5788 beside the error).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2555N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(8) VALUE "MSG".
       01 WS-REPLY PIC X(8).
       PROCEDURE DIVISION.
           SEND TO LINAGE-COUNTER FROM WS-MSG RETURNING WS-REPLY END-SEND.
           STOP RUN.
      *>--- test
      *> id: pb2555_text_past_margin_r_is_ignored
      *> rules: [DOC-A.1-158]
      *> accept: [85]
      *> portable: unverified
      *> main: yes
      *>---
      *> ISO/IEC 1989:2023 6.3.1: the program-text area terminates with the character position immediately
      *> to the left of margin R, and the rightmost position is the implementor's (Annex A.1 item 158: here
      *> position 72, docs/CONFORMANCE.md DOC-A.1-158). What a line carries past it is not program text.
      *>   cite.py --check 6.3.1 'The program-text area begins in character position 8 and terminates
      *>   with the character position immediately to the left of margin R.'  -> OK
      *> The DISPLAY statement below ends at position 72 with the literal "A"; "B" stands from position
      *> 74, past margin R, so it is not part of the statement and the line shows A, not AB. The same
      *> holds of the identification tag every line carries in positions 73-80. If the reference format
      *> read past margin R the output would be AB (DISPLAY of two literals).
      *> Derivation: OUT=[A]
       IDENTIFICATION DIVISION.                                         PB255501
       PROGRAM-ID. PB2555P.                                             PB255502
       PROCEDURE DIVISION.                                              PB255503
       PB4305-LEAD.
           DISPLAY "A"                                                   "B"
           STOP RUN.                                                    PB255505
      *>--- test
      *> id: pb4372-statement-only-past-margin-r
      *> rules: [DOC-A.1-158]
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 6.3.1 (Annex A.1 item 158): margin R is position 72 here, and text past it is not
      *> program text. The line after BY holds CONTENT WS-REPLY ONLY from position 73, so the reference format
      *> reads it as blank, the CALL ends after BY, and the parse fails at STOP (kb/Work PB4372 names the
      *> blank line in the note COBOL5788 beside the error, pinned by unit:MarginRCutNoteTests).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4372N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(8) VALUE "MSG".
       01 WS-REPLY PIC X(8).
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING WS-MSG BY
                                                                        CONTENT WS-REPLY
           STOP RUN.
      *>--- test
      *> id: pb4412-past-margin-r-in-debugging-line
      *> rules: [DOC-A.1-158]
      *> accept: [85, 2002]
      *> portable: unverified
      *>---
      *> COBOL-85 debugging line (the fixed-form indicator D, obsolete in 2002 and removed in 2014;
      *> kb/Work PB1705, docs/CONFORMANCE.md D-DEBUG): the program names no WITH DEBUGGING MODE, so the D
      *> line is a comment line. Its text lies ONLY past margin R (position 72 here, Annex A.1 item 158),
      *> where nothing is program text anyway; the
      *> program is accepted and shows OK. (kb/Work PB4412: the note COBOL5788 never asks about the line of a
      *> unit without the mode, pinned by unit:MarginRCutNoteTests.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4412A2.
       PROCEDURE DIVISION.
      D                                                                 DISPLAY "TRACE"
       PB4305-LEAD.
           DISPLAY "OK".
           EXIT PROGRAM.
       END PROGRAM PB4412A2.
      *>--- test
      *> id: pb4412-past-margin-r-in-omitted-branch
      *> rules: [DOC-A.1-158]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 7.3.16.4 GR 3: the constant-conditional-expression is FALSE (TRACING is not
      *> defined), so all lines of text-1 are omitted from the resultant text. The line inside the branch
      *> holds text ONLY past margin R (position 72 here, Annex A.1 item 158, 6.3.1), so it reads as blank
      *> in any case; the program is accepted and shows OK. (kb/Work PB4412: the note COBOL5788 that names a
      *> vanished statement beside a syntax error never asks about this line, pinned by
      *> unit:MarginRCutNoteTests.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4412A1.
       PROCEDURE DIVISION.
       >>IF TRACING IS DEFINED
                                                                        DISPLAY "TRACE"
       >>END-IF
           DISPLAY "OK".
           GOBACK.
       END PROGRAM PB4412A1.
      *>--- test
      *> id: pb4412-vanished-statement-beside-debugging-line
      *> rules: [DOC-A.1-158]
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 6.3.1 (Annex A.1 item 158). As pb4412-vanished-statement-beside-omitted-branch,
      *> with a debugging line in place of the omitted branch: the program names no WITH DEBUGGING MODE, so
      *> the D line is a comment line and the note COBOL5788 (kb/Work PB4412) names the LIVE line only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4412N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(8) VALUE "MSG".
       01 WS-REPLY PIC X(8).
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING WS-MSG BY
      D                                                                 DISPLAY "TRACE"
                                                                        CONTENT WS-REPLY
           STOP RUN.
      *>--- test
      *> id: pb4412-vanished-statement-beside-omitted-branch
      *> rules: [DOC-A.1-158]
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 6.3.1 (Annex A.1 item 158) and 7.3.16.4 GR 3. The CALL ends after BY because the
      *> line that holds CONTENT WS-REPLY ONLY past margin R reads as blank; the false >>IF branch above it
      *> is omitted, its own past-margin-R line with it. The parse fails at STOP, and the note COBOL5788
      *> (kb/Work PB4412) names the LIVE line only, pinned by unit:MarginRCutNoteTests.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4412N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(8) VALUE "MSG".
       01 WS-REPLY PIC X(8).
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING WS-MSG BY
       >>IF TRACING IS DEFINED
                                                                        DISPLAY "TRACE"
       >>END-IF
                                                                        CONTENT WS-REPLY
           STOP RUN.
      *>--- test
      *> id: pb4999-token-cut-at-margin-r
      *> rules: [DOC-A.1-158]
      *> accept: [85, 2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 6.3.1 (A.1 item 158): margin R is position 72.
      *>   cite.py --check 6.3.1 'Margin R is immediately to the right
      *>   of the rightmost character position of the program-text
      *>   area.'  -> OK
      *> The COMPUTE below has its '.' at position 72 and its '7' at
      *> position 73, past margin R, so the program text is
      *> COMPUTE X = Y ** 0. and the 7 is ignored. With Y = 4 the
      *> exponent 0 gives X = 1; had the 7 been read the exponent
      *> would be 0.7 and X = 4 ** 0.7 = 2.64, shown as 2 in PIC 9.
      *> kb/Work PB4999: COBOL6688 warns on that line (unit test).
      *> Derivation: OUT=[1]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4999P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y PIC 9 VALUE 4.
       01 X PIC 9.
       PROCEDURE DIVISION.
       PB4999-LEAD.
           COMPUTE X = Y ** 0                                          .7
           DISPLAY X.
           EXIT PROGRAM.
       END PROGRAM PB4999P.
      *>--- test
      *> id: pb5024-comment-entry-cut-at-margin-r
      *> rules: [DOC-A.1-158]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 6.3.1 (A.1 item 158): margin R is position 72.
      *>   cite.py --check 6.3.1 'Margin R is immediately to the right
      *>   of the rightmost character position of the program-text
      *>   area.'  -> OK
      *> The AUTHOR comment-entry below has a word ending at position
      *> 72 with more text at position 73. The text past margin R is
      *> dropped, and a comment-entry is commentary, so the cut
      *> changes no program and COBOL6688 is not given (kb/Work
      *> PB5024; unit test). The program runs as written.
      *> Derivation: OUT=[OK]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5024P.
       AUTHOR. SOME NAME THAT RUNS TO THE MARGIN                       XYZ-REST.
       PROCEDURE DIVISION.
       PB5024-MAIN.
           DISPLAY "OK"
           EXIT PROGRAM.
       END PROGRAM PB5024P.
      *>--- test
      *> id: pb2556_report_line_refusal_line_sequential
      *> rules: [DOC-A.1-159, GR-13.4.5.4-4]
      *> accept: [2023]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2556RL.
      *> ISO/IEC 1989:2023 §2023:13.4.5 FD entry GR4 (§2023:13.4.5.4: the report
      *> writer logical record structure is defined by the implementor,
      *> Annex A.1 item 159), with the file coded character set of
      *> Annex A.1 item 31 (owner decision kb/Work R47) and kb/Work
      *> PB2556.
      *>
      *> The determination (docs/CONFORMANCE.md DOC-A.1-159): a print
      *> line holding a character above U+00FF is NOT written, and the
      *> status the refusal sets in the report file's connector is '91'
      *> for EVERY report file, whatever ORGANIZATION it names - a
      *> report file is never a line sequential file to its connector,
      *> so the '71' of §2023:14.9.51.4 GR23 (a line sequential file's WRITE)
      *> is never the report writer's answer. A program cannot observe
      *> either value: GENERATE is not among the statements §2023:9.1.13.1
      *> lists as setting an I-O status, so the FILE STATUS item is not
      *> stored by it, and the refusal raises no exception condition, so
      *> no USE procedure of the file runs. What a program CAN observe,
      *> and what this test pins, is that on a report file declared
      *> ORGANIZATION LINE SEQUENTIAL with a FILE STATUS item and a USE
      *> AFTER STANDARD ERROR procedure:
      *>  - FILE STATUS reads '00' after every GENERATE and after CLOSE;
      *>  - the USE procedure never runs;
      *>  - the refused line leaves a BLANK line (§2023:14.9.51.4 GR15: the
      *>    unsuccessful write does not take place, its advance
      *>    included, so the next line's advance covers its slot).
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb2556rl.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-FS.
           SELECT CHK ASSIGN TO "pb2556rl.txt"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-A.
       FD  CHK.
       01  CHK-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS  PIC XX VALUE "zz".
       01  WS-EOF PIC X  VALUE "N".
       01  WS-A   PIC X(3).
       REPORT SECTION.
       RD  R-A PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(3) SOURCE WS-A.
       PROCEDURE DIVISION.
       DECLARATIVES.
       PRT-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON PRT.
       PRT-ERR-P.
           DISPLAY "USE RAN FS=" WS-FS.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           DISPLAY "OPEN FS=" WS-FS.
           INITIATE R-A.
           MOVE "A1B" TO WS-A.
           GENERATE DET.
           DISPLAY "GEN1 FS=" WS-FS.
           MOVE "A€B" TO WS-A.
           GENERATE DET.
           DISPLAY "GEN2 FS=" WS-FS.
           MOVE "C3D" TO WS-A.
           GENERATE DET.
           DISPLAY "GEN3 FS=" WS-FS.
           TERMINATE R-A.
           CLOSE PRT.
           DISPLAY "CLOSE FS=" WS-FS.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "[" CHK-REC "]"
               END-READ
           END-PERFORM.
           CLOSE CHK.
           GOBACK.
       END PROGRAM PB2556RL.
