      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2dir02_flag02_not_a_2002_directive
      *> rules: [2002-FMT-7.2.1]
      *> portable: unverified
      *>---
      *> §2002:7.2.1 with §2002:7.2.2 SR6 - compiler-instruction "is
      *>   composed of compiler-directive words, system-names, and
      *>   user-defined words as specified in the syntax of each
      *>   directive"; the 2002 directives are 7.2.8 to 7.2.19, and
      *>   FLAG-02 is not among them (it is a later edition's word).
      *>   >>FLAG-02 is therefore no 2002 compiler-instruction and the
      *>   program is refused at --std 2002 (the accepted forms are
      *>   g2dir01_every_directive_spacing). It fails if the 2002 mode
      *>   admits a later edition's directive.
       >>FLAG-02 ALL ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DIR02.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RAN"
           STOP RUN.
      *>--- test
      *> id: g2dir01_every_directive_spacing
      *> rules: [2002-FMT-7.2.1, 2002-SR-7.2.2-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:7.2.1 - the general format of a compiler directive is
      *>   ">>compiler-instruction", and compiler-instruction "is
      *>   composed of compiler-directive words, system-names, and
      *>   user-defined words as specified in the syntax of each
      *>   directive" (§2002:7.2.2 SR6). The 2002 directives are
      *>   7.2.8 to 7.2.19: CALL-CONVENTION, DEFINE, EVALUATE, FLAG-85,
      *>   FLAG-NATIVE-ARITHMETIC, IF, LEAP-SECOND, LISTING, PAGE,
      *>   PROPAGATE, SOURCE FORMAT, TURN. Every one is written below,
      *>   each in its 2002 general format, FLAG-85 and
      *>   FLAG-NATIVE-ARITHMETIC (2002 only) among them.
      *> §2002:7.2.2 SR5 - "The compiler directive indicator shall be
      *>   treated as though it were followed by a space if no space is
      *>   specified after the indicator": every directive is written
      *>   once as ">>WORD" and once as ">> WORD", and the IF/ELSE/
      *>   END-IF and EVALUATE/WHEN/END-EVALUATE phrases are written
      *>   both ways, so a compiler that recognizes only one spelling
      *>   refuses the program or selects the wrong lines.
      *> Placement: LEAP-SECOND and PROPAGATE "shall not be specified
      *>   within a compilation unit" (§2002:7.2.14.2 SR1,
      *>   §2002:7.2.17.2 SR1), so they precede IDENTIFICATION DIVISION;
      *>   FLAG-85 and FLAG-NATIVE-ARITHMETIC sit "only between
      *>   statements in the procedure division" (§2002:7.2.11.2 SR1,
      *>   §2002:7.2.12.2 SR1). LISTING, PAGE, CALL-CONVENTION, TURN,
      *>   LEAP-SECOND, PROPAGATE, FLAG-85 and FLAG-NATIVE-ARITHMETIC
      *>   select no lines and print nothing; native arithmetic is in
      *>   effect (no ARITHMETIC clause), so "no flagging of native
      *>   arithmetic occurs" (§2002:7.2.12.3 GR4).
      *> EXPECTED OUTPUT, DERIVED:
      *>   A          the first DISPLAY.
      *>   IF1-TRUE   V1 (>>DEFINE, no space) is 1: >>IF TRUE includes
      *>              text-1 (§2002:7.2.13.3 GR2).
      *>   IF2-FALSE  V2 (>> DEFINE, a space) is 2, so >> IF V2 = 1 is
      *>              FALSE and the >> ELSE text-2 is included
      *>              (§2002:7.2.13.3 GR3).
      *>   EV1-TWO    >>EVALUATE V2: the >>WHEN 2 is equal to the
      *>              subject (§2002:7.2.10.3 GR4a).
      *>   EV2-OTHER  >> EVALUATE V1: >> WHEN 2 is not equal, so the
      *>              >> WHEN OTHER text-2 is included (GR5).
      *>   2          N is 1 and ADD 1 TO N makes it 2.
       >>SOURCE FORMAT IS FIXED
       >> SOURCE FORMAT IS FIXED
       >>CALL-CONVENTION COBOL
       >> CALL-CONVENTION COBOL
       >>DEFINE V1 AS 1
       >> DEFINE V2 AS 2
       >>LEAP-SECOND OFF
       >> LEAP-SECOND OFF
       >>PROPAGATE OFF
       >> PROPAGATE OFF
       >>LISTING ON
       >> LISTING ON
       >>TURN EC-SIZE CHECKING ON
       >> TURN EC-SIZE CHECKING ON
       >>PAGE comment text without a space
       >> PAGE comment text after a space
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DIR01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A"
           >>FLAG-85 ALL ON
           >> FLAG-85 MOVE OFF
           >>FLAG-NATIVE-ARITHMETIC ON
           ADD 1 TO N
           >> FLAG-NATIVE-ARITHMETIC OFF
           >>IF V1 = 1
           DISPLAY "IF1-TRUE"
           >>ELSE
           DISPLAY "IF1-FALSE"
           >>END-IF
           >> IF V2 = 1
           DISPLAY "IF2-TRUE"
           >> ELSE
           DISPLAY "IF2-FALSE"
           >> END-IF
           >>EVALUATE V2
           >>WHEN 1
           DISPLAY "EV1-ONE"
           >>WHEN 2
           DISPLAY "EV1-TWO"
           >>WHEN OTHER
           DISPLAY "EV1-OTHER"
           >>END-EVALUATE
           >> EVALUATE V1
           >> WHEN 2
           DISPLAY "EV2-TWO"
           >> WHEN OTHER
           DISPLAY "EV2-OTHER"
           >> END-EVALUATE
           >>LISTING OFF
           DISPLAY N
           GOBACK.
       END PROGRAM G2DIR01.
      *>--- test
      *> id: g2cd06_directive_lines_not_replaced
      *> rules: [2002-GR-7.2.3-1]
      *> accept: [2002]
      *> files: [G2CDW.cpy, G2CDL.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.2.3 GR1 - "A compiler directive line is not affected by
      *>   the replacing action of a COPY statement or a REPLACE
      *>   statement." Exercised for the 2002 COPY REPLACING operand
      *>   forms word-1 and literal-3 (§2002:7.1.2.1; "Each matched
      *>   occurrence of pseudo-text-1, text-1, word-1, literal-3, or
      *>   partial-word-1 in the library text is replaced",
      *>   §2002:7.1.2.3 GR8), for pseudo-text against the 2002
      *>   FLAG-85 and FLAG-NATIVE-ARITHMETIC directive lines, and for
      *>   REPLACE against a DEFINE line.
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   W1-TEXT-1      word-1 CVW BY word-2 DNW rewrites the source
      *>                  line MOVE 1 TO CVW in G2CDW (CVW is no data
      *>                  item: an unreplaced MOVE fails the compile).
      *>   W1-DIR-KEPT    G2CDW's >>DEFINE CVW AS 1 is not rewritten, so
      *>                  CVW is defined (§2002:7.2.7.3.3 GR1); a
      *>                  rewritten line defines DNW instead and prints
      *>                  W1-DIR-REPLACED.
      *>   W1-DNW-UNDEF   and DNW is not a compilation variable.
      *>                  (==ALL ON== BY ==BOGUS== leaves G2CDW's
      *>                  >>FLAG-85 ALL ON and its FLAG-NATIVE-ARITHMETIC
      *>                  ON line alone: a rewritten >>FLAG-85 BOGUS is
      *>                  malformed and fails the compile.)
      *>   L3-TEXT-NEW    literal-3 "OLD" BY literal-4 "NEW" rewrites
      *>                  the DISPLAY in G2CDL.
      *>   L3-DIR-KEPT    G2CDL's >>DEFINE CVL AS "OLD" is not rewritten,
      *>                  so CVL references "OLD" (§2002:7.2.9.3 GR7).
      *>   R-TEXT-3       REPLACE ==1== BY ==3== rewrites DISPLAY 1.
      *>   R-DIR-KEPT     but not the >>DEFINE RV AS 1 line, so RV = 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CD06.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DNW PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           MOVE 0 TO DNW
           COPY G2CDW REPLACING CVW BY DNW
                                ==ALL ON== BY ==BOGUS==
                                ==ON== BY ==BOGUS==.
           DISPLAY "W1-TEXT-" DNW
       >>IF CVW IS DEFINED
           DISPLAY "W1-DIR-KEPT"
       >>ELSE
           DISPLAY "W1-DIR-REPLACED"
       >>END-IF
       >>IF DNW IS DEFINED
           DISPLAY "W1-DNW-DEFINED"
       >>ELSE
           DISPLAY "W1-DNW-UNDEF"
       >>END-IF
           COPY G2CDL REPLACING "OLD" BY "NEW".
       >>IF CVL = "OLD"
           DISPLAY "L3-DIR-KEPT"
       >>ELSE
           DISPLAY "L3-DIR-REPLACED"
       >>END-IF
           REPLACE ==1== BY ==3==.
       >>DEFINE RV AS 1
           DISPLAY "R-TEXT-" 1
           REPLACE OFF.
       >>IF RV = 1
           DISPLAY "R-DIR-KEPT"
       >>ELSE
           DISPLAY "R-DIR-REPLACED"
       >>END-IF
           GOBACK.
       END PROGRAM G2CD06.
      *>--- test
      *> id: g2cd02_flag85_continued_refused
      *> rules: [2002-SR-7.2.2-1]
      *> portable: unverified
      *>---
      *> §2002:7.2.2 SR1 - "A compiler directive shall be specified on
      *> one line, except for the EVALUATE and the IF directives for
      *> which specific rules are specified." The 2002 FLAG-85 directive
      *> (§2002:7.2.11) below is continued onto a column-7 hyphen line.
      *> FLAG-85 is not EVALUATE or IF, so the continuation violates SR1
      *> and the program is refused at 2002 at the continuation line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CD02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           DISPLAY "A"
       >>FLAG-85 ALL
      -    ON
           DISPLAY "B"
           STOP RUN.
      *>--- test
      *> id: g2cd03_fna_continued_refused
      *> rules: [2002-SR-7.2.2-1]
      *> portable: unverified
      *>---
      *> §2002:7.2.2 SR1 - "A compiler directive shall be specified on
      *> one line, except for the EVALUATE and the IF directives for
      *> which specific rules are specified." The 2002
      *> FLAG-NATIVE-ARITHMETIC directive (§2002:7.2.12) below is
      *> continued onto a column-7 hyphen line, which SR1 forbids; the
      *> program is refused at 2002 at the continuation line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CD03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           DISPLAY "A"
       >>FLAG-NATIVE-ARITHMETIC
      -    ON
           DISPLAY "B"
           STOP RUN.
      *>--- test
      *> id: g2cd01_one_line_directives
      *> rules: [2002-SR-7.2.2-1, 2002-SR-7.2.2-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:7.2.2 SR1 - "A compiler directive shall be specified on
      *>   one line, except for the EVALUATE and the IF directives for
      *>   which specific rules are specified." The 2002 directive set
      *>   includes FLAG-85 (§2002:7.2.11) and FLAG-NATIVE-ARITHMETIC
      *>   (§2002:7.2.12), each written here whole on one line, between
      *>   statements of the procedure division (§2002:7.2.11.2 SR1,
      *>   §2002:7.2.12.2 SR1). The >>IF / >>ELSE / >>END-IF directive
      *>   spans several lines under its own rules (§2002:7.2.13.2).
      *> §2002:7.2.2 SR2 - "A compiler directive shall be preceded only
      *>   by zero, one, or more space characters." The directives start
      *>   at column 8 (zero spaces before them in the program-text
      *>   area, §2002:7.2.2 SR3), column 9 (one) and column 16 (more).
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   A        the program compiles: a one-line FLAG-85 or
      *>            FLAG-NATIVE-ARITHMETIC directive with zero, one or
      *>            more leading spaces is permitted (a refusal of any
      *>            of them fails the compile and prints nothing).
      *>   B        FLAG-85 / FLAG-NATIVE-ARITHMETIC only flag
      *>            (§2002:7.2.11.3 GR1, §2002:7.2.12.3 GR1); they change
      *>            no statement's execution.
      *>   IF-ONE   >>IF 1 = 1 is TRUE, text-1 is included
      *>            (§2002:7.2.13.3 GR2); the multi-line IF directive is
      *>            the exception SR1 names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CD01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           DISPLAY "A"
       >>FLAG-85 ALL ON
        >>FLAG-NATIVE-ARITHMETIC ON
           DISPLAY "B"
               >>FLAG-85 ALL OFF
       >>FLAG-NATIVE-ARITHMETIC OFF
       >>IF 1 = 1
           DISPLAY "IF-ONE"
       >>ELSE
           DISPLAY "IF-BAD"
       >>END-IF
           GOBACK.
       END PROGRAM G2CD01.
      *>--- test
      *> id: g2cd04_flag85_after_text_refused
      *> rules: [2002-SR-7.2.2-2]
      *> portable: unverified
      *>---
      *> §2002:7.2.2 SR2 - "A compiler directive shall be preceded only
      *> by zero, one, or more space characters." The 2002 FLAG-85
      *> directive (§2002:7.2.11) below follows program text (DISPLAY
      *> "B") on its line, so it is preceded by characters other than
      *> spaces; refused at 2002 at that line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CD04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           DISPLAY "A"
           DISPLAY "B" >>FLAG-85 ALL ON
           STOP RUN.
      *>--- test
      *> id: g2cd05_fna_after_text_refused
      *> rules: [2002-SR-7.2.2-2]
      *> portable: unverified
      *>---
      *> §2002:7.2.2 SR2 - "A compiler directive shall be preceded only
      *> by zero, one, or more space characters." The 2002
      *> FLAG-NATIVE-ARITHMETIC directive (§2002:7.2.12) below follows
      *> program text (DISPLAY "B") on its line; refused at 2002 at that
      *> line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CD07.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           DISPLAY "A"
           DISPLAY "B" >>FLAG-NATIVE-ARITHMETIC ON
           STOP RUN.
