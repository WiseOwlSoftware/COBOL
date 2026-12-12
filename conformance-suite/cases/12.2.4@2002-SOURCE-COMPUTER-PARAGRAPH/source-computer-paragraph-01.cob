      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2src01_debugging_mode_contained
      *> rules: [2002-GR-12.2.4.3-1]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:12.2.4.3 GR1 - "All clauses of the SOURCE-COMPUTER
      *> paragraph apply to the source unit in which they are
      *> explicitly or implicitly specified and to any source unit
      *> contained within that source unit." At 2002 the paragraph's
      *> clauses are computer-name-1 and WITH DEBUGGING MODE
      *> (§2002:12.2.4.1), so the rule carries DEBUGGING MODE into
      *> contained programs, where §2002:12.2.4.3 GR4 then applies:
      *> "If the DEBUGGING MODE clause is specified in a source unit,
      *> all debugging lines are compiled as if the debugging
      *> indicator was replaced by three spaces."
      *>   cite.py --check "§2002:12.2.4.3 GR1" "All clauses of the
      *>   SOURCE-COMPUTER paragraph apply to the source unit in which
      *>   they are explicitly or implicitly specified and to any
      *>   source unit contained within that source unit" -> OK
      *>   cite.py --check "§2002:12.2.4.3 GR4" "If the DEBUGGING MODE
      *>   clause is specified in a source unit, all debugging lines
      *>   are compiled as if the debugging indicator was replaced by
      *>   three spaces" -> OK
      *> G2SCP01 has the clause; G2SRC1A is contained in it and
      *> G2SRC1B is contained in G2SRC1A (an indirectly contained
      *> unit is inside the containing source unit, §2002:4 "source
      *> unit": "including any contained source units"). Neither
      *> contained program may have a configuration section
      *> (§2002:12.2.2 SR1), so each gets the clause only through GR1.
      *> Derived output, one line per DISPLAY, every debugging line
      *> compiled as ordinary source:
      *>   OUTER, OUTER-DEBUG        (fixed D line in G2SCP01, GR4)
      *>   INNER1, INNER1-DEBUG      (fixed D line, inherited, GR1)
      *>   INNER1-FLOAT-DEBUG        (floating >>D line, §2002:6.1.2,
      *>                              inherited, GR1)
      *>   INNER2, INNER2-DEBUG      (indirectly contained, GR1)
      *> Each *-DEBUG line fails alone: a compiler that applied the
      *> clause only to its own unit would print OUTER-DEBUG and
      *> none of the INNER ones (§2002:12.2.4.3 GR5 would make
      *> them comment lines).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SCP01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
           DISPLAY "OUTER".
      D    DISPLAY "OUTER-DEBUG".
           CALL "G2SRC1A".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SRC1A.
       PROCEDURE DIVISION.
           DISPLAY "INNER1".
      D    DISPLAY "INNER1-DEBUG".
           >>D DISPLAY "INNER1-FLOAT-DEBUG".
           CALL "G2SRC1B".
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SRC1B.
       PROCEDURE DIVISION.
           DISPLAY "INNER2".
      D    DISPLAY "INNER2-DEBUG".
           GOBACK.
       END PROGRAM G2SRC1B.
       END PROGRAM G2SRC1A.
       END PROGRAM G2SCP01.
      *>--- test
      *> id: g2src02_no_source_computer
      *> rules: [2002-GR-12.2.4.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:12.2.4.3 GR2 - "When the SOURCE-COMPUTER paragraph is
      *> not specified and the source unit is not contained within a
      *> source unit including a SOURCE-COMPUTER paragraph, the
      *> computer on which the source unit is being compiled is the
      *> source computer."
      *>   cite.py --check "§2002:12.2.4.3 GR2" "the computer on which
      *>   the source unit is being compiled is the source computer"
      *>   -> OK
      *> The paragraph is optional (§2002:12.2.1 prints
      *> [ source-computer-paragraph ]), and GR2 supplies the source
      *> computer when it is absent, so a unit with no paragraph and a
      *> contained unit with none in either compile with the compiling
      *> computer as their source computer and run. The source computer
      *> has no other observable effect in this implementation; what
      *> the case pins is that both units, each in GR2's situation
      *> (G2SCP02 has no paragraph; G2SRC2A has none and its container
      *> has none), are compiled and execute:
      *>   OUTER   (G2SCP02)
      *>   INNER   (G2SRC2A, called from G2SCP02)
      *>   OUTER-END
      *> No debugging line is written: §2002:6.2.7 permits one only
      *> "after the SOURCE-COMPUTER paragraph".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SCP02.
       PROCEDURE DIVISION.
           DISPLAY "OUTER".
           CALL "G2SRC2A".
           DISPLAY "OUTER-END".
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SRC2A.
       PROCEDURE DIVISION.
           DISPLAY "INNER".
           GOBACK.
       END PROGRAM G2SRC2A.
       END PROGRAM G2SCP02.
      *>--- test
      *> id: pb5609-debugging-mode-without-name-at-85
      *> rules: [2002-GR-12.2.4.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5609 - the edition half of
      *> pb5609_debugging_mode_without_name. §1985:VI.4.3.2 prints
      *>   SOURCE-COMPUTER. [ computer-name [ WITH DEBUGGING MODE ] . ]
      *> the clause inside the bracket that holds the REQUIRED name, so the
      *> name-less clause is not a 1985 form; §2002:12.2.4.1 gives the
      *> clause a bracket of its own. Expected: COBOL0900 at 85, the
      *> 2002 relaxation computer-name-optional-2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5609R8.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "NO-NAME".
           STOP RUN.
      *>--- test
      *> id: pb5609_debugging_mode_without_name
      *> rules: [2002-GR-12.2.4.3-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5609. §2002:12.2.4.1 prints two independent brackets,
      *>   SOURCE-COMPUTER. [ computer-name-1 ] [ WITH DEBUGGING MODE ] .
      *> so the clause stands without computer-name-1, and §2002:12.2.4.3
      *> GR3: "When the SOURCE-COMPUTER paragraph is specified, but
      *> computer-name-1 is not specified, the computer upon which the
      *> source unit is being compiled is the source computer".
      *> §2002:12.2.4.3 GR4: "If the DEBUGGING MODE clause is specified in
      *> a source unit, all debugging lines are compiled as if the
      *> debugging indicator was replaced by three spaces", and GR1 makes
      *> the clause "apply to the source unit in which they are explicitly
      *> or implicitly specified and to any source unit contained within
      *> that source unit". The clause and the debugging lines are obsolete
      *> at 2002 (COBOL0903 is a warning and does not fail the case).
      *> DERIVATION. The paragraph compiles; the outer program's debugging
      *> line is source (DEBUG-ON), and so is the contained program's
      *> (NESTED-DEBUG), in statement order:
      *>   NO-NAME, DEBUG-ON, NESTED, NESTED-DEBUG.
      *> Each leg fails if the paragraph is refused (no output), if the
      *> clause is dropped (a debugging line read as a comment loses
      *> DEBUG-ON), or if the contained program does not inherit it
      *> (NESTED-DEBUG missing). Refused at 85, where §1985:VI.4.3.2 nests
      *> the clause inside the name's bracket:
      *> pb5609-debugging-mode-without-name-at-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5609DM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "NO-NAME".
      D    DISPLAY "DEBUG-ON".
           CALL "PB5609NS".
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5609NS.
       PROCEDURE DIVISION.
       NESTED-PARA.
           DISPLAY "NESTED".
      D    DISPLAY "NESTED-DEBUG".
           EXIT PROGRAM.
       END PROGRAM PB5609NS.
       END PROGRAM PB5609DM.
      *>--- test
      *> id: g2dbg01_debugging_mode_lines
      *> rules: [2002-GR-12.2.4.3-4]
      *> accept: [2002]
      *> files: [G2DBG01C.cpy]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:12.2.4.3 GR4 - "If the DEBUGGING MODE clause is
      *> specified in a source unit, all debugging lines are compiled
      *> as if the debugging indicator was replaced by three spaces."
      *> cite.py --check -> OK
      *> §2002:6.1.1 indicator table: D and d are each a fixed
      *> "debugging indicator"; §2002:6.1.2: >>D is "a debugging line
      *> when followed by at least one space character" (cite.py OK).
      *> §2002:6.2.7 - "A debugging line is permitted anywhere in a
      *> compilation unit after the SOURCE-COMPUTER paragraph" (cite.py
      *> OK), so a data description entry may be one.
      *> §2002:7.1.2.3 GR13 - a text-word copied from a debugging line
      *> of library text "appears on a debugging line" (cite.py OK).
      *> DERIVATION OF THE EXPECTED OUTPUT (every debugging line
      *> compiled as ordinary source):
      *>   NORMAL; UPPER D (D); LOWER D (d); FLOAT D (>>D);
      *>   DATA DBG - DBGV is declared on a D line and displayed from
      *>   one;
      *>   SPLIT-DEBUG - the D line continues the DISPLAY of the line
      *>   before (the indicator becomes spaces, so the second operand
      *>   joins the statement);
      *>   CNT 2 - ADD on a normal line and ADD on a D line both
      *>   execute;
      *>   COPY NORMAL, COPY DEBUG - the library's D line is compiled
      *>   too.
      *> EACH LEG CAN FAIL: a debugging line treated as a comment drops
      *> its line (or leaves DBGV undeclared, or prints SPLIT- and CNT
      *> 1); a lower-case d not recognized as an indicator is a syntax
      *> error; a COPY D line not compiled drops COPY DEBUG.
      *> The obsolete-element warnings COBOL0903 do not fail the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DBG01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. G2-COMPUTER WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      D01  DBGV PIC X(8) VALUE "DATA DBG".
       01  CNT  PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           DISPLAY "NORMAL"
      D    DISPLAY "UPPER D"
      d    DISPLAY "LOWER D"
           >>D DISPLAY "FLOAT D"
      D    DISPLAY DBGV
           DISPLAY "SPLIT-"
      D        "DEBUG"
           ADD 1 TO CNT
      D    ADD 1 TO CNT
           DISPLAY "CNT " CNT
           COPY G2DBG01C.
           STOP RUN.
      *>--- test
      *> id: g2002_debugging_lines_are_comments
      *> rules: [2002-GR-12.2.4.3-5]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:12.2.4.3 GR5 - "If the DEBUGGING MODE clause is not
      *> specified in a source unit and the source unit is not contained
      *> within a source unit including a DEBUGGING MODE clause, any
      *> debugging lines are compiled as if they were comment lines."
      *> A debugging line is one with the fixed indicator D or d in the
      *> indicator area (§2002:6.1.1) or the floating indicator >>D
      *> followed by a space (§2002:6.1.2).
      *> G2DBG02 has a SOURCE-COMPUTER paragraph without DEBUGGING MODE;
      *> its contained program G2DBG01I has no configuration section and
      *> its container has no DEBUGGING MODE clause. So every debugging
      *> line below, in both units and in the data and procedure
      *> divisions, is a comment line, and the output is exactly
      *> OUTER-1, INNER-1, OUTER-2 and DBG-COUNT=0.
      *> Each leg can fail: a compiled D, d or >>D procedure line adds a
      *> DISPLAY or a MOVE to DBG-COUNT; the data-division debugging line
      *> would declare a second DBG-COUNT (an ambiguous name, a compile
      *> error); the D line naming NO-SUCH-ITEM is a compile error if it
      *> is compiled rather than treated as a comment line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DBG02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DBG-COUNT PIC 9 VALUE 0.
      D01  DBG-COUNT PIC 9 VALUE 7.
       PROCEDURE DIVISION.
           DISPLAY "OUTER-1".
      D    DISPLAY "UPPER-D".
      d    DISPLAY "LOWER-D".
           >>D DISPLAY "FLOAT-D".
      D    ADD 1 TO DBG-COUNT.
      d    ADD 1 TO DBG-COUNT.
           >>D ADD 1 TO DBG-COUNT.
      D    MOVE 1 TO NO-SUCH-ITEM.
           CALL "G2DBG01I".
           DISPLAY "OUTER-2".
           DISPLAY "DBG-COUNT=" DBG-COUNT.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DBG01I.
       PROCEDURE DIVISION.
           DISPLAY "INNER-1".
      D    DISPLAY "INNER-UPPER-D".
      d    DISPLAY "INNER-LOWER-D".
           >>D DISPLAY "INNER-FLOAT-D".
           GOBACK.
       END PROGRAM G2DBG01I.
       END PROGRAM G2DBG02.
