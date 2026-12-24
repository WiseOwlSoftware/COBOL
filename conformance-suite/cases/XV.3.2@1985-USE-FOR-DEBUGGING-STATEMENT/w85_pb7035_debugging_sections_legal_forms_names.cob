      *>--- conformance-case
      *> id: w85_pb7035_debugging_sections_legal_forms_names
      *> rules: [1985-SR-XV.3.2.3-1, 1985-SR-XV.3.2.3-3,
      *>    1985-SR-XV.3.2.3-4, 1985-SR-XV.3.2.3-5,
      *>    1985-SR-XV.3.2.3-6, 1985-SR-XV.3.2.3-10,
      *>    1985-SR-XV.3.2.3-11]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6842: NOT PORTABLE. Every expected line past the main
      *> path is printed by a debugging section, and the debugging
      *> sections run only where the object time switch is on, which
      *> "cannot be addressed in the program; it is controlled outside
      *> the COBOL environment" (§1985:XV.1.3.4): with the switch off a
      *> conforming implementation shows none of them.
      *>
      *> 85-only witness (kb/Work PB7035): the legal forms of the
      *> USE FOR DEBUGGING syntax rules, run with the procedure-name,
      *> identifier and file-name phrases.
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
      *> Expected, from §1985:XV.3.2.4: GR3a runs DBG1 immediately
      *> before PAA and before PBB (DEBUG-NAME holds the procedure's
      *> name, GR13); GR6c runs it after MOVE 5 TO TBL(2) with the
      *> name TBL, without the subscript (GR13), and the occurrence
      *> number +0002 in DEBUG-SUB-1 (GR14); GR2a runs DBG2 after the
      *> OPEN and after the CLOSE of FIL, each time PERFORMing D1-BODY,
      *> which shows the same DEBUG-ITEM, named FIL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7035D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FIL ASSIGN TO "P7035DF1".
       DATA DIVISION.
       FILE SECTION.
       FD  FIL.
       01  FIL-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  SUB-E PIC +9999.
       01  TBL-GROUP.
           05 TBL PIC 9 OCCURS 3 TIMES VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG1 SECTION.
           USE FOR DEBUGGING ON PAA PBB TBL.
       D1-BODY.
           DISPLAY "D1 " DEBUG-NAME(1:3).
           IF DEBUG-NAME(1:3) = "TBL"
               MOVE DEBUG-SUB-1 TO SUB-E
               DISPLAY "SUB " SUB-E.
       DBG2 SECTION.
           USE FOR DEBUGGING ON FIL.
       D2-BODY.
           DISPLAY "D2 " DEBUG-NAME(1:3).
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
           STOP RUN.
