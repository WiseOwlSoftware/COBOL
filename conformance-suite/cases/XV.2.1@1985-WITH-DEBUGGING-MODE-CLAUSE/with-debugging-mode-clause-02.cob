      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XV_2_1_3-1
      *> rules: [1985-GR-XV.2.1.3-1]
      *> accept: [85]
      *>---
      *> §1985:XV.2.1.3 GR1 (THE WITH DEBUGGING MODE CLAUSE). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGMODE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-COMPUTER WITH DEBUGGING MODE.
       OBJECT-COMPUTER. ANY-COMPUTER.
       DATA DIVISION.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG-A SECTION.
           USE FOR DEBUGGING ON MAIN-PARA.
       DBG-A-PARA.
           DISPLAY "DEBUG A".
       DBG-B SECTION.
           USE FOR DEBUGGING ON NEXT-PARA.
       DBG-B-PARA.
           DISPLAY "DEBUG B".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           DISPLAY "MAIN".
       NEXT-PARA.
           DISPLAY "NEXT".
           EXIT PROGRAM.
       END PROGRAM DBGMODE.
      *>--- test
      *> id: 1985-GR-XV_2_1_3-2
      *> rules: [1985-GR-XV.2.1.3-2]
      *> accept: [85]
      *>---
      *> §1985:XV.2.1.3 GR2 (THE WITH DEBUGGING MODE CLAUSE). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPX.
       OBJECT-COMPUTER. COMPX.
       DATA DIVISION.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON P1.
       DBG-PARA.
           DISPLAY "DEBUG".
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           DISPLAY "MAIN".
           EXIT PROGRAM.
       END PROGRAM DBGTST.
      *>--- test
      *> id: pb5291_debug_section_is_comment_without_mode_85
      *> rules: [1985-GR-XV.2.1.3-2]
      *> accept: [85]
      *>---
      *> kb/Work PB5291. §1985:XV.2.1.3 GR2: without WITH DEBUGGING
      *>   MODE "any USE FOR DEBUGGING statements and all associated
      *>   debugging sections are compiled as if they were comment
      *>   lines". A comment line may hold any text, so the body of
      *>   DBG below, which is not COBOL syntax (and whose paragraph
      *>   name DBG-P is written again in MAIN), is no more a
      *>   compile error than a comment. The program has no
      *>   WITH DEBUGGING MODE. Expected output: P1 A and the line
      *>   of MAIN's own DBG-P. Fails if the text of the section is
      *>   parsed (COBOL5506) or its paragraph name is declared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5291CM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANYCOMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "A".
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON NO-SUCH-PROC ALL PROCEDURES.
       DBG-P.
           MOVE UNDEFINED-NAME TO DEBUG-NAME
           .  THIS IS NOT COBOL
           GO TO P1.
       DBG-Q.
           DISPLAY DEBUG-CONTENTS.
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           DISPLAY "P1 " X.
       DBG-P.
           DISPLAY "MAIN DBG-P".
           EXIT PROGRAM.
       END PROGRAM PB5291CM.
      *>--- test
      *> id: pb5588_floating_text_in_debugging_comment_85
      *> rules: [1985-GR-XV.2.1.3-2, 1985-GR-VI.4.3.4-5]
      *> accept: [85]
      *>---
      *> kb/Work PB5588. §1985:XV.2.1.3 GR2: without WITH DEBUGGING
      *>   MODE "any USE FOR DEBUGGING statements and all associated
      *>   debugging sections are compiled as if they were comment
      *>   lines"; §1985:VI.4.3.4 GR5: "any debugging lines are
      *>   compiled as if they were comment lines". A comment line
      *>   may hold any characters of the computer's character set
      *>   (§1985:III, Comment Line), so the two characters that
      *>   COBOL-2002 made a floating comment indicator are no more
      *>   an error in the debugging section DBG-SEC below, or on
      *>   the debugging line in MAIN-PARA, than in a comment line.
      *>   COBOL-85 has no floating comment indicator, so the same
      *>   characters in program text would be refused. The program
      *>   has no WITH DEBUGGING MODE. Expected output: MAIN alone
      *>   (the debugging line is not compiled, so it displays
      *>   nothing). Fails if either line draws COBOL0900.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5588FC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANYCOMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG-SEC SECTION.
           USE FOR DEBUGGING ON MAIN-PARA.
       DBG-PARA.
           MOVE 1 TO W *> a 2002 floating comment
           .
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           DISPLAY "MAIN".
      D    DISPLAY "DEBUG LINE" *> a 2002 floating comment
           EXIT PROGRAM.
       END PROGRAM PB5588FC.
