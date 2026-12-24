      *>--- conformance-case
      *> id: w85_pb7035_debugging_all_procedures_legal_forms
      *> rules: [1985-SR-XV.3.2.3-7, 1985-SR-XV.3.2.3-8,
      *>    1985-SR-XV.3.2.3-12]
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
      *> 85-only witness (kb/Work PB7035): the legal forms of the ALL
      *> PROCEDURES and identifier phrases of USE FOR DEBUGGING.
      *>   SR7 "The ALL PROCEDURES phrase can appear only once in a
      *>     program": DBG1 names it, no other statement does.
      *>   SR8 "When the ALL PROCEDURES phrase is specified,
      *>     procedure-name-1 must not be specified in any USE FOR
      *>     DEBUGGING statement": the only other statement, DBG2,
      *>     names the identifier EL (ALL REFERENCES OF EL).
      *>   SR12 "Identifier-1 must not be reference modified": EL is
      *>     named whole.
      *> Expected, from §1985:XV.3.2.4: GR4 runs DBG1 before every
      *> procedure of the program but the debugging sections, so for
      *> P1 it displays D1 P1 (the test of DEBUG-NAME hides the
      *> section MAIN's own entry, GR13); GR5d runs DBG2 immediately
      *> after the execution of each other statement that explicitly
      *> references EL: after MOVE 7 TO EL(1) it shows D2 EL +0001
      *> (the subscript, GR14), and again after MOVE EL(1) TO OUT-E,
      *> before the DISPLAY of OUT-E writes 7 edited as  7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7035P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SUB-E PIC +9999.
       01  OUT-E PIC Z9.
       01  TB.
           05 EL PIC 9 OCCURS 2 TIMES VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG1 SECTION.
           USE FOR DEBUGGING ON ALL PROCEDURES.
       D1-BODY.
           IF DEBUG-NAME = "P1" DISPLAY "D1 P1".
       DBG2 SECTION.
           USE FOR DEBUGGING ON ALL REFERENCES OF EL.
       D2-BODY.
           MOVE DEBUG-SUB-1 TO SUB-E.
           DISPLAY "D2 " DEBUG-NAME(1:2) " " SUB-E.
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           MOVE 7 TO EL(1).
           MOVE EL(1) TO OUT-E.
           DISPLAY OUT-E.
           STOP RUN.
