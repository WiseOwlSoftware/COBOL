      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-copy-debugging-line-partial-word-2-refused
      *> rules: [2002-SR-7.1.2.2-15]
      *> files: [G2CPA.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR15 - "Partial-word-2 shall consist of zero or
      *> one text-word": partial-word-2 of the D-line COPY below holds
      *> two. The COPY is processed before the D line becomes a comment
      *> (§2002:6.2.7), so the program is refused at 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CPY08.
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
      D    COPY G2CPA REPLACING LEADING ==AA== BY ==BB CC==.
           STOP RUN.
      *>--- test
      *> id: g2-copy-debugging-line-no-space-refused
      *> rules: [2002-SR-7.1.2.2-2]
      *> files: [G2CPN.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR2 - "A COPY statement shall be preceded by a
      *> space except when it is the first statement in a compilation
      *> group". On the D line below COPY follows "(" with no space; a
      *> 2002 debugging line is processed for COPY before it is compiled
      *> or becomes a comment (§2002:6.2.7), so the rule applies there.
      *> Refused at 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CPY04.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1 WITH DEBUGGING MODE.
       OBJECT-COMPUTER. COMPUTER-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 0.
       01 AAA PIC X(3) VALUE "OLD".
       01 BBB PIC X(3) VALUE "NEW".
       PROCEDURE DIVISION.
       P1.
      D    COMPUTE X = (COPY G2CPN. )
           DISPLAY X.
           STOP RUN.
      *>--- test
      *> id: g2-copy-debugging-line-national-literal-refused
      *> rules: [2002-SR-7.1.2.2-5]
      *> files: [G2CPL.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR5 - "Literal-1 and literal-2 shall be
      *> alphanumeric literals". The COPY on the D line names its
      *> library text by a national literal. Without WITH DEBUGGING MODE
      *> the D line becomes a comment only after COPY processing
      *> (§2002:6.2.7), so the COPY is still processed and the program
      *> is refused at 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CPY05.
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
      D    COPY N"G2CPL".
           STOP RUN.
      *>--- test
      *> id: g2-copy-pseudo-text-1-no-text-word-refused
      *> rules: [2002-SR-7.1.2.2-6]
      *> files: [G2CPA.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR6 - "Pseudo-text-1 shall contain one or more
      *> text-words, at least one of which shall be neither a separator
      *> comma nor a separator semicolon". The only content of
      *> pseudo-text-1 is a separator comma on a D line. Without WITH
      *> DEBUGGING MODE the D line becomes a comment only after COPY
      *> processing (§2002:6.2.7), so the comma is part of
      *> pseudo-text-1 (SR12), which then holds no qualifying text-word,
      *> and the program is refused at 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CPY10.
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
           COPY G2CPA REPLACING ==
      D    ,
           == BY ==BBB==.
           STOP RUN.
      *>--- test
      *> id: pb5700-copy-replacing-subscript-arithmetic-refused
      *> rules: [2002-SR-7.1.2.2-9]
      *> files: [PB5700S.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR9 - "If subscripting is specified, it shall not
      *> include any arithmetic expressions as subscripts with the
      *> exception of a single literal or identifier, or an identifier
      *> plus or minus an integer".
      *> Text-1 is T(I * 2): its subscript is an arithmetic expression,
      *> so the program is refused at 2002 and at 2014 (§2014:7.2.2.2
      *> SR9 has the same text). COBOL-2023 removed the identifier
      *> operand (COBOL0902).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5700G.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT VALUE "abc".
          05 T PIC X OCCURS 3.
       01 I PIC 9 VALUE 1.
       01 J PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY PB5700S REPLACING T(I * 2) BY T(3).
           STOP RUN.
      *>--- test
      *> id: pb5700-copy-replacing-subscript-offset-accepted
      *> rules: [2002-SR-7.1.2.2-9]
      *> accept: [2002]
      *> files: [PB5700S.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR9 - "If subscripting is specified, it shall not
      *> include any arithmetic expressions as subscripts with the
      *> exception of a single literal or identifier, or an identifier
      *> plus or minus an integer".
      *> Text-1 is T(I + 1): an identifier plus an integer is a
      *> subscript the rule leaves, and text-1 matches the library text
      *> T(I + 1), which is replaced by text-2 T(3). The library text
      *> displays T(3) and T(J): with J 3 both are c, so the program
      *> displays cc, where an unreplaced T(I + 1) would display b.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5700F.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT VALUE "abc".
          05 T PIC X OCCURS 3.
       01 I PIC 9 VALUE 1.
       01 J PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY PB5700S REPLACING T(I + 1) BY T(3).
           GOBACK.
       END PROGRAM PB5700F.
