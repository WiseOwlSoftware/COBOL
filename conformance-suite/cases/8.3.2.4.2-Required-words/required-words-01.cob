      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb2024-required-word-omitted
      *> rules: [SR-8.3.2.4.2-1]
      *> portable: unverified
      *>---
      *> MOVE WS-A WS-B - the underlined TO of MOVE Format 1 is omitted. Expected: refused at every
      *> edition.
      *> ISO 8.3.2.4.2 1) - required words: "Keywords. Within each format, such words are uppercase
      *> and underlined." ISO 5.2.2: keywords "are required in order to select the functionality
      *> associated with that keyword, subject to the conventions specified in 5.2.6"; no bracket or
      *> choice indicator holds TO apart from MOVE in ISO 14.9.25.2 Format 1
      *> "MOVE { identifier-1 / literal-1 } TO { identifier-2 } ...", so no convention lets it go.
      *>   cite.py: OK 8.3.2.4.2 1) (Required words)  OK 5.2.2 (Keywords)
      *> The rule holds across the grammar by measurement: scripts/spec/audit_grammar_optional_words.py
      *> joins every underlined word to the grammar and reports one a rule lets be omitted (kb/Work
      *> PB2024); its known catches are the pb755 (LOCK ON) and pb756 (ALTERNATE RECORD) negatives.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2024R1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(4) VALUE "ABCD".
       01 WS-B PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE WS-A WS-B.
           DISPLAY WS-B.
           STOP RUN.
      *>--- test
      *> id: pb1493-floating-comment-below-2002
      *> rules: [SR-8.3.2.4.2-2]
      *> portable: unverified
      *>---
      *> The floating comment indicator *> (ISO §2023:6.2.3.1) is a COBOL-
      *>   2002 introduction: COBOL-85 fixed-form source has only the
      *>   fixed comment indicators * and / (these header lines). At
      *>   --std 85 the inline *> is refused with the introduction band
      *>   COBOL0900 (constructs.json floating-comment-indicator-2002;
      *>   kb/Work PB1493). The 2002 twin is the positive golden
      *>   2002/pb1493_floating_comment_fixed.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1493G85.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500  01 X PIC X(12).
000600 PROCEDURE DIVISION.
000700     MOVE "ABC" TO X. *> an inline comment
000800     STOP RUN.
      *>--- test
      *> id: l1c26_relational_operator_not_equal_symbol
      *> rules: [SR-8.3.2.4.2-2, SR-8.7.5.2-11]
      *> accept: [2014]
      *> portable: unverified
      *>---
      *> ISO §2023:8.7.5.2 SR11 — <> means NOT EQUAL
      *> SR11: "<> is an abbreviation for NOT EQUAL."
      *> cite.py --check 8.7.5.2 "<> is an abbreviation for NOT EQUAL"
      *>   prints "OK  §2023:8.7.5.2 SR8": cite.py's text match cannot tell
      *>   SR11 from SR8 ("NOT = is an abbreviation for NOT EQUAL."),
      *>   whose words are identical; the SR11 line was read directly
      *>   in specs/ISO_COBOL_2023.md §2023:8.7.5.2 as "11\) <> is an abbreviation
      *>   for NOT EQUAL."
      *>   OK  §2023:8.8.4.12.4 GR1  (General rule)  abbreviated combined
      *>       relation: "the last stated relational operator were
      *>       inserted in place of the omitted relational operator"
      *> §2023:8.7.5.1 Format 2 lists "IS <>" with IS optional.
      *> Accepted from 2014, the edition that introduced <>: the 2002
      *> text's clause 8.7.5.2 ends its abbreviation rules at <= and
      *> the 2009 committee draft's Annex D.3 (2002->2014 changes) item
      *> 16 adds the symbol <> (kb/Work PB3604; VCR row 7.26). The
      *> negative twin is pb1459-not-equal-operator-below-2014.
      *> A = 5 is compared with X = 3, 5, 7; each line shows the truth
      *> value at X = 3, 5, 7. <> means exactly NOT EQUAL:
      *>   A NOT EQUAL X : 5 vs 3 T, 5 vs 5 F, 5 vs 7 T          -> TFT
      *>   A <> X, A IS <> X : identical                          -> TFT
      *>   A <> X AND 9 = (A <> X) AND (A <> 9); A <> 9 is T      -> TFT
      *>   A <> X OR 5  = (A <> X) OR (A <> 5); A <> 5 is F       -> TFT
      *>   NOT A <> X   = NOT (A <> X), i.e. A = X                -> FTF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C26D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A                       PIC 9 VALUE 5.
       01  X                       PIC 9.
       01  I                       PIC 9.
       01  RT.
           05  RROW OCCURS 6.
               10  RC              PIC X OCCURS 3.
       PROCEDURE DIVISION.
       M-1.
           PERFORM EVAL-ALL VARYING I FROM 1 BY 1 UNTIL I > 3
           DISPLAY "NE NOT EQUAL    " RROW(1)
           DISPLAY "NE <>           " RROW(2)
           DISPLAY "NE IS <>        " RROW(3)
           DISPLAY "AB <> X AND 9   " RROW(4)
           DISPLAY "AB <> X OR 5    " RROW(5)
           DISPLAY "NOT A <> X      " RROW(6)
           GOBACK.
       EVAL-ALL.
           COMPUTE X = 2 * I + 1
           IF A NOT EQUAL X MOVE "T" TO RC(1, I)
               ELSE MOVE "F" TO RC(1, I) END-IF
           IF A <> X MOVE "T" TO RC(2, I)
               ELSE MOVE "F" TO RC(2, I) END-IF
           IF A IS <> X MOVE "T" TO RC(3, I)
               ELSE MOVE "F" TO RC(3, I) END-IF
           IF A <> X AND 9 MOVE "T" TO RC(4, I)
               ELSE MOVE "F" TO RC(4, I) END-IF
           IF A <> X OR 5 MOVE "T" TO RC(5, I)
               ELSE MOVE "F" TO RC(5, I) END-IF
           IF NOT A <> X MOVE "T" TO RC(6, I)
               ELSE MOVE "F" TO RC(6, I) END-IF.
       END PROGRAM L1C26D.
