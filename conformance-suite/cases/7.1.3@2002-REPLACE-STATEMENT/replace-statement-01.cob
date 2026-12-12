      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-replace-result-literal-and-debugging-line
      *> rules: [2002-GR-7.1.3.3-9, 2002-SR-7.1.3.2-10]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:7.1.3.3 GR9 "The text produced as a result of processing
      *> a REPLACE statement shall not contain a COPY statement, a
      *> REPLACE statement, a SOURCE FORMAT directive, a comment, or a
      *> blank line" - the accepted side of the prohibition (its
      *> refusals at 2002: cases/7.2.4-REPLACE/pb1356-replace-produces-
      *> replace and pb1356-replace-produces-comment).
      *> LEG 1 - a literal is one text-word (§2002:7.1.1.4), so a
      *> pseudo-text-2 literal holding the characters of a COPY
      *> statement, a REPLACE statement and a comment produces none of
      *> them: accepted, DISPLAY prints the literal unchanged. A
      *> compiler that scanned literal content would refuse or cut it.
      *> LEG 2 - §2002:7.1.3.2 SR10 "Pseudo-text-1 and pseudo-text-2
      *> may contain debugging lines", without WITH DEBUGGING MODE.
      *> §2002:6.2.7: a debugging line is like a comment line only
      *> "After all COPY and REPLACE statements have been processed",
      *> so the produced text holds no comment and GR9 does not refuse
      *> it. Its D line holds only CONTINUE, so the output (R1, Z) is
      *> the same wherever the D-line text is placed (§2002:H.2 calls
      *> that placement ambiguous). Treating the D line as a comment
      *> at REPLACE time refuses the program under GR9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RPL08.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1.
       PROCEDURE DIVISION.
       P1.
           REPLACE ==TAGA== BY =="COPY X. REPLACE OFF. *> NOT A NOTE"==
                   ==TAGB== BY ==DISPLAY "R1"
      D                          CONTINUE==.
           DISPLAY TAGA.
           TAGB
           DISPLAY "Z".
           GOBACK.
       END PROGRAM G2RPL08.
      *>--- test
      *> id: g2-replace-debugging-line-no-mode
      *> rules: [2002-SR-7.1.3.2-1, 2002-SR-7.1.3.2-3, 2002-SR-7.1.3.2-5, 2002-SR-7.1.3.2-10]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> No WITH DEBUGGING MODE. §2002:6.2.3: the program-text area of
      *> a line whose indicator area holds a debugging indicator holds
      *> character-strings and separators, and §2002:6.2.7: "After all
      *> COPY and REPLACE statements have been processed, a debugging
      *> line has the characteristics of a comment line".
      *> L1 §2002:7.1.3.2 SR1 - "A REPLACE statement may be specified
      *> anywhere in source text or in library text" a character-string
      *> may appear: the D-line REPLACE ==AAA== BY ==BBB== is processed,
      *> so DISPLAY AAA becomes DISPLAY BBB: NEW (OLD if the D line is
      *> dropped before REPLACE processing).
      *> L2 §2002:7.1.3.2 SR3 - "Pseudo-text-1 shall contain one or more
      *> text-words": its only text-word CCC is on a D line, which
      *> §2002:7.1.3.2 SR10 permits ("Pseudo-text-1 and pseudo-text-2
      *> may contain debugging lines"), and §2002:7.1.3.3 GR8c.6 "Text
      *> words within a debugging line participate in the matching":
      *> DISPLAY CCC becomes DISPLAY DDD: NEW2 (a refusal, or OLD2, if
      *> the D line is not read as part of pseudo-text-1).
      *> L3 §2002:7.1.3.2 SR5 - "Partial-word-1 shall consist of one
      *> text-word": the D-line REPLACE LEADING ==GG== BY ==HH== has a
      *> one-word partial-word-1 and is processed (SR1): DISPLAY GGX
      *> becomes DISPLAY HHX: NEW4 (OLD4 if not processed). Its refusal
      *> leg is g2-replace-debugging-line-partial-word-1-refused.
      *> Each format 1 REPLACE without ALSO cancels the one before it
      *> (§2002:7.1.3.3 GR7b); REPLACE OFF ends the last.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RPL01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1.
       OBJECT-COMPUTER. COMPUTER-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "OLD".
       01 BBB PIC X(3) VALUE "NEW".
       01 CCC PIC X(4) VALUE "OLD2".
       01 DDD PIC X(4) VALUE "NEW2".
       01 GGX PIC X(4) VALUE "OLD4".
       01 HHX PIC X(4) VALUE "NEW4".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "MAIN".
      D    REPLACE ==AAA== BY ==BBB==.
           DISPLAY AAA.
           REPLACE ==
      D    CCC
           == BY ==DDD==.
           DISPLAY CCC.
      D    REPLACE LEADING ==GG== BY ==HH==.
           DISPLAY GGX.
           REPLACE OFF.
           DISPLAY "END".
           GOBACK.
       END PROGRAM G2RPL01.
      *>--- test
      *> id: g2-replace-debugging-line-matching-no-mode
      *> rules: [2002-SR-7.1.3.2-10, 2002-GR-7.1.3.3-8, 2002-GR-7.1.3.3-11]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> No WITH DEBUGGING MODE. §2002:6.2.7 "After all COPY and
      *> REPLACE statements have been processed, a debugging line has
      *> the characteristics of a comment line if the WITH DEBUGGING
      *> MODE clause is not specified": while REPLACE is processed a
      *> D line is text, not a comment.
      *> LEG 1 - §2002:7.1.3.2 SR10 "Pseudo-text-1 and pseudo-text-2
      *> may contain debugging lines": pseudo-text-1 "L1" "L2" ends on
      *> a D line. §2002:7.1.3.3 GR8c.6 "A debugging indicator shall be
      *> treated as if it did not appear in the line. Text words
      *> within a debugging line participate in the matching", so
      *> pseudo-text-1 is the two words "L1" "L2" and matches the
      *> source "L1" "L2": prints R1Z. A pseudo-text-1 that dropped
      *> the D line would print R1L2Z; refusing the D line fails the
      *> compile.
      *> LEG 2 - §2002:7.1.3.3 GR11 "If the text being replaced begins
      *> on a debugging line, the resultant text is on a debugging
      *> line": the source "L3" (D line) "L4" (normal line) matches
      *> (GR8c6) and begins on a D line, so "R3" "R4" land on a
      *> debugging line, a comment after REPLACE (6.2.7): prints AZ.
      *> No match prints AL4Z; a result placed on a normal line
      *> prints AR3R4Z.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RPL06.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1.
       PROCEDURE DIVISION.
       P1.
           REPLACE =="L1"
      D    "L2"== BY =="R1"==
                   =="L3" "L4"== BY =="R3"
                   "R4"==.
           DISPLAY "L1" "L2" "Z".
           DISPLAY "A"
      D    "L3"
           "L4"
           "Z".
           GOBACK.
       END PROGRAM G2RPL06.
      *>--- test
      *> id: g2-replace-debugging-line-matching-mode
      *> rules: [2002-SR-7.1.3.2-10, 2002-GR-7.1.3.3-8, 2002-GR-7.1.3.3-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> WITH DEBUGGING MODE: every D line is compiled, so no leg
      *> depends on where replaced text is placed (§2002:H.2 "The
      *> standard is ambiguous as to how debugging lines are treated
      *> when used in conjunction with or imbedded within COPY and
      *> REPLACE statements"); each leg rests on an explicit rule.
      *> LEG 1 - §2002:7.1.3.2 SR10 "Pseudo-text-1 and pseudo-text-2
      *> may contain debugging lines": pseudo-text-2 "R1" "R2" ends on
      *> a D line; §2002:7.1.3.3 GR8f "the corresponding pseudo-text-2
      *> replaces the matched text in the source text": AR1R2Z. A
      *> pseudo-text-2 that dropped its D line prints AR1Z.
      *> LEG 2 - §2002:7.1.3.3 GR8c.6 "Text words within a debugging
      *> line participate in the matching": source "L3" on a D line
      *> matches: BR3Z (no match: BL3Z).
      *> LEG 3 - GR8c6 "A debugging indicator shall be treated as if
      *> it did not appear in the line": pseudo-text-1 "L5" "L6"
      *> matches source "L5" (normal line) "L6" (D line): R5Z (no
      *> match: L5L6Z).
      *> LEG 4 - §2002:7.1.3.3 GR3 "Partial-word-1 specifies the text
      *> to be replaced by partial-word-2": LEADING YY on the D-line
      *> word YY-VAL makes XX-VAL: NEW (no replacement: OLD).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RPL07.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1 WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XX-VAL PIC X(3) VALUE "NEW".
       01 YY-VAL PIC X(3) VALUE "OLD".
       PROCEDURE DIVISION.
       P1.
           REPLACE =="L1"== BY =="R1"
      D    "R2"==
                   =="L3"== BY =="R3"==
                   =="L5" "L6"== BY =="R5"==
                   LEADING ==YY== BY ==XX==.
           DISPLAY "A" "L1" "Z".
           DISPLAY "B"
      D    "L3"
           "Z".
           DISPLAY "L5"
      D    "L6"
           "Z".
      D    DISPLAY YY-VAL.
           GOBACK.
       END PROGRAM G2RPL07.
      *>--- test
      *> id: g2-replace-pseudo-text-directive-line-refused
      *> rules: [2002-SR-7.1.3.2-11]
      *> portable: unverified
      *>---
      *> §2002:7.1.3.2 SR11 - "Compiler directive lines shall not be
      *> specified within pseudo-text-1, pseudo-text-2, partial-word-1,
      *> or partial-word-2": pseudo-text-2 below holds a SOURCE FORMAT
      *> directive line (§2002:6.1.2: >> followed by a
      *> compiler-directive word). Refused at 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RPL04.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1.
       OBJECT-COMPUTER. COMPUTER-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "OLD".
       PROCEDURE DIVISION.
       P1.
           REPLACE ==XYZ== BY ==
           >>SOURCE FORMAT IS FIXED
           DISPLAY AAA==.
           XYZ
           STOP RUN.
      *>--- test
      *> id: g2-replace-debugging-line-mode
      *> rules: [2002-SR-7.1.3.2-4, 2002-SR-7.1.3.2-10, 2002-SR-7.1.3.2-11]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> WITH DEBUGGING MODE: §2002:12.2.4.3 GR4 "all debugging lines
      *> are compiled as if the debugging indicator was replaced by
      *> three spaces".
      *> L1 §2002:7.1.3.2 SR4 - "Pseudo-text-2 shall contain zero, one,
      *> or more text-words": the text-words of pseudo-text-2 are on a
      *> D line (§2002:7.1.3.2 SR10). With DEBUGGING MODE the inserted
      *> text-words compile whatever line they land on (§2002:12.2.4.3
      *> GR4 on a debugging line; an ordinary line compiles anyway), so
      *> DISPLAY EEE becomes DISPLAY FFF: NEW3 (OLD3 if unreplaced,
      *> nothing if the D line is lost). Whether REPLACE keeps them on a
      *> debugging line is not decided by the 2002 text (§2002:H.2 1));
      *> this leg holds under either reading.
      *> L2 §2002:7.1.3.2 SR11 - "Compiler directive lines shall not be
      *> specified within pseudo-text-1, pseudo-text-2, partial-word-1,
      *> or partial-word-2". A >>D line is not a compiler directive
      *> line: §2002:6.1.2 makes >>D "a debugging line when followed by
      *> at least one space character", >> a compiler-directive line
      *> only "when followed by a compiler-directive word". So the >>D
      *> line in pseudo-text-2 is permitted (SR10): XYZ becomes
      *> DISPLAY "DBG", compiled: DBG (a refusal if >>D is taken for a
      *> directive line). The refusal leg is
      *> g2-replace-pseudo-text-directive-line-refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RPL02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1 WITH DEBUGGING MODE.
       OBJECT-COMPUTER. COMPUTER-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EEE PIC X(4) VALUE "OLD3".
       01 FFF PIC X(4) VALUE "NEW3".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "MAIN".
           REPLACE ==DISPLAY EEE== BY ==
      D    DISPLAY FFF
           ==.
           DISPLAY EEE
           DISPLAY "L1".
           REPLACE ==XYZ== BY ==
           >>D DISPLAY "DBG"
           ==.
           XYZ
           DISPLAY "END".
           GOBACK.
       END PROGRAM G2RPL02.
      *>--- test
      *> id: g2-replace-debugging-line-partial-word-1-refused
      *> rules: [2002-SR-7.1.3.2-5]
      *> portable: unverified
      *>---
      *> §2002:7.1.3.2 SR5 - "Partial-word-1 shall consist of one
      *> text-word": partial-word-1 of the D-line REPLACE below holds
      *> two. No WITH DEBUGGING MODE: the REPLACE is processed before
      *> the D line becomes a comment (§2002:6.2.7, §2002:7.1.3.2 SR1),
      *> so the program is refused at 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RPL03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1.
       OBJECT-COMPUTER. COMPUTER-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "OLD".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "MAIN".
      D    REPLACE LEADING ==AA BB== BY ==CC==.
           DISPLAY AAA.
           STOP RUN.
      *>--- test
      *> id: pb5608-replace-partial-word-2-non-cobol-character-refused
      *> rules: [2002-SR-7.1.3.2-6]
      *> portable: unverified
      *>---
      *> §2002:7.1.3.2 SR6 - "Partial-word-2 shall consist of zero or
      *> one text-word"; §2002:7.1.1.4 - a text-word is "any other
      *> sequence of contiguous COBOL characters bounded by separators".
      *> Partial-word-2 holds the character U+00A4 (the currency sign),
      *> which is no character of the 2002 COBOL character repertoire
      *> (§2002:8.1.2), so Y¤Z is no text-word and
      *> partial-word-2 is no text-word the rule allows: the program is
      *> refused at 2002. COBOL-2014 takes a text-word from the
      *> compile-time coded character set (§2014:7.2.1.4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5608B.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE LEADING ==XX== BY ==Y¤Z==.
           DISPLAY W.
           STOP RUN.
      *>--- test
      *> id: pb5608-replace-partial-word-2-one-text-word-accepted
      *> rules: [2002-SR-7.1.3.2-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:7.1.3.2 SR6 - "Partial-word-2 shall consist of zero or
      *> one text-word"; §2002:7.1.1.4 - a text-word is "any other
      *> sequence of contiguous COBOL characters bounded by separators".
      *> Partial-word-2 YZ is one text-word: LEADING XX is replaced in
      *> XX1, which becomes YZ1, the data-name the program displays.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5608A.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 YZ1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE LEADING ==XX== BY ==YZ==.
           DISPLAY XX1.
           GOBACK.
       END PROGRAM PB5608A.
      *>--- test
      *> id: g2-replace-pseudo-text-continuation
      *> rules: [2002-SR-7.1.3.2-8]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:7.1.3.2 SR8 - "Character-strings within pseudo-text-1 and
      *> pseudo-text-2 may be continued in accordance with the rules of
      *> reference format", and §2002:6.2.4: "A COBOL word, literal, or
      *> picture character-string may be broken such that part of it
      *> appears on one or more subsequent lines"; a word is continued
      *> with a fixed continuation indicator.
      *> L1: the COBOL word WORKAREA is broken inside pseudo-text-1
      *> (WOR / - KAREA). §2002:6.4 rule 7b appends the continuation
      *> line's text from its first non-space character, so
      *> pseudo-text-1 is DISPLAY WORKAREA and matches: REPLACED
      *> (ORIG if the word is not rejoined; a refusal if a continued
      *> word is not allowed).
      *> L2: the literal "REPL...ACED" is broken inside pseudo-text-2.
      *> By §2002:6.2.4 "any spaces at the end of the fixed-form
      *> continued line are part of the literal": REPL starts in column
      *> 51, so columns 51-72 give REPL and 18 spaces, then ACED: a
      *> 26-character literal. MOVE W2 becomes MOVE of that literal;
      *> the program shows it between brackets and its length
      *> (spaces lost would give 08 or REPLACED).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RPL05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WORKAREA   PIC X(4) VALUE "ORIG".
       01  W2         PIC X(4) VALUE "ORG2".
       01  OUT2       PIC X(40).
       01  N          PIC 99.
       PROCEDURE DIVISION.
           REPLACE ==DISPLAY WOR
      -    KAREA== BY ==DISPLAY "REPLACED"==
                   ==MOVE W2 TO OUT2== BY ==MOVE "REPL                  
      -    "ACED" TO OUT2==.
           DISPLAY WORKAREA.
           MOVE W2 TO OUT2.
           MOVE 0 TO N.
           INSPECT OUT2 TALLYING N FOR CHARACTERS BEFORE "ACED".
           ADD 4 TO N.
           DISPLAY "[" OUT2(1:N) "] " N.
           GOBACK.
       END PROGRAM G2RPL05.
      *>--- test
      *> id: pb5700-replace-pseudo-text-word-322-accepted
      *> rules: [2002-SR-7.1.3.2-9]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:7.1.3.2 SR9 - "The length of a text-word within
      *> pseudo-text shall be from 1 through 322 characters".
      *> Pseudo-text-1 holds ZZ1 and ONE text-word of 322 characters (an
      *> alphanumeric literal of 320 characters with its quotation
      *> marks). The sequence ZZ1 followed by that literal is not in the
      *> text, so nothing is replaced and the program displays OKQ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5700D.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ZZ1 PIC X VALUE "Q".
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE ==ZZ1 "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"== BY ==ZZ2==.
           DISPLAY "OK" ZZ1.
           GOBACK.
       END PROGRAM PB5700D.
      *>--- test
      *> id: pb5700-replace-pseudo-text-word-323-refused
      *> rules: [2002-SR-7.1.3.2-9]
      *> portable: unverified
      *>---
      *> §2002:7.1.3.2 SR9 - "The length of a text-word within
      *> pseudo-text shall be from 1 through 322 characters".
      *> Pseudo-text-1 holds a text-word of 323 characters, one more
      *> than 2002 allows, so the program is refused at 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5700E.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ZZ1 PIC X VALUE "Q".
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE ==ZZ1 "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"== BY ==ZZ2==.
           DISPLAY "OK" ZZ1.
           STOP RUN.
