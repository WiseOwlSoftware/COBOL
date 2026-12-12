      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XV_3_2_4-4
      *> rules: [1985-GR-XV.3.2.4-4]
      *> accept: [85]
      *>---
      *> §1985:XV.3.2.4 GR4 (THE USE FOR DEBUGGING STATEMENT). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the confirmation pass
      *> (the redraft of a WEAK or WRONG record, whose filed defect was
      *> fixed; re-run to MATCH with its expectation unchanged,
      *> witnesses-85g) by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGALL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X WITH DEBUGGING MODE.
       OBJECT-COMPUTER. X.
       DATA DIVISION.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON ALL PROCEDURES.
       DBG-PARA.
           IF DEBUG-NAME = "P2" DISPLAY "DEBUG P2".
           IF DEBUG-NAME = "P3" DISPLAY "DEBUG P3".
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           PERFORM P2.
           DISPLAY "BEFORE ALTER".
           ALTER P3 TO PROCEED TO P5.
           DISPLAY "AFTER ALTER".
           GO TO P3.
       P2.
           DISPLAY "IN P2".
       P3.
           GO TO P4.
       P4.
           DISPLAY "IN P4".
           EXIT PROGRAM.
       P5.
           DISPLAY "IN P5".
           EXIT PROGRAM.
       END PROGRAM DBGALL.
      *>--- test
      *> id: pb5568_debug_all_procedures_empty_section_85
      *> rules: [1985-GR-XV.3.2.4-4]
      *> accept: [85]
      *>---
      *> kb/Work PB5568. §1985:XV.3.2.4 GR4: "The ALL PROCEDURES
      *> phrase causes the effects described in general rule 3 to
      *> occur for every procedure-name in the program, except those
      *> appearing within a debugging section." The middle section S2
      *> holds no paragraph (§1985:IV.6.4.1.2: "zero, one, or more
      *> successive paragraphs") and is a procedure-name, so the
      *> debugging section runs for the PERFORM of it (GR20, 'PERFORM
      *> LOOP') and for the fall-through into it (GR22, 'FALL THROUGH')
      *> like every other procedure.
      *> Expected output, in order: S0 and P0 at the start of the
      *> program, P0, S2 for the PERFORM, AFTER, then S2, S3 and P3 for
      *> the fall-through, P3. Why it can fail: an empty section was no
      *> pc, so ALL PROCEDURES skipped it (the two DS S2 lines are
      *> absent from the pre-fix output).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5568ALL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DS SECTION.
           USE FOR DEBUGGING ON ALL PROCEDURES.
       DS-1.
           DISPLAY "DS " DEBUG-NAME(1:2) " " DEBUG-CONTENTS(1:5).
       END DECLARATIVES.
       S0 SECTION.
       P0.
           DISPLAY "P0".
           PERFORM S2.
           DISPLAY "AFTER".
       S2 SECTION.
       S3 SECTION.
       P3.
           DISPLAY "P3".
           EXIT PROGRAM.
       END PROGRAM PB5568ALL.
      *>--- test
      *> id: 1985-GR-XV_3_2_4-5
      *> rules: [1985-GR-XV.3.2.4-5, 1985-GR-XV.1.1-p1]
      *> accept: [85]
      *>---
      *> §1985:XV.3.2.4 GR5 (THE USE FOR DEBUGGING STATEMENT). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANYCOMP WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC 9 VALUE 0.
       01  W-B PIC 9 VALUE 0.
       01  W-A-E PIC X.
       01  W-B-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON ALL REFERENCES OF W-A.
       DBG-1.
           MOVE W-A TO W-A-E
           DISPLAY "DEBUG " W-A-E.
       DBG-P SECTION.
           USE FOR DEBUGGING ON P3.
       DBG-2.
           DISPLAY "DEBUG P3".
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           MOVE 5 TO W-A.
           DISPLAY "AFTER SET".
           MOVE W-A TO W-B.
           MOVE W-B TO W-B-E
           DISPLAY "AFTER USE " W-B-E.
           MOVE 2 TO W-A.
           DISPLAY "BEFORE GO TO".
           GO TO P2 P3 DEPENDING ON W-A.
       P2.
           DISPLAY "IN P2".
           EXIT PROGRAM.
       P3.
           DISPLAY "IN P3".
           EXIT PROGRAM.
       END PROGRAM DBGTST.
      *>--- test
      *> id: pb5296-debug-implicit-reference-and-skipped-store
      *> rules: [1985-GR-XV.3.2.4-5, 1985-GR-XV.3.2.4-6]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6842: NOT PORTABLE. The debugging lines run only where the object time switch is on, which "cannot be
      *> addressed in the program; it is controlled outside the COBOL environment" (§1985:XV.1.3.4), and the test
      *> DISPLAYs a numeric item as it is ("Any conversion of data required between literal-1 or the data item referenced
      *> by identifier-1 and the device is defined by the implementor" (§2023:14.9.11.4 GR1)).
      *>
      *> kb/Work PB5296. §1985:XV.3.2.4 GR5: ALL REFERENCES OF runs the
      *> section "for every statement that explicitly references
      *> identifier-1", and an explicit reference is one where "the name
      *> of the referenced item is written in a Procedure Division
      *> statement" (§1985:IV.4.4.1): SET W-SIX TO TRUE writes only the
      *> condition-name, so D1 does not run for it, and DISPLAY W-X, which
      *> writes W-X, does. GR6: the section for the item alone runs after
      *> a statement that "explicitly references and causes the content
      *> of the data item ... to be changed": the ADD whose ON SIZE ERROR
      *> path left W-Y unchanged (§1985:VI.6.4.2) causes nothing, and the
      *> ADD that stored runs D2 once.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5296.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANYCOMP WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-X PIC 9 VALUE 5.
           88  W-SIX VALUE 6.
       01  W-Y PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON ALL REFERENCES OF W-X.
       D1P.
           DISPLAY "D1 " DEBUG-NAME (1:3) " " DEBUG-CONTENTS (1:1).
       D2 SECTION.
           USE FOR DEBUGGING ON W-Y.
       D2P.
           DISPLAY "D2 " DEBUG-NAME (1:3) " " DEBUG-CONTENTS (1:1).
       END DECLARATIVES.
       M SECTION.
       M1.
           SET W-SIX TO TRUE.
           DISPLAY "SET DONE".
           DISPLAY W-X.
           ADD 9 TO W-Y ON SIZE ERROR DISPLAY "SIZE ERROR".
           ADD 1 TO W-Y.
           EXIT PROGRAM.
       END PROGRAM PB5296.
