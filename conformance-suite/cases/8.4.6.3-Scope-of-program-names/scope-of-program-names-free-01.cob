*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1133_recursive_attribute_scope
*> rules: [SR-8.4.6.3-1, GR-11.10.4-4, GR-11.10.4-5, GR-13.5.4-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1133 - THE RECURSIVE ATTRIBUTE, INHERITED BY CONTAINED PROGRAMS THAT OWN WORKING-STORAGE AND
      *>   CONTAIN PROGRAMS, AND WHAT IT DOES AND DOES NOT MAKE VISIBLE.
      *>   11.10.4 GR4: "The RECURSIVE clause specifies that the program and any programs contained within it are
      *>     recursive. The program may be called while it is active and may call itself. If the RECURSIVE clause is
      *>     not specified in a program or implied for a program, the program shall not be called while it is active."
      *>   8.4.6.3 1): a program directly contained in C (here XC in XR) that is not COMMON may be referenced only by
      *>     statements in that containing program or, if it possesses the recursive attribute, in the program itself.
      *>   XC carries no RECURSIVE clause: it inherits the attribute from XR, owns working-storage (static, 13.5.4 GR1,
      *>     one copy across the three activations) and contains XC1, so every shape the refused composition forbade is
      *>     in this one program. 14.9.4.4 GR3 f): a non-recursive program called while it is active raises
      *>     EC-PROGRAM-RECURSIVE-CALL (NR2 calls NR1 back).
      *>   Derived trace: XR calls XC; XC activations 1, 2 and 3 (self-calls, N static: 1 2 3); the third calls XC1;
      *>     XC1 is contained IN XC, so it is neither XC's container nor XC itself - XC is not visible to it (the
      *>     exception path runs). Then NR1 calls NR2, which calls NR1 while NR1 is active: refused.
      *>   Each leg can fail: the program is refused outright, XC's self-call is refused or its N restarts, XC1 reaches
      *>     XC, or NR2's call re-enters NR1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1133S.
       PROCEDURE DIVISION.
           CALL "XR"
           CALL "NR1"
           GOBACK.
       END PROGRAM PB1133S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XR RECURSIVE.
       PROCEDURE DIVISION.
           DISPLAY "XR"
           CALL "XC"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO N
           DISPLAY "XC " N
           IF N < 3
               CALL "XC"
           ELSE
               CALL "XC1"
           END-IF
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XC1.
       PROCEDURE DIVISION.
           CALL "XC"
               ON EXCEPTION DISPLAY "XC1 NO XC"
           END-CALL
           GOBACK.
       END PROGRAM XC1.
       END PROGRAM XC.
       END PROGRAM XR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NR1.
       PROCEDURE DIVISION.
           DISPLAY "NR1"
           CALL "NR2"
           GOBACK.
       END PROGRAM NR1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NR2.
       PROCEDURE DIVISION.
           CALL "NR1"
               ON EXCEPTION DISPLAY "NR2 RECURSIVE CALL REFUSED"
           END-CALL
           GOBACK.
       END PROGRAM NR2.
*>--- test
*> id: w73d2-pb1460-as-nested-own-containee
*> rules: [SR-8.4.6.3-2]
*> portable: unverified
*>---
      *> kb/Work PB1460. ISO 8.4.6.3 2): a COMMON program may be referenced
      *> by the programs its container contains, "except that the program
      *> possessing the common attribute and any programs contained within
      *> it may reference the program-name only if the program possesses
      *> the recursive attribute" (cite.py --check 8.4.6.3 -> OK 2)).
      *> W73N1Q is COMMON and NOT recursive, so from W73N1Q1 - contained in
      *> it - its name is out of scope, and 14.9.4.3 SR15 refuses the
      *> AS NESTED literal (COBOL1676). It used to compile and die at run
      *> time on EC-PROGRAM-NOT-FOUND.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73N1.
       PROCEDURE DIVISION.
           CALL "W73N1Q" AS NESTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73N1Q IS COMMON PROGRAM.
       PROCEDURE DIVISION.
           CALL "W73N1Q1" AS NESTED
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73N1Q1.
       PROCEDURE DIVISION.
           CALL "W73N1Q" AS NESTED
           GOBACK.
       END PROGRAM W73N1Q1.
       END PROGRAM W73N1Q.
       END PROGRAM W73N1.
*>--- test
*> id: w73d2-pb1460-as-nested-self
*> rules: [SR-8.4.6.3-2]
*> portable: unverified
*>---
      *> kb/Work PB1460 - the SELF spelling of the same rule. ISO 8.4.6.3
      *> 2) (cite.py --check 8.4.6.3 -> OK 2)): the program possessing the
      *> common attribute may reference its own name only if it possesses
      *> the recursive attribute. W73N2Q is COMMON and NOT recursive, so
      *> its own CALL "W73N2Q" AS NESTED names no program in scope and
      *> 14.9.4.3 SR15 refuses it (COBOL1676).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73N2.
       PROCEDURE DIVISION.
           CALL "W73N2Q" AS NESTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73N2Q IS COMMON PROGRAM.
       PROCEDURE DIVISION.
           CALL "W73N2Q" AS NESTED
           GOBACK.
       END PROGRAM W73N2Q.
       END PROGRAM W73N2.
*>--- test
*> id: w73d2_pb1460_common_recursive_nested
*> rules: [SR-8.4.6.3-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1460 - the positive half. ISO 8.4.6.3 2) (cite.py
      *> --check 8.4.6.3 -> OK 2)): the COMMON program and the programs
      *> contained within it "may reference the program-name only if the
      *> program possesses the recursive attribute". W73P1R is COMMON AND
      *> RECURSIVE, so its containee W73P1R1 may CALL it AS NESTED
      *> (14.9.4.3 SR15: "a common program as specified in 8.4.6.3"), and
      *> the run-time resolver finds the same program the binder admitted.
      *> Expected: the depth counter D walks 1 -> 2 through the nested
      *> call; both activations then display 2, since D is one GLOBAL item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73P1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9 VALUE 0 GLOBAL.
       PROCEDURE DIVISION.
           CALL "W73P1R" AS NESTED
           DISPLAY "P1 DONE"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73P1R IS COMMON RECURSIVE PROGRAM.
       PROCEDURE DIVISION.
           ADD 1 TO D
           IF D < 2
               CALL "W73P1R1" AS NESTED
           END-IF
           DISPLAY "R AT DEPTH " D
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73P1R1.
       PROCEDURE DIVISION.
           DISPLAY "R1 CALLS R"
           CALL "W73P1R" AS NESTED
           GOBACK.
       END PROGRAM W73P1R1.
       END PROGRAM W73P1R.
       END PROGRAM W73P1.
*>--- test
*> id: pb133_recursive_containee
*> rules: [SR-8.4.6.3-3, GR-11.10.4-4, GR-14.9.4.4-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB133 - ISO 11.10.4 GR4: "The RECURSIVE clause specifies that the program AND ANY
      *> PROGRAMS CONTAINED WITHIN IT are recursive." The R->C->R->C cycle re-enters C while C is active,
      *> which is legal ONLY because C inherits the attribute - the old binder derived it from each unit's
      *> OWN clause and this drew EC-PROGRAM-RECURSIVE-CALL on conforming source. The depth counter lives
      *> in C's OWN working-storage (C is a leaf, so its inherited-recursive WS is the shared STATIC copy,
      *> 13.5.4 GR1 / 14.6.2.3.3 - one last-used copy across activations; R itself declares no WS, the
      *> recursive-container-with-WS composition being a separately staged posture). Derived trace: R
      *> prints R, activates C (#1: DEPTH=1, prints C1), which re-enters R (prints R), which re-enters C
      *> (#2 - the inherited attribute at work: DEPTH=2, prints C2, stops the cycle).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB133R RECURSIVE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "R"
           CALL "PB133C"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB133C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DEPTH PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P.
           ADD 1 TO DEPTH
           DISPLAY "C" DEPTH
           IF DEPTH < 2
               CALL "PB133R"
           END-IF
           GOBACK.
       END PROGRAM PB133C.
       END PROGRAM PB133R.
