      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-VI_1_3_1-p1
      *> rules: [1985-SR-VI.1.3.1-p1, 1985-SR-VI.1.3.6-p1]
      *> accept: [85]
      *>---
      *> §1985:VI.1.3.1 p1; §1985:VI.1.3.6 p1 (RESTRICTIONS ON OVERALL
      *> LANGUAGE). An output test: the program must translate and run
      *> at 85 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by the PB5453
      *> reader of lineage-reads-1985/s-08.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-SR-VI.1.3.6-p1 / SR-VI.1.3.1-p1: reference modification
      * and the colon are permitted in level 2. Expect: BCD|E|XY
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFMOD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(5) VALUE "ABCDE".
       01 N PIC 9 VALUE 3.
       01 R PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
       P1.
           MOVE "XY" TO R (2:).
           DISPLAY S (2:N) "|" S (5:1) "|" R (2:2).
           EXIT PROGRAM.
       END PROGRAM REFMOD.
      *>--- test
      *> id: pb5924-fifty-qualifiers-85
      *> rules: [1985-SR-VI.1.3.2-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:VI.1.3.2 (cite.py: OK):
      *> "50 qualifiers are permitted in level 2"
      *> C is unique only through 49 data-name qualifiers and a file-name:
      *> 50 qualifiers, at level 2 (docs/conformance 3.9: --std 85 is level 2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QUAL50.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5924F".
           SELECT G ASSIGN TO "PB5924G".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 L01.
             02 L02.
              03 L03.
               04 L04.
                05 L05.
                 06 L06.
                  07 L07.
                   08 L08.
                    09 L09.
                     10 L10.
                      11 L11.
                       12 L12.
                        13 L13.
                         14 L14.
                          15 L15.
                           16 L16.
                            17 L17.
                             18 L18.
                              19 L19.
                               20 L20.
                                21 L21.
                                 22 L22.
                                  23 L23.
                                   24 L24.
                                    25 L25.
                                     26 L26.
                                      27 L27.
                                       28 L28.
                                        29 L29.
                                         30 L30.
                                          31 L31.
                                           32 L32.
                                            33 L33.
                                             34 L34.
                                              35 L35.
                                               36 L36.
                                                37 L37.
                                                 38 L38.
                                                  39 L39.
           40 L40.
            41 L41.
             42 L42.
              43 L43.
               44 L44.
                45 L45.
                 46 L46.
                  47 L47.
                   48 L48.
           49 L49 PIC X.
           88 C VALUE "Y".
       FD G.
       01 L01.
             02 L02.
              03 L03.
               04 L04.
                05 L05.
                 06 L06.
                  07 L07.
                   08 L08.
                    09 L09.
                     10 L10.
                      11 L11.
                       12 L12.
                        13 L13.
                         14 L14.
                          15 L15.
                           16 L16.
                            17 L17.
                             18 L18.
                              19 L19.
                               20 L20.
                                21 L21.
                                 22 L22.
                                  23 L23.
                                   24 L24.
                                    25 L25.
                                     26 L26.
                                      27 L27.
                                       28 L28.
                                        29 L29.
                                         30 L30.
                                          31 L31.
                                           32 L32.
                                            33 L33.
                                             34 L34.
                                              35 L35.
                                               36 L36.
                                                37 L37.
                                                 38 L38.
                                                  39 L39.
           40 L40.
            41 L41.
             42 L42.
              43 L43.
               44 L44.
                45 L45.
                 46 L46.
                  47 L47.
                   48 L48.
           49 L49 PIC X.
           88 C VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F G.
           MOVE "Y" TO L49 OF L48 OF L47 OF L46 OF L45 OF L44 OF L43
           OF L42 OF L41 OF L40 OF L39 OF L38 OF L37 OF L36 OF L35
               OF L34 OF L33 OF L32 OF L31 OF L30 OF L29 OF L28 OF L27
               OF L26 OF L25 OF L24 OF L23 OF L22 OF L21 OF L20 OF L19
               OF L18 OF L17 OF L16 OF L15 OF L14 OF L13 OF L12 OF L11
               OF L10 OF L09 OF L08 OF L07 OF L06 OF L05 OF L04 OF L03
               OF L02 OF L01 OF F.
           MOVE "N" TO L49 OF L48 OF L47 OF L46 OF L45 OF L44 OF L43
           OF L42 OF L41 OF L40 OF L39 OF L38 OF L37 OF L36 OF L35
               OF L34 OF L33 OF L32 OF L31 OF L30 OF L29 OF L28 OF L27
               OF L26 OF L25 OF L24 OF L23 OF L22 OF L21 OF L20 OF L19
               OF L18 OF L17 OF L16 OF L15 OF L14 OF L13 OF L12 OF L11
               OF L10 OF L09 OF L08 OF L07 OF L06 OF L05 OF L04 OF L03
               OF L02 OF L01 OF G.
           IF C OF L49 OF L48 OF L47 OF L46 OF L45 OF L44 OF L43 OF L42
               OF L41 OF L40 OF L39 OF L38 OF L37 OF L36 OF L35 OF L34
               OF L33 OF L32 OF L31 OF L30 OF L29 OF L28 OF L27 OF L26
               OF L25 OF L24 OF L23 OF L22 OF L21 OF L20 OF L19 OF L18
               OF L17 OF L16 OF L15 OF L14 OF L13 OF L12 OF L11 OF L10
               OF L09 OF L08 OF L07 OF L06 OF L05 OF L04 OF L03 OF L02
               OF L01 OF F
           DISPLAY "F-C TRUE"
           ELSE
           DISPLAY "F-C FALSE".
           IF C OF L49 OF L48 OF L47 OF L46 OF L45 OF L44 OF L43 OF L42
               OF L41 OF L40 OF L39 OF L38 OF L37 OF L36 OF L35 OF L34
               OF L33 OF L32 OF L31 OF L30 OF L29 OF L28 OF L27 OF L26
               OF L25 OF L24 OF L23 OF L22 OF L21 OF L20 OF L19 OF L18
               OF L17 OF L16 OF L15 OF L14 OF L13 OF L12 OF L11 OF L10
               OF L09 OF L08 OF L07 OF L06 OF L05 OF L04 OF L03 OF L02
               OF L01 OF G
           DISPLAY "G-C TRUE"
           ELSE
           DISPLAY "G-C FALSE".
           CLOSE F G.
           EXIT PROGRAM.
       END PROGRAM QUAL50.
      *>--- test
      *> id: 1985-SR-VI_1_3_3-p1
      *> rules: [1985-SR-VI.1.3.3-p1]
      *> accept: [85]
      *>---
      *> §1985:VI.1.3.3 p1 (RESTRICTIONS ON OVERALL LANGUAGE). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-08.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-SR-VI.1.3.3-p1: level 2 figurative constants: the level 1
      * set, symbolic-character, ALL literal, ALL figurative constant,
      * ALL symbolic-character. Expect: [0 ] ["] [ABAB] [00], B1=BANG, B2=ALL BANG
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIGL2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS BANG IS 34.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z1 PIC X VALUE ZERO.
       01 S1 PIC X VALUE SPACE.
       01 H1 PIC X VALUE HIGH-VALUE.
       01 L1 PIC X VALUE LOW-VALUES.
       01 Q1 PIC X VALUE QUOTE.
       01 A4 PIC X(4).
       01 Z2 PIC X(2).
       01 B1 PIC X.
       01 B2 PIC X(2).
       PROCEDURE DIVISION.
       P1.
           MOVE ZEROS TO Z2.
           MOVE ZEROES TO Z2.
           MOVE SPACES TO S1.
           MOVE HIGH-VALUES TO H1.
           MOVE LOW-VALUE TO L1.
           MOVE QUOTES TO Q1.
           MOVE ALL "AB" TO A4.
           MOVE ALL ZERO TO Z2.
           MOVE BANG TO B1.
           MOVE ALL BANG TO B2.
           IF H1 = HIGH-VALUE AND L1 = LOW-VALUE
             DISPLAY "[" Z1 S1 "] [" Q1 "] [" A4 "] [" Z2 "]"
             IF B1 = BANG DISPLAY "B1=BANG" END-IF
             IF B2 = ALL BANG DISPLAY "B2=ALL BANG" END-IF
           ELSE DISPLAY "WRONG".
           EXIT PROGRAM.
       END PROGRAM FIGL2.
      *>--- test
      *> id: 1985-SR-VI_1_3_4-p1
      *> rules: [1985-SR-VI.1.3.4-p1]
      *> accept: [85]
      *>---
      *> §1985:VI.1.3.4 p1 (RESTRICTIONS ON OVERALL LANGUAGE). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-08.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-SR-VI.1.3.4-p1: one through seven subscripts in level 2.
      * Expect: 1 2 3 4 5 6 7
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
        02 A1 OCCURS 2.
         03 B1 PIC 9.
         03 A2 OCCURS 2.
          04 B2 PIC 9.
          04 A3 OCCURS 2.
           05 B3 PIC 9.
           05 A4 OCCURS 2.
            06 B4 PIC 9.
            06 A5 OCCURS 2.
             07 B5 PIC 9.
             07 A6 OCCURS 2.
              08 B6 PIC 9.
              08 A7 OCCURS 2 PIC 9.
       01 J PIC 9 VALUE 2.
       01  B1-E1 PIC X.
       01  B2-E1 PIC X.
       01  B3-E1 PIC X.
       01  B4-E1 PIC X.
       01  B5-E1 PIC X.
       01  B6-E1 PIC X.
       01  A7-E1 PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE 1 TO B1 (2).
           MOVE 2 TO B2 (2, 1).
           MOVE 3 TO B3 (1, 2, J).
           MOVE 4 TO B4 (2, 2, 1, 2).
           MOVE 5 TO B5 (1, 1, 1, 1, 2).
           MOVE 6 TO B6 (2, 1, 2, 1, 2, 1).
           MOVE 7 TO A7 (J, J, J, J, J, J, J).
           MOVE B1 (2) TO B1-E1
           MOVE B2 (2, 1) TO B2-E1
           MOVE B3 (1, 2, 2) TO B3-E1
           MOVE B4 (2, 2, 1, 2) TO B4-E1
           MOVE B5 (1, 1, 1, 1, 2) TO B5-E1
           MOVE B6 (2, 1, 2, 1, 2, 1) TO B6-E1
           MOVE A7 (2, 2, 2, 2, 2, 2, 2) TO A7-E1
           DISPLAY B1-E1 " " B2-E1 " " B3-E1 " "
                   B4-E1 " " B5-E1 " "
                   B6-E1 " " A7-E1.
           EXIT PROGRAM.
       END PROGRAM SUB7.
      *>--- test
      *> id: 1985-SR-VI_1_3_5-p1
      *> rules: [1985-SR-VI.1.3.5-p1]
      *> accept: [85]
      *>---
      *> §1985:VI.1.3.5 p1 (RESTRICTIONS ON OVERALL LANGUAGE). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-08.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-SR-VI.1.3.5-p1: function-identifiers are available where
      * the Intrinsic Function module (Amendment 1) is supported.
      * Expect: ABC 3
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FUNC85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(3) VALUE "abc".
       01 N PIC 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P1.
           COMPUTE N = FUNCTION MAX (1 3 2).
           MOVE N TO N-E
           DISPLAY FUNCTION UPPER-CASE (S) " " N-E.
           EXIT PROGRAM.
       END PROGRAM FUNC85.
      *>--- test
      *> id: pb5924-broken-word-literal-picture-85
      *> rules: [1985-SR-VI.1.3.7-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:VI.1.3.7 (cite.py: OK):
      *> "In level 2 a word, numeric literal, or PICTURE character-string can be broken"
      *> A PICTURE string 9(6), the word WS-LONG and the numeric literal 1234
      *> each broken over a continuation line (level 2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BRK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LONG                                                 PIC 9(
      -    6) VALUE ZERO.
       01  WS-LONG-E PIC ZZZZZ9.
       PROCEDURE DIVISION.
       P1.
                                                     MOVE 123450 TO WS-L
      -    ONG.
           MOVE WS-LONG TO WS-LONG-E
           DISPLAY WS-LONG-E.
                                                                  ADD 12
      -    34 TO WS-LONG.
           MOVE WS-LONG TO WS-LONG-E
           DISPLAY WS-LONG-E.
           EXIT PROGRAM.
       END PROGRAM BRK.
