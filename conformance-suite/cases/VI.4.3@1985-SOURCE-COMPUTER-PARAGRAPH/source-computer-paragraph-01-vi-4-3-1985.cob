      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_4_3_2
      *> rules: [1985-FMT-VI.4.3.2]
      *> accept: [85]
      *>---
      *> §1985:VI.4.3.2 (THE SOURCE-COMPUTER PARAGRAPH). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SRCCMP.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SOURCE-COMPUTER. XYZ-1 WITH DEBUGGING MODE.
000600 OBJECT-COMPUTER.
000700 PROCEDURE DIVISION.
000800 MAIN-PARA.
000900D    DISPLAY "DEBUGGING LINE".
001000     DISPLAY "SOURCE-COMPUTER OK".
001100     EXIT PROGRAM.
       END PROGRAM SRCCMP.
      *>--- test
      *> id: 1985-GR-VI_4_3_1-p1
      *> rules: [1985-GR-VI.4.3.1-p1, 1985-GR-VI.4.4.1-p1, 1985-GR-VI.4.5.1-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB6904 (review R1-4): the native character set is
      *> "The implementor-defined character set" (§1985:III.2 p179),
      *> and a CLASS THRU phrase names "the contiguous characters in
      *> the native character set" between its two literals
      *> (§1985:VI.4.5.4 GR10), so only those two end characters are
      *> in the class for certain and no character is outside it for
      *> certain. The class tests here read only end characters.
      *> §1985:VI.4.3.1 p1; §1985:VI.4.4.1 p1; §1985:VI.4.5.1 p1 (THE
      *> SOURCE-COMPUTER PARAGRAPH). An output test: the program must
      *> translate and run at 85 and DISPLAY exactly the lines its .out
      *> holds, the outcome the rule requires. Placed from written and
      *> run by the PB5453 reader of lineage-reads-1985/s-09.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * s-09 probe: Configuration Section paragraphs (VI.4.3, VI.4.4,
      * VI.4.5): SOURCE-COMPUTER, OBJECT-COMPUTER with MEMORY SIZE and
      * PROGRAM COLLATING SEQUENCE, SPECIAL-NAMES with CURRENCY SIGN,
      * SYMBOLIC CHARACTERS, ALPHABET and CLASS.
      * Expect: accepted, DISPLAYs  #12.50 / SYM-OK / CLS-OK / ALPHA-OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S09ENV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-COMPUTER.
       OBJECT-COMPUTER. ANY-COMPUTER
           MEMORY SIZE 8000 WORDS
           PROGRAM COLLATING SEQUENCE IS STD-ALPHA.
       SPECIAL-NAMES.
           ALPHABET STD-ALPHA IS STANDARD-1
           SYMBOLIC CHARACTERS LETTER-A IS 66
           CLASS HEX-DIGIT IS "0" THRU "9" "A" THRU "F"
           CURRENCY SIGN IS "#".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  AMT PIC ##9.99.
       77  CHR  PIC X.
       PROCEDURE DIVISION.
       P0.
           MOVE 12.5 TO AMT.
           DISPLAY AMT.
           MOVE LETTER-A TO CHR.
           IF CHR = "A" DISPLAY "SYM-OK" ELSE DISPLAY "SYM-BAD".
           MOVE "F" TO CHR.
           IF CHR IS HEX-DIGIT DISPLAY "CLS-OK" ELSE DISPLAY "CLS-BAD".
           MOVE "A" TO CHR.
           IF CHR < "B" DISPLAY "ALPHA-OK" ELSE DISPLAY "ALPHA-BAD".
           EXIT PROGRAM.
       END PROGRAM S09ENV.
      *>--- test
      *> id: g85_f05_03
      *> rules: [1985-GR-VI.4.3.4-2]
      *> accept: [85]
      *>---
      *> §1985:VI.4.3.4 GR2 - no SOURCE-COMPUTER paragraph anywhere: the
      *> Configuration Section holds only OBJECT-COMPUTER, and the
      *> contained program G85F05C3 is within a program with no
      *> SOURCE-COMPUTER paragraph; the compiling computer is the source
      *> computer, so both translate and run here. A compiler that
      *> requires the paragraph fails to translate; one that loses the
      *> contained program prints other lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0503.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. G85-OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE N TO N-E
           DISPLAY "NO SOURCE-COMPUTER " N-E.
           CALL "G85F05C3".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F05C3.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "CONTAINED".
           EXIT PROGRAM.
       END PROGRAM G85F05C3.
       END PROGRAM G85F0503.
      *>--- test
      *> id: g85_f05_04
      *> rules: [1985-GR-VI.4.3.4-3]
      *> accept: [85]
      *>---
      *> §1985:VI.4.3.4 GR3 - the SOURCE-COMPUTER paragraph is written
      *> with no source-computer-entry (the general format brackets the
      *> entry); the compiling computer is the source computer, so the
      *> program translates and runs here. A compiler that requires a
      *> computer-name after SOURCE-COMPUTER fails to translate.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0504.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER.
       OBJECT-COMPUTER. G85-OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 3.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE N TO N-E
           DISPLAY "EMPTY SOURCE-COMPUTER " N-E.
           EXIT PROGRAM.
       END PROGRAM G85F0504.
      *>--- test
      *> id: 1985-GR-VI_4_3_4-4
      *> rules: [1985-GR-VI.4.3.4-4]
      *> accept: [85]
      *>---
      *> §1985:VI.4.3.4 GR4 (THE SOURCE-COMPUTER PARAGRAPH). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1 WITH DEBUGGING MODE.
       DATA DIVISION.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "START".
      D    DISPLAY "DEBUG LINE".
           DISPLAY "END".
           EXIT PROGRAM.
       END PROGRAM DBGTST.
      *>--- test
      *> id: pb5212-debugging-line-before-object-computer
      *> rules: [1985-GR-VI.4.3.4-4]
      *> portable: unverified
      *>---
      *> §1985:VI.7.3: "A debugging line is only permitted in the
      *> separately compiled program after the OBJECT-COMPUTER
      *> paragraph." The DATE-WRITTEN paragraph below is written on a
      *> debugging line before it; §1985:VI.4.3.4 GR4 compiles debugging
      *> lines as that presentation specifies (kb/Work PB5212).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5212A.
      DDATE-WRITTEN. TODAY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1 WITH DEBUGGING MODE.
       OBJECT-COMPUTER. COMPUTER-1.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "END".
           STOP RUN.
      *>--- test
      *> id: pb5212-debugging-line-syntax-both-ways
      *> rules: [1985-GR-VI.4.3.4-4]
      *> portable: unverified
      *>---
      *> §1985:VI.7.3: "The content of a debugging line must be such that
      *> a syntactically correct program is formed with or without the
      *> debugging lines being considered as comment lines." The DISPLAY
      *> on the debugging line below takes its operand from the line after
      *> it, so with the debugging line a comment the program does not
      *> parse (kb/Work PB5212).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5212B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1 WITH DEBUGGING MODE.
       OBJECT-COMPUTER. COMPUTER-1.
       PROCEDURE DIVISION.
       P1.
      D    DISPLAY
               "X".
           DISPLAY "END".
           STOP RUN.
      *>--- test
      *> id: pb5453-blank-debugging-line-before-object-computer
      *> rules: [1985-GR-VI.4.3.4-4]
      *> accept: [85]
      *>---
      *> §1985:VI.7.3 p1: "Any debugging line that consists solely of
      *> spaces from margin A to margin R is considered the same as a
      *> blank line", and §1985:IV.7.2.3: "A blank line can appear
      *> anywhere in the source program." So the two debugging lines of
      *> spaces below, one bare and one padded to margin R, may stand
      *> before the OBJECT-COMPUTER paragraph, where a debugging line
      *> holding text is COBOL7060 (pb5212-debugging-line-before-object-
      *> computer). Before the fix each was refused COBOL7060.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5453B.
      D
      D                                                                 
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1 WITH DEBUGGING MODE.
       OBJECT-COMPUTER. COMPUTER-1.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "BLANK DEBUG LINES ACCEPTED".
           EXIT PROGRAM.
       END PROGRAM PB5453B.
      *>--- test
      *> id: pb5466-debugging-line-syntax-no-mode
      *> rules: [1985-GR-VI.4.3.4-4]
      *> portable: unverified
      *>---
      *> §1985:VI.7.3: "The content of a debugging line must be such
      *> that a syntactically correct program is formed with or without
      *> the debugging lines being considered as comment lines." The
      *> unit has no WITH DEBUGGING MODE, so the debugging line is a
      *> comment line and the program without it parses (DISPLAY "END").
      *> Taken as source the line DISPLAY runs into the DISPLAY after
      *> it, so the program formed WITH the line is not syntactically
      *> correct: the rule is broken from this side, the converse of
      *> pb5212-debugging-line-syntax-both-ways, whose unit declares the
      *> mode (kb/Work PB5466).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5466B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1.
       OBJECT-COMPUTER. COMPUTER-1.
       PROCEDURE DIVISION.
       P1.
      D    DISPLAY
           DISPLAY "END".
           STOP RUN.
      *>--- test
      *> id: pb5990-debugging-line-arithmetic-operator-as-source
      *> rules: [1985-GR-VI.4.3.4-4]
      *> portable: unverified
      *>---
      *> §1985:VI.7.3: the unit has no WITH DEBUGGING MODE, so the D line
      *> below is a comment line, but the program must also be correct
      *> with it taken as source. As source `A+B` has no space around the
      *> binary operator (COBOL2993), so the program is refused at the
      *> D line: the as-source reading runs the parse-tree screen source
      *> text gets (kb/Work PB5990).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5990F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1.
       OBJECT-COMPUTER. COMPUTER-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 B PIC 9 VALUE 1.
       01 X PIC 99.
       PROCEDURE DIVISION.
       P1.
      D    COMPUTE X = A+B.
           STOP RUN.
      *>--- test
      *> id: pb5990-debugging-line-separator-as-source
      *> rules: [1985-GR-VI.4.3.4-4]
      *> portable: unverified
      *>---
      *> §1985:VI.7.3: "The content of a debugging line must be such that
      *> a syntactically correct program is formed with or without the
      *> debugging lines being considered as comment lines." The unit has
      *> no WITH DEBUGGING MODE, so the debugging line below is a comment
      *> line and the rest of the program parses; with the line taken as
      *> source its literals have no separator between them (COBOL2633,
      *> §1985:IV.4.2.1 SR5), so the program is refused: the screens source
      *> text gets apply to the line (kb/Work PB5990).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5990D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1.
       OBJECT-COMPUTER. COMPUTER-1.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "START".
      D    DISPLAY "A""B"'C'.
           DISPLAY "END".
           STOP RUN.
      *>--- test
      *> id: pb5990-debugging-line-unterminated-literal-as-source
      *> rules: [1985-GR-VI.4.3.4-4]
      *> portable: unverified
      *>---
      *> §1985:VI.7.3: "The content of a debugging line must be such that
      *> a syntactically correct program is formed with or without the
      *> debugging lines being considered as comment lines." The unit has
      *> no WITH DEBUGGING MODE, so the debugging line below is a comment
      *> line and the rest of the program parses; with the line taken as
      *> source its literal is unterminated (COBOL5563),
      *> so the program is refused: the screens source text gets apply to the
      *> line (kb/Work PB5990).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5990C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1.
       OBJECT-COMPUTER. COMPUTER-1.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "START".
      D    DISPLAY "UNTERMINATED
           DISPLAY "END".
           STOP RUN.
