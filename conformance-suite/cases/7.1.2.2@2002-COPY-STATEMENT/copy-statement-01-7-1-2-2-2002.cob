      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-copy-within-copy-refused
      *> rules: [2002-SR-7.1.2.2-1]
      *> files: [G2CPA.cpy, G2CPL.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR1 - "a COPY statement shall not appear within a
      *> COPY statement": pseudo-text-2 of the REPLACING phrase below
      *> holds COPY G2CPL. The program is not conforming and is refused
      *> at 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CPY03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1.
       OBJECT-COMPUTER. COMPUTER-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 0.
       01 AAA PIC X(3) VALUE "OLD".
       01 BBB PIC X(3) VALUE "NEW".
       PROCEDURE DIVISION.
       P1.
           COPY G2CPA REPLACING ==AAA== BY =="X" COPY G2CPL.==.
           STOP RUN.
      *>--- test
      *> id: g2-copy-placement-debugging-mode
      *> rules: [2002-SR-7.1.2.2-1, 2002-SR-7.1.2.2-2, 2002-SR-7.1.2.2-5, 2002-SR-7.1.2.2-13, 2002-SR-7.1.2.2-14, 2002-SR-7.1.2.2-15]
      *> accept: [2002]
      *> files: [G2CPHEAD.cpy, G2CPMID.cpy, G2CPN.cpy, G2CPL.cpy, G2CPL2.cpy, G2CPNEST.cpy, G2CPIN.cpy, G2CPPW.cpy, G2CPPZ.cpy, G2CPA.cpy]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:7.1.2.2 SR1 - "A COPY statement may be specified anywhere
      *> in source text or in library text" that a character-string or a
      *> separator may appear: mid-statement (DISPLAY / COPY G2CPMID.
      *> prints MID), inside a parenthesis (prints 1), on a fixed D
      *> debugging line (FROMLIB), on a >>D floating debugging line
      *> (FROMLIT) and in library text (G2CPNEST holds COPY G2CPIN:
      *> OUTER-LIB then INNER-LIB). A 2002 debugging line carries
      *> character-strings, and §2002:6.2.7 turns it into a comment only
      *> "After all COPY and REPLACE statements have been processed";
      *> WITH DEBUGGING MODE compiles the copied text. A COPY left
      *> unprocessed on a D line, or a nested COPY not expanded, drops a
      *> line. §2002:7.1.2.2 SR2 - "A COPY statement shall be preceded
      *> by a space except when it is the first statement in a
      *> compilation group": the program opens with COPY G2CPHEAD (its
      *> IDENTIFICATION DIVISION and PROGRAM-ID), and "( COPY G2CPN. )"
      *> is preceded by a space. A refusal of either fails the compile.
      *> §2002:7.1.2.2 SR5 - "Literal-1 and literal-2 shall be
      *> alphanumeric literals": COPY "G2CPL2" on the >>D line names its
      *> library text by an alphanumeric literal (FROMLIT).
      *> §2002:7.1.2.2 SR13 - "Compiler directive lines shall not be
      *> specified within pseudo-text-1, pseudo-text-2, partial-word-1,
      *> or partial-word-2"; a >>D line is a debugging line, which SR12
      *> lets pseudo-text hold ("Pseudo-text-1 and pseudo-text-2 may
      *> contain debugging lines"), not a directive line. Pseudo-text-2
      *> below holds ">>D AAA. DISPLAY", which by §2002:7.1.2.3 GR13
      *> stays on a debugging line and compiles in debugging mode:
      *> G2CPA's DISPLAY AAA. becomes DISPLAY AAA. DISPLAY BBB. (OLD,
      *> NEW). Treated as a directive it is refused; dropped, only NEW
      *> prints. §2002:7.1.2.2 SR14 - "Partial-word-1 shall consist of
      *> one text-word" and SR15 - "Partial-word-2 shall consist of zero
      *> or one text-word": on D lines, LEADING ==XX== BY ==YY== turns
      *> XXITEM into YYITEM (PW1-NEW), and LEADING ==ZZ== BY == == (zero
      *> text-words) deletes the matched characters, §2002:7.1.2.3 GR10f
      *> "deleted when partial-word-2 consists of zero text-words":
      *> ZZW-ITEM becomes W-ITEM (PW2-NEW). An unreplaced word prints
      *> the OLD value.
       COPY G2CPHEAD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1 WITH DEBUGGING MODE.
       OBJECT-COMPUTER. COMPUTER-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 0.
       01 XXITEM PIC X(7) VALUE "PW1-OLD".
       01 YYITEM PIC X(7) VALUE "PW1-NEW".
       01 ZZW-ITEM PIC X(7) VALUE "PW2-OLD".
       01 W-ITEM PIC X(7) VALUE "PW2-NEW".
       01 AAA PIC X(3) VALUE "OLD".
       01 BBB PIC X(3) VALUE "NEW".
       PROCEDURE DIVISION.
       P1.
           DISPLAY
           COPY G2CPMID.
           COMPUTE X = ( COPY G2CPN. )
           DISPLAY X.
      D    COPY G2CPL.
       >>D COPY "G2CPL2".
           COPY G2CPNEST.
      D    COPY G2CPPW REPLACING LEADING ==XX== BY ==YY==.
      D    COPY G2CPPZ REPLACING LEADING ==ZZ== BY == ==.
           COPY G2CPA REPLACING ==AAA== BY ==
       >>D AAA. DISPLAY
           BBB==.
           STOP RUN.
      *>--- test
      *> id: g2-copy-debugging-line-no-mode
      *> rules: [2002-SR-7.1.2.2-1, 2002-SR-7.1.2.2-6]
      *> accept: [2002]
      *> files: [G2CPL.cpy, G2CPA.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR1 - a COPY statement "may be specified anywhere
      *> in source text" a character-string may appear, a D line
      *> included. Without WITH DEBUGGING MODE, §2002:6.2.7: "After all
      *> COPY and REPLACE statements have been processed, a debugging
      *> line has the characteristics of a comment line", and by
      *> §2002:7.1.2.3 GR13 the text the D-line COPY introduces is on
      *> debugging lines: FROMLIB does not print. Compiling the copied
      *> text prints FROMLIB. §2002:7.1.2.2 SR6 - "Pseudo-text-1 shall
      *> contain one or more text-words": the only text-word of
      *> pseudo-text-1 (AAA) is on a D line, which SR12 permits, and
      *> §2002:7.1.2.3 GR10c.6 "Text-words within a debugging line
      *> participate in the matching", so it is a text-word: G2CPA's
      *> DISPLAY AAA. becomes DISPLAY BBB. (NEW). A pseudo-text-1 read
      *> as empty is refused; an unmatched AAA prints OLD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CPY02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1.
       OBJECT-COMPUTER. COMPUTER-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "OLD".
       01 BBB PIC X(3) VALUE "NEW".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "MAIN".
      D    COPY G2CPL.
           COPY G2CPA REPLACING ==
      D    AAA
           == BY ==BBB==.
           DISPLAY "END".
           GOBACK.
       END PROGRAM G2CPY02.
      *>--- test
      *> id: pb5085-replacing-directive-indicator
      *> rules: [2002-SR-7.1.2.2-10]
      *> files: [PB5085LD.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR10 (cite.py --check: OK): "Word-1 or word-2 may be any
      *> single COBOL word except 'COPY', the compiler directive indicator, the
      *> floating debug indicator, or the comment indicator." The REPLACING
      *> phrase below names the compiler directive indicator as word-1, so the
      *> program is not conforming: refused (COBOL7006) at 2002 and at 2014
      *> (§2014:7.2.2.2 SR10 keeps the directive indicator). 85 has no such
      *> indicator as a word, and 2023 removed the word operand forms. The
      *> library text PB5085LD holds one line, DISPLAY "OK". (kb/Work PB5085)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5085DI.
       PROCEDURE DIVISION.
       P1.
           COPY PB5085LD REPLACING >> BY DISPLAY.
           STOP RUN.
      *>--- test
      *> id: pb5608-copy-replacing-identifier-non-cobol-character-refused
      *> rules: [2002-SR-7.1.2.2-10]
      *> files: [PB5608I.cpy]
      *> portable: unverified
      *>---
      *> Identifier-1 below is X<U+20AC> OF G. Its data-name is a COBOL
      *> word, whose characters §2002:8.3.1.1 (cite.py --check: OK)
      *> limits to "basic letters, basic digits, extended letters, and
      *> the basic special characters hyphen and underscore"; U+20AC
      *> EURO SIGN is in no Annex B, so the operand is refused
      *> (COBOL2773) at 2002 and at 2014 (§2014:8.3.1.1).
      *> CAN FAIL: identifier-1 MATCHES the library's X<U+20AC> OF G,
      *> which is replaced by Y, so no library word reaches the lexer
      *> and the operand screen is the only source of COBOL2773
      *> (without it the program compiles and prints Y).
      *> The library text PB5608I holds DISPLAY X<U+20AC> OF G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5608I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          02 Y PIC X VALUE "Y".
       PROCEDURE DIVISION.
       MAIN-P.
           COPY PB5608I REPLACING X€ OF G BY Y.
           STOP RUN.
      *>--- test
      *> id: pb5608-copy-replacing-word-non-cobol-character-refused
      *> rules: [2002-SR-7.1.2.2-10]
      *> files: [PB5608V.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR10 (cite.py --check: OK): "Word-1 or word-2 may
      *> be any single COBOL word except 'COPY'"; §2002:8.3.1.1 (OK):
      *> "Each character of a COBOL word that is not a special character
      *> word shall be selected from the set of basic letters, basic
      *> digits, extended letters, and the basic special characters
      *> hyphen and underscore". Word-1 below is X, U+20AC EURO SIGN,
      *> which no Annex B holds, so it is no COBOL word and the program
      *> is refused (COBOL2773). 2014 keeps both rules (§2014:7.2.2.2
      *> SR10, §2014:8.3.1.1) and refuses it too, although a 2014
      *> text-word takes any character of the coded set (written as
      *> pseudo-text the operand is accepted there:
      *> pb5608-copy-pseudo-text-coded-set-character-accepted).
      *> CAN FAIL: word-1 MATCHES the library's only X<U+20AC>, which is
      *> replaced by "Z", so no library word reaches the lexer and the
      *> operand screen is the only source of COBOL2773 (without it the
      *> program compiles and prints Z).
      *> The library text PB5608V holds one line, DISPLAY X<U+20AC>.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5608V.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY PB5608V REPLACING X€ BY "Z".
           STOP RUN.
      *>--- test
      *> id: g2-copy-replacing-word-operands
      *> rules: [2002-SR-7.1.2.2-10, 2002-GR-7.1.2.3-8]
      *> accept: [2002]
      *> files: [G2CWA.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR10 - "Word-1 or word-2 may be any single COBOL
      *> word except 'COPY', the compiler directive indicator, the
      *> floating debug indicator, or the comment indicator": the form
      *> word-1 BY word-2 is GRANTED for any other COBOL word, reserved
      *> words included. The refusal of the excepted words is
      *> pb5085-replacing-directive-indicator; this case shows the
      *> granted form ACCEPTED and applied (§2002:7.1.2.3 GR8, GR9):
      *>   MOVE BY ADD - a reserved word (a verb, not a figurative
      *>     constant, so no reading as literal-3/literal-4 of SR4
      *>     arises) as word-1 and as word-2: MOVE 1 TO G2W-N becomes
      *>     ADD 1 TO G2W-N, and G2W-N (VALUE 5) -> N=6. Unreplaced,
      *>     N=1.
      *>   SHOWIT BY DISPLAY - a user word as word-1, a reserved word
      *>     as word-2: unreplaced, SHOWIT is no verb and the compile
      *>     fails.
      *>   XXW BY YYW - user word by user word: Y=[yw]; the text-word
      *>     XXW-2 is not the word XXW (§2002:7.1.2.3 GR10b, whole
      *>     text-words only) and keeps its value -> [x2].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CPW10.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G2W-N PIC 9 VALUE 5.
       01 XXW PIC X(2) VALUE "xw".
       01 YYW PIC X(2) VALUE "yw".
       01 XXW-2 PIC X(2) VALUE "x2".
       PROCEDURE DIVISION.
       P1.
           COPY G2CWA REPLACING MOVE BY ADD
                SHOWIT BY DISPLAY XXW BY YYW.
           GOBACK.
       END PROGRAM G2CPW10.
      *>--- test
      *> id: pb5700-copy-library-text-word-323-refused
      *> rules: [2002-SR-7.1.2.2-11]
      *> files: [PB5700L.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR11 - "The length of a text-word within
      *> pseudo-text and within library text shall be from 1 through 322
      *> character positions".
      *> The library text holds one text-word of 323 character positions
      *> (a continued alphanumeric literal), the library-text half of
      *> the rule, so the COPY statement is refused at 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5700C.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY PB5700L.
           STOP RUN.
      *>--- test
      *> id: pb5700-copy-pseudo-text-word-322-accepted
      *> rules: [2002-SR-7.1.2.2-11]
      *> accept: [2002]
      *> files: [PB5700A.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR11 - "The length of a text-word within
      *> pseudo-text and within library text shall be from 1 through 322
      *> character positions".
      *> Pseudo-text-1 holds ONE text-word, an alphanumeric literal of
      *> 320 characters with its two quotation marks: 322 character
      *> positions, the longest 2002 allows. It matches nothing of the
      *> library text, so the library text is copied unchanged and the
      *> program displays COPIED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5700A.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY PB5700A REPLACING =="AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"== BY ==S==.
           GOBACK.
       END PROGRAM PB5700A.
      *>--- test
      *> id: pb5700-copy-pseudo-text-word-323-refused
      *> rules: [2002-SR-7.1.2.2-11]
      *> files: [PB5700A.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR11 - "The length of a text-word within
      *> pseudo-text and within library text shall be from 1 through 322
      *> character positions".
      *> Pseudo-text-1 holds ONE text-word of 323 character positions
      *> (an alphanumeric literal of 321 characters with its quotation
      *> marks), one more than 2002 allows, so the program is refused at
      *> 2002. COBOL-2014 and 2023 allow 65,535 (§2014:7.2.2.2 SR11,
      *> §2023:7.2.3.3 SR9).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5700B.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY PB5700A REPLACING =="AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"== BY ==S==.
           STOP RUN.
      *>--- test
      *> id: g2-copy-pseudo-text-directive-line-refused
      *> rules: [2002-SR-7.1.2.2-13]
      *> files: [G2CPA.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR13 - "Compiler directive lines shall not be
      *> specified within pseudo-text-1, pseudo-text-2, partial-word-1,
      *> or partial-word-2": pseudo-text-2 below holds a SOURCE FORMAT
      *> directive line. Refused at 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CPY06.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1.
       OBJECT-COMPUTER. COMPUTER-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 0.
       01 AAA PIC X(3) VALUE "OLD".
       01 BBB PIC X(3) VALUE "NEW".
       PROCEDURE DIVISION.
       P1.
           COPY G2CPA REPLACING ==AAA== BY ==
       >>SOURCE FORMAT IS FIXED
           BBB==.
           STOP RUN.
      *>--- test
      *> id: g2-copy-debugging-line-partial-word-1-refused
      *> rules: [2002-SR-7.1.2.2-14]
      *> files: [G2CPA.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR14 - "Partial-word-1 shall consist of one
      *> text-word": partial-word-1 of the D-line COPY below holds two.
      *> The COPY is processed before the D line becomes a comment
      *> (§2002:6.2.7), so the program is refused at 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CPY07.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1.
       OBJECT-COMPUTER. COMPUTER-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 0.
       01 AAA PIC X(3) VALUE "OLD".
       01 BBB PIC X(3) VALUE "NEW".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "MAIN".
      D    COPY G2CPA REPLACING LEADING ==AA BB== BY ==CC==.
           STOP RUN.
