      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XVI_2_2_2
      *> rules: [1985-FMT-XVI.2.2.2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:XVI.2.2.2 (THE OBJECT-COMPUTER PARAGRAPH). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJSEG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. TEST-MACHINE.
       OBJECT-COMPUTER. TEST-MACHINE
           MEMORY SIZE 8192 CHARACTERS
           PROGRAM COLLATING SEQUENCE IS REV-SEQ
           SEGMENT-LIMIT IS 10.
       SPECIAL-NAMES.
           ALPHABET REV-SEQ IS "Z" THRU "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC X VALUE "A".
       01  WS-B PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION 5.
       MAIN-PARA.
           IF WS-A > WS-B
               DISPLAY "A AFTER B"
           ELSE
               DISPLAY "A BEFORE B".
           PERFORM OVL-PARA.
           DISPLAY "BACK IN 5".
           EXIT PROGRAM.
       OVL-SEC SECTION 20.
       OVL-PARA.
           DISPLAY "OVERLAYABLE 20".
       END PROGRAM OBJSEG.
      *>--- test
      *> id: pb5298_collating_then_segment_limit_is
      *> rules: [1985-FMT-XVI.2.2.2, 1985-FMT-XVI.2.3.2]
      *> accept: [85]
      *> portable: unverified
      *>---
      * The twin of pb5298_collating_then_segment_limit with the
      * optional IS written: SEQUENCE IS A SEGMENT-LIMIT IS 5 (X3.23-
      * 1985 XVI 2.2.2, XVI 2.3.2; kb/Work PB5298). Under the alphabet
      * A ("Z" "Y" "X" first) "Z" < "A" is true, so the program shows
      * ALPHABET; it fails if it is refused or the sequence is lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5298B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. GENERIC.
       OBJECT-COMPUTER. GENERIC PROGRAM COLLATING SEQUENCE IS A
           SEGMENT-LIMIT IS 5.
       SPECIAL-NAMES. ALPHABET A IS "Z" "Y" "X".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P PIC X VALUE "Z".
       01 Q PIC X VALUE "A".
       PROCEDURE DIVISION.
       P1.
           IF P < Q DISPLAY "ALPHABET" ELSE DISPLAY "NATIVE".
           EXIT PROGRAM.
       END PROGRAM PB5298B.
      *>--- test
      *> id: pb5298_collating_then_segment_limit
      *> rules: [1985-FMT-XVI.2.2.2, 1985-FMT-XVI.2.3.2, 1985-GR-XVI.2.2.4-3]
      *> accept: [85]
      *> portable: unverified
      *>---
      * X3.23-1985 XVI 2.2.2 prints [ PROGRAM COLLATING SEQUENCE IS
      * alphabet-name-1 ] [ SEGMENT-LIMIT IS segment-number ] in that
      * order, and XVI 2.3.2 makes IS optional. ISO 2002's optional
      * alphabet-name-2 slot took the word SEGMENT-LIMIT, and the
      * integer was left over (kb/Work PB5298). The clause here
      * follows the collating clause with no IS, on lines of its own.
      * The leg fails if the program is refused, or if REV-SEQ is not
      * the program collating sequence: under it "Z" < "A" is true
      * (XVI 2.2.4 GR3 sends the comparison through the alphabet).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5298A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. GENERIC
           PROGRAM COLLATING SEQUENCE IS REV-SEQ
           SEGMENT-LIMIT
           49.
       SPECIAL-NAMES.
           ALPHABET REV-SEQ IS "Z" THRU "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X VALUE "A".
       01 Z PIC X VALUE "Z".
       PROCEDURE DIVISION.
       P1.
           IF Z < A DISPLAY "REVERSED" ELSE DISPLAY "NATIVE".
           EXIT PROGRAM.
       END PROGRAM PB5298A.
      *>--- test
      *> id: g85_f06_03
      *> rules: [1985-GR-XVI.2.2.4-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:XVI.2.2.4 GR1 - the Segmentation module's
      *>   OBJECT-COMPUTER paragraph (with its SEGMENT-LIMIT clause)
      *>   is written once, in the container G85F0603; all its
      *>   clauses apply to the contained program G85F0603I, which
      *>   has no OBJECT-COMPUTER paragraph of its own and whose
      *>   procedure division is segmented (sections 05, 20 and 60).
      *> The PROGRAM COLLATING SEQUENCE clause is the observable one
      *> (§1985:VI.4.4.4 GR5): REV puts "Z" before "B" before "A", so
      *> each comparison in the contained program answers YES only if
      *> the container's sequence reached it; native order answers NO.
      *> SEGMENT-LIMIT IS 10 makes section 20 an overlayable fixed
      *> segment, which keeps the logical properties of a fixed one
      *> (§1985:XVI.2.3.1; §1985:XVI.3.3.1): the GO TO altered in
      *> section 05 stays
      *> altered after the independent section 60 runs, so the
      *> contained program reaches S20-ALTERED, not S20-ORIGINAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0603.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. XX.
       OBJECT-COMPUTER. XX
           PROGRAM COLLATING SEQUENCE IS REV
           SEGMENT-LIMIT IS 10.
       SPECIAL-NAMES.
           ALPHABET REV IS "Z" "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC X VALUE "A".
       01  WS-B PIC X VALUE "B".
       PROCEDURE DIVISION.
       P-MAIN.
           IF WS-A > WS-B
               DISPLAY "OUTER A>B YES"
           ELSE
               DISPLAY "OUTER A>B NO".
           CALL "G85F0603I".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0603I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-IA PIC X VALUE "A".
       01  WS-IB PIC X VALUE "B".
       01  WS-IZ PIC X VALUE "Z".
       PROCEDURE DIVISION.
       S05 SECTION 05.
       S05-P.
           ALTER S20-SWITCH TO PROCEED TO S20-ALTERED.
           PERFORM S60.
           GO TO S20-START.
       S20 SECTION 20.
       S20-START.
           IF WS-IA > WS-IB
               DISPLAY "INNER A>B YES"
           ELSE
               DISPLAY "INNER A>B NO".
       S20-SWITCH.
           GO TO S20-ORIGINAL.
       S20-ORIGINAL.
           DISPLAY "S20-ORIGINAL".
           GO TO S20-EXIT.
       S20-ALTERED.
           DISPLAY "S20-ALTERED".
       S20-EXIT.
           EXIT PROGRAM.
       S60 SECTION 60.
       S60-P.
           IF WS-IZ < WS-IA
               DISPLAY "INNER Z<A YES"
           ELSE
               DISPLAY "INNER Z<A NO".
       END PROGRAM G85F0603I.
       END PROGRAM G85F0603.
      *>--- test
      *> id: 1985-GR-XVI_2_2_4-2
      *> rules: [1985-GR-XVI.2.2.4-2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:XVI.2.2.4 GR2 (THE OBJECT-COMPUTER PARAGRAPH). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. GENERIC.
       OBJECT-COMPUTER. GENERIC
           PROGRAM COLLATING SEQUENCE IS REV-SEQ
           SEGMENT-LIMIT IS 49.
       SPECIAL-NAMES.
           ALPHABET REV-SEQ IS "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC X VALUE "A".
       01  WS-B PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION 10.
       BEGIN-PARA.
           IF WS-B < WS-A
               DISPLAY "PROGRAM SEQUENCE"
           ELSE
               DISPLAY "NATIVE SEQUENCE".
           EXIT PROGRAM.
       END PROGRAM SEGOC.
      *>--- test
      *> id: 1985-GR-XVI_2_2_4-3
      *> rules: [1985-GR-XVI.2.2.4-3]
      *> accept: [85]
      *>---
      *> §1985:XVI.2.2.4 GR3 (THE OBJECT-COMPUTER PARAGRAPH). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGLIM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMP1.
       OBJECT-COMPUTER. COMP1
           SEGMENT-LIMIT IS 20.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION 10.
       P1.
           DISPLAY "FIXED".
           PERFORM P2.
           DISPLAY "DONE".
           EXIT PROGRAM.
       OVL-SEC SECTION 30.
       P2.
           DISPLAY "OVERLAYABLE".
       END PROGRAM SEGLIM.
      *>--- test
      *> id: 1985-SR-XVI_2_2_3-1
      *> rules: [1985-SR-XVI.2.2.3-1]
      *> portable: unverified
      *>---
      *> §1985:XVI.2.2.3 SR1 (THE OBJECT-COMPUTER PARAGRAPH). A refusal:
      *> the rule forbids line 5 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL0900 there; a compiler that accepts
      *> it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. "COMPUTER-X" SEGMENT-LIMIT IS 10.
       PROCEDURE DIVISION.
       MAIN SECTION.
       P1.
           DISPLAY "OK".
           STOP RUN.
