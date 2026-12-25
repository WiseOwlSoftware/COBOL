      *>--- conformance-case
      *> id: 1985-GR-VI_4_5_4-4-through-ascending-85
      *> rules: [1985-GR-VI.4.5.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.4 GR4d5: "the contiguous characters in the native
      *> character set, beginning with the character specified by
      *> literal-1 and ending with the character specified by literal-2,
      *> are each assigned a successive ascending collating position".
      *> GR4d3: the characters that are not specified "assume a
      *> position, in the collating sequence being specified, greater
      *> than any of the explicitly specified characters. The relative
      *> order within the set of these unspecified characters is
      *> unchanged from the native collating sequence." In THRUASC2 the
      *> sequence is B, C, D, A and then the others. THRUASC1 has the
      *> native sequence: it tells how P, 0 and the space compare there,
      *> and THRUASC2 finds the same relations. Fails if B THRU D takes
      *> one position or a descending order, if A keeps its place before
      *> B, or if the other characters stand first or in another order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. THRUASC1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C-P PIC X VALUE "P".
       01  C-0 PIC X VALUE "0".
       01  C-S PIC X VALUE SPACE.
       01  REL.
           02  REL-1 PIC X VALUE "G".
           02  REL-2 PIC X VALUE "G".
           02  REL-3 PIC X VALUE "G".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF C-P < C-0 MOVE "L" TO REL-1.
           IF C-0 < C-S MOVE "L" TO REL-2.
           IF C-P < C-S MOVE "L" TO REL-3.
           CALL "THRUASC2" USING REL.
           STOP RUN.
       END PROGRAM THRUASC1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. THRUASC2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "B" THRU "D" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C-A PIC X VALUE "A".
       01  C-B PIC X VALUE "B".
       01  C-C PIC X VALUE "C".
       01  C-D PIC X VALUE "D".
       01  C-P PIC X VALUE "P".
       01  C-0 PIC X VALUE "0".
       01  C-S PIC X VALUE SPACE.
       01  OWN.
           02  OWN-1 PIC X VALUE "G".
           02  OWN-2 PIC X VALUE "G".
           02  OWN-3 PIC X VALUE "G".
       LINKAGE SECTION.
       01  REL PIC X(3).
       PROCEDURE DIVISION USING REL.
       MAIN-PARA.
           IF C-B < C-C DISPLAY "B BEFORE C"
               ELSE DISPLAY "B NOT BEFORE C".
           IF C-C < C-D DISPLAY "C BEFORE D"
               ELSE DISPLAY "C NOT BEFORE D".
           IF C-D < C-A DISPLAY "D BEFORE A"
               ELSE DISPLAY "D NOT BEFORE A".
           IF C-A < C-P AND C-A < C-0 AND C-A < C-S
               DISPLAY "A BEFORE THE OTHERS"
               ELSE DISPLAY "A NOT BEFORE THE OTHERS".
           IF C-P < C-0 MOVE "L" TO OWN-1.
           IF C-0 < C-S MOVE "L" TO OWN-2.
           IF C-P < C-S MOVE "L" TO OWN-3.
           IF OWN = REL DISPLAY "THE OTHERS IN NATIVE ORDER"
               ELSE DISPLAY "THE OTHERS IN ANOTHER ORDER".
           EXIT PROGRAM.
       END PROGRAM THRUASC2.
