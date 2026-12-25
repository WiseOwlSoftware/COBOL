      *>--- conformance-case
      *> id: w85_pb7024_debugging_forms_switch_free
      *> rules: [1985-SR-XV.3.2.3-1, 1985-SR-XV.3.2.3-3,
      *>    1985-SR-XV.3.2.3-4, 1985-SR-XV.3.2.3-5,
      *>    1985-SR-XV.3.2.3-6, 1985-SR-XV.3.2.3-10,
      *>    1985-SR-XV.3.2.3-11, 1985-SR-XV.3.2.3-2,
      *>    1985-GR-XV.1.1-p1, 1985-GR-XV.1.1-p2, 1985-GR-XV.1.1-p3,
      *>    1985-GR-XV.1.2-p1, 1985-GR-XV.1.3.2-p1,
      *>    1985-GR-IV.4.2.2.1.3.3.1-1, 1985-FMT-XV.3.2.2,
      *>    1985-SR-IV.4.3.8.2.3-4, 1985-SR-XV.3.2.3-8]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> 85-only portable witness (kb/Work PB7024): the legal forms of
      *> the USE FOR DEBUGGING syntax rules are accepted, with
      *> procedure-name, identifier and file-name operands.
      *>   SR1 "Debugging section(s), if specified, must appear
      *>     together immediately after the DECLARATIVES header":
      *>     DBG1 and DBG2 are the first sections after it.
      *>   SR3 "Statements appearing outside of the set of debugging
      *>     sections must not reference procedure-names defined
      *>     within the set of debugging sections": MAIN names none
      *>     of D1-BODY, D2-BODY.
      *>   SR4 "statements appearing within a given debugging
      *>     section may reference procedure-names defined within a
      *>     different USE procedure only with a PERFORM statement":
      *>     DBG2 does PERFORM D1-BODY, of DBG1.
      *>   SR5 "Procedure-names defined within debugging sections
      *>     must not appear within USE FOR DEBUGGING statements":
      *>     the statements name PAA, PBB, TBL and FIL only.
      *>   SR6 "may appear in only one USE FOR DEBUGGING statement and
      *>     may appear only once in that statement": each name is
      *>     in one statement, once.
      *>   SR10 "identifier-1 must be specified without the
      *>     subscripting normally required": TBL, an item with an
      *>     OCCURS clause, is named unsubscripted.
      *>   SR11 "References to the special register DEBUG-ITEM are
      *>     restricted to references from within a debugging
      *>     section": DEBUG-NAME and DEBUG-SUB-1 are read only there.
      *>   SR2 "Except in the USE FOR DEBUGGING statement itself,
      *>     there must be no reference to any non-declarative
      *>     procedure within the debugging section": DBG1 and DBG2
      *>     name PAA and PBB only in their USE statements, and
      *>     D2-BODY performs the declarative D1-BODY.
      *>   GR XV.1.1 p1 to p3: "The Debug module provides a means by
      *>     which the user can describe his debugging algorithm",
      *>     "The decisions of what to monitor and what information
      *>     to display on the output device are explicitly in the
      *>     domain of the user" and "The Debug module is an obsolete
      *>     element in Standard COBOL": the program is a user's
      *>     debugging algorithm of sections that name procedures,
      *>     an identifier and a file, and it is accepted at 85.
      *>   GR XV.1.2 p1 "Debug level 1 provides a basic debugging
      *>     capability including the ability to specify selective
      *>     procedure monitoring": USE FOR DEBUGGING ON PAA PBB.
      *>   GR XV.1.3.2 p1 "The names of the subordinate data items in
      *>     DEBUG-ITEM are also reserved words" (and the same for
      *>     the register itself): DEBUG-ITEM, DEBUG-LINE, DEBUG-NAME,
      *>     DEBUG-SUB-1 and DEBUG-CONTENTS are read in the sections
      *>     and declared nowhere in the program.
      *>   FMT XV.3.2.2: the operands identifier-1 (TBL), file-name-1
      *>     (DBG2) and procedure-name-1 (DBG1) are written. The
      *>     operand cd-name-1 is in
      *>     w85_pb7175_debugging_cd_name_switch_free, ALL REFERENCES
      *>     OF in w85_pb7024_debug_level2_forms and ALL PROCEDURES in
      *>     w85_pb7024_debugging_all_procedures_switch_free (SR8:
      *>     it cannot share a program with procedure-name-1).
      *> Whether the debugging sections run is the object time
      *> switch's, which "cannot be addressed in the program; it is
      *> controlled outside the COBOL environment" (§1985:XV.1.3.4).
      *> So the sections write only SEEN and SUB-E, which nothing
      *> shows, and the lines below are the same with the switch on
      *> or off: the syntax rules are kept at compile time either way.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7024E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FIL ASSIGN TO "P7024DF1".
       DATA DIVISION.
       FILE SECTION.
       FD  FIL.
       01  FIL-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  SEEN  PIC X(30) VALUE SPACES.
       01  SEEN-LINE PIC X(6) VALUE SPACES.
       01  SEEN-ITEM PIC X(200) VALUE SPACES.
       01  SEEN-CONT PIC X(200) VALUE SPACES.
       01  SUB-E PIC +9999 VALUE ZERO.
       01  TBL-GROUP.
           05 TBL PIC 9 OCCURS 3 TIMES VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG1 SECTION.
           USE FOR DEBUGGING ON PAA PBB TBL.
       D1-BODY.
           MOVE DEBUG-NAME TO SEEN.
           MOVE DEBUG-LINE TO SEEN-LINE.
           MOVE DEBUG-ITEM TO SEEN-ITEM.
           MOVE DEBUG-CONTENTS TO SEEN-CONT.
           IF DEBUG-NAME(1:3) = "TBL"
               MOVE DEBUG-SUB-1 TO SUB-E.
       DBG2 SECTION.
           USE FOR DEBUGGING ON FIL.
       D2-BODY.
           PERFORM D1-BODY.
       END DECLARATIVES.
       MAIN SECTION.
       PAA.
           DISPLAY "PAA".
       PBB.
           DISPLAY "PBB".
           MOVE 5 TO TBL(2).
           OPEN OUTPUT FIL.
           CLOSE FIL.
           DISPLAY "DONE".
           STOP RUN.
