      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-III_2-p37
      *> rules: [1985-GR-III.2-p37, 1985-GR-III.2-p39]
      *> accept: [85]
      *>---
      *> §1985:III.2 p37; §1985:III.2 p39 ((section preamble)). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-01.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-III.2-p37, p39: a Communication Section of two
      * communication description entries, each the level indicator
      * CD, a cd-name and its clauses. Expect: CD2 OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P39CD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W   PIC X.
       COMMUNICATION SECTION.
       CD  CIN FOR INPUT
           SYMBOLIC QUEUE IS Q1
           MESSAGE COUNT IS MC.
       01  CIN-REC.
           02 FILLER PIC X(87).
       CD  COUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK.
       PROCEDURE DIVISION.
       P0.
           MOVE 1 TO DC.
           MOVE 5 TO TL.
           IF DC = 1 AND TL = 5
               DISPLAY "CD2 OK"
           ELSE
               DISPLAY "CD2 BAD"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM P39CD.
      *>--- test
      *> id: 1985-GR-III_2-p5
      *> rules: [1985-GR-III.2-p5]
      *> accept: [85]
      *>---
      *> §1985:III.2 p5 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-01.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-III.2-p5: an alphabetic character is a letter or a
      * space. Expect: A1 Y / A2 Y / A3 N / A4 N
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5AL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X   PIC X(4).
       PROCEDURE DIVISION.
       P0.
           MOVE "AB C" TO X.
           IF X IS ALPHABETIC DISPLAY "A1 Y" ELSE DISPLAY "A1 N".
           MOVE SPACES TO X.
           IF X IS ALPHABETIC DISPLAY "A2 Y" ELSE DISPLAY "A2 N".
           MOVE "AB1C" TO X.
           IF X IS ALPHABETIC DISPLAY "A3 Y" ELSE DISPLAY "A3 N".
           MOVE "AB-C" TO X.
           IF X IS ALPHABETIC DISPLAY "A4 Y" ELSE DISPLAY "A4 N".
           EXIT PROGRAM.
       END PROGRAM P5AL.
      *>--- test
      *> id: 1985-GR-III_2-p6
      *> rules: [1985-GR-III.2-p6]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION CHAR/ORD) and fixes none: without
      *> a PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD returns "the
      *> ordinal position of argument-1 in the collating sequence for
      *> the program" (§1989:A.2.31.4 RV1). FUNCTION CHAR: "If the
      *> current program collating sequence was not specified by an
      *> ALPHABET clause, the implementor determines the value"
      *> (§1989:A.2.9.4 RV2). No portable program observes the expected
      *> lines, so the test stays out of the portable suite and WiseOwl
      *> alone runs it.
      *> §1985:III.2 p6 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-01.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-III.2-p6: an alphanumeric character is any character
      * of the computer's character set: each of the 256 ordinal
      * positions round-trips through a PIC X item.
      * Expect: CHARS 256 OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6AN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C   PIC X.
       01  I   PIC 999.
       01  N   PIC 999 VALUE 0.
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
       P0.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 256
               MOVE FUNCTION CHAR (I) TO C
               IF FUNCTION ORD (C) = I
                   ADD 1 TO N
               END-IF
           END-PERFORM.
           IF N = 256
               MOVE N TO N-E
               DISPLAY "CHARS " N-E " OK"
           ELSE
               MOVE N TO N-E
               DISPLAY "CHARS " N-E " BAD"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM P6AN.
      *>--- test
      *> id: 1985-GR-III_2-p62
      *> rules: [1985-GR-III.2-p62]
      *> accept: [85]
      *>---
      *> §1985:III.2 p62 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-01.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-III.2-p62: the currency sign is the character '$'.
      * Expect: CUR1 [ $12.50] OK / CUR2 [$7] OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P62CS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1  PIC $$$9.99.
       01  E2  PIC $9.
       PROCEDURE DIVISION.
       P0.
           MOVE 12.5 TO E1.
           MOVE 7 TO E2.
           IF E1 = " $12.50" DISPLAY "CUR1 [" E1 "] OK"
           ELSE DISPLAY "CUR1 [" E1 "] BAD".
           IF E2 = "$7" DISPLAY "CUR2 [" E2 "] OK"
           ELSE DISPLAY "CUR2 [" E2 "] BAD".
           EXIT PROGRAM.
       END PROGRAM P62CS.
      *>--- test
      *> id: 1985-GR-III_2-p7
      *> rules: [1985-GR-III.2-p7]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION CHAR) and fixes none: without a
      *> PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION CHAR: "If the
      *> current program collating sequence was not specified by an
      *> ALPHABET clause, the implementor determines the value"
      *> (§1989:A.2.9.4 RV2). No portable program observes the expected
      *> lines, so the test stays out of the portable suite and WiseOwl
      *> alone runs it.
      *> §1985:III.2 p7 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-01.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-III.2-p7: an alphanumeric function's value is a string
      * of one or more characters. Expect: F1 ABC 3 OK / F2 1 OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7AF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S   PIC X(3).
       01  L   PIC 9.
       01  L-E PIC X.
       PROCEDURE DIVISION.
       P0.
           MOVE FUNCTION UPPER-CASE ("abc") TO S.
           COMPUTE L = FUNCTION LENGTH (FUNCTION UPPER-CASE ("abc")).
           IF S = "ABC" AND L = 3
               MOVE L TO L-E
               DISPLAY "F1 " S " " L-E " OK"
           ELSE
               MOVE L TO L-E
               DISPLAY "F1 " S " " L-E " BAD"
           END-IF.
           COMPUTE L = FUNCTION LENGTH (FUNCTION CHAR (67)).
           IF FUNCTION ORD (FUNCTION CHAR (67)) = 67 AND L = 1
               MOVE L TO L-E
               DISPLAY "F2 " L-E " OK"
           ELSE
               MOVE L TO L-E
               DISPLAY "F2 " L-E " BAD"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM P7AF.
      *>--- test
      *> id: 1985-GR-III_2-p74
      *> rules: [1985-GR-III.2-p74]
      *> accept: [85]
      *>---
      *> §1985:III.2 p74 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEEDIT.
      * III.2 p74: de-edit - the editing characters of a numeric edited
      * item are removed to obtain its unedited numeric value.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1              PIC $Z,ZZ9.99CR.
       01  N               PIC S9(4)V99.
       PROCEDURE DIVISION.
       P1.
           MOVE -1234.56 TO E1.
           MOVE E1 TO N.
           IF N = -1234.56 DISPLAY "DE=OK" ELSE DISPLAY "DE=BAD".
           EXIT PROGRAM.
       END PROGRAM DEEDIT.
      *>--- test
      *> id: 1985-GR-III_2-p76
      *> rules: [1985-GR-III.2-p76]
      *> accept: [85]
      *>---
      *> §1985:III.2 p76 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELIM.
      * III.2 p76: a delimiter is not part of the string it delimits.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S               PIC X(5) VALUE "AB,CD".
       01  X               PIC X(3).
       01  Y               PIC X(3).
       01  Z               PIC X(6).
       PROCEDURE DIVISION.
       P1.
           UNSTRING S DELIMITED BY "," INTO X Y.
           DISPLAY "X=" X "|Y=" Y "|".
           MOVE SPACES TO Z.
           STRING S DELIMITED BY "," "!" DELIMITED BY SIZE INTO Z.
           DISPLAY "Z=" Z "|".
           EXIT PROGRAM.
       END PROGRAM DELIM.
      *>--- test
      *> id: 1985-GR-III_2-p79
      *> rules: [1985-GR-III.2-p79]
      *> accept: [85]
      *>---
      *> §1985:III.2 p79 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIGPOS.
      * III.2 p79: with usage DISPLAY a digit position is a character
      * position: a 3-digit DISPLAY item spans 3 characters.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  N           PIC 999 USAGE DISPLAY VALUE 123.
           05  T           PIC X VALUE "Z".
       01  R REDEFINES G   PIC X(4).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "R=" R.
           EXIT PROGRAM.
       END PROGRAM DIGPOS.
      *>--- test
      *> id: 1985-GR-III_2-p80
      *> rules: [1985-GR-III.2-p80]
      *> accept: [85]
      *>---
      *> §1985:III.2 p80 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVBODY.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
      * III.2 p80: a division body of zero sections or paragraphs
      * (Environment and Data above); four divisions in the program.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DIV=OK".
           EXIT PROGRAM.
       END PROGRAM DIVBODY.
      *>--- test
      *> id: 1985-GR-III_2-p82
      *> rules: [1985-GR-III.2-p82]
      *> accept: [85]
      *>---
      *> §1985:III.2 p82 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNACC.
      * III.2 p82: dynamic access - records obtained nonsequentially and
      * sequentially, and placed, in the scope of the same OPEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DFL ASSIGN TO "G02DYN.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  DFL.
       01  RREC            PIC X(3).
       WORKING-STORAGE SECTION.
       01  RK              PIC 9(4).
       01  RK-E PIC ZZZ9.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT DFL.
           MOVE 1 TO RK. MOVE "AAA" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "W".
           MOVE 2 TO RK. MOVE "BBB" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "W".
           MOVE 3 TO RK. MOVE "CCC" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "W".
           CLOSE DFL.
           OPEN I-O DFL.
           MOVE 2 TO RK.
           READ DFL INVALID KEY DISPLAY "BAD".
           DISPLAY "RND=" RREC.
           READ DFL NEXT RECORD AT END DISPLAY "END".
           MOVE RK TO RK-E
           DISPLAY "SEQ=" RREC " RK=" RK-E.
           MOVE 1 TO RK. MOVE "ZZZ" TO RREC.
           REWRITE RREC INVALID KEY DISPLAY "BAD2".
           MOVE 1 TO RK.
           READ DFL INVALID KEY DISPLAY "BAD3".
           DISPLAY "RND2=" RREC.
           READ DFL NEXT RECORD AT END DISPLAY "END2".
           MOVE RK TO RK-E
           DISPLAY "SEQ2=" RREC " RK=" RK-E.
           CLOSE DFL.
           EXIT PROGRAM.
       END PROGRAM DYNACC.
      *>--- test
      *> id: 1985-GR-III_2-p83
      *> rules: [1985-GR-III.2-p83]
      *> accept: [85]
      *>---
      *> §1985:III.2 p83 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EDCHR.
      * III.2 p83: the editing characters B 0 + - CR DB Z * $ , . /
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V               PIC S9(4)V99 VALUE -1234.56.
       01  P               PIC S9(4)V99 VALUE 1234.56.
       01  E1              PIC $Z,ZZ9.99CR.
       01  E2              PIC $Z,ZZ9.99DB.
       01  E3              PIC ***9.99+.
       01  E4              PIC ---9.99.
       01  E5              PIC 99B99/990.
       PROCEDURE DIVISION.
       P1.
           MOVE V TO E1. DISPLAY "E1=" E1.
           MOVE P TO E1. DISPLAY "E1P=" E1.
           MOVE V TO E2. DISPLAY "E2=" E2.
           MOVE P TO E3. DISPLAY "E3=" E3.
           MOVE V TO E4. DISPLAY "E4=" E4.
           MOVE 1234567 TO E5. DISPLAY "E5=" E5.
           EXIT PROGRAM.
       END PROGRAM EDCHR.
      *>--- test
      *> id: 1985-SR-III_2-p142
      *> rules: [1985-SR-III.2-p142]
      *> portable: unverified
      *>---
      *> §1985:III.2 p142 ((section preamble)). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2386 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-03.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985 III.2 p142: an integer in a general format must not be
      * zero unless the format allows it: OCCURS 0 TIMES (format 1)
      * is refused. Control: p142_zero_allowed.cob, where OCCURS
      * format 2 explicitly allows integer-1 of zero.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P142Z.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X OCCURS 0 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "P142Z ACCEPTED".
           STOP RUN.
