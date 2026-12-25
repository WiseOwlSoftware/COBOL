      *>--- conformance-case
      *> id: 1985-GR-VI_4_4_4-8-merge-85
      *> rules: [1985-GR-VI.4.4.4-8, 1985-GR-VI.4.5.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.4.4 GR8: "The program collating sequence established
      *> in the OBJECT-COMPUTER paragraph is applied to any nonnumeric
      *> merge or sort keys unless the COLLATING SEQUENCE phrase is
      *> specified in the respective SORT or MERGE statement."
      *> The program collating sequence is C, B, A. The input files are
      *> in that order: F1 holds C and A, F2 holds B. The MERGE
      *> statement without the phrase gives C B A. The second MERGE has
      *> the phrase, for the sequence A, B, C, and its input files are
      *> in that order: F3 holds A and C, F4 holds B; it gives A B C.
      *> A compiler that merges by another sequence takes B before C in
      *> the first MERGE, or C before B in the second.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8MERGE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS CBA-ORDER.
       SPECIAL-NAMES.
           ALPHABET CBA-ORDER IS "C" "B" "A"
           ALPHABET ABC-ORDER IS "A" "B" "C".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MF ASSIGN TO "p8mergem.dat".
           SELECT F1 ASSIGN TO "p8merge1.dat".
           SELECT F2 ASSIGN TO "p8merge2.dat".
           SELECT F3 ASSIGN TO "p8merge3.dat".
           SELECT F4 ASSIGN TO "p8merge4.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  MF.
       01  MF-R.
           05  MK PIC X.
       FD  F1.
       01  R1 PIC X.
       FD  F2.
       01  R2 PIC X.
       FD  F3.
       01  R3 PIC X.
       FD  F4.
       01  R4 PIC X.
       WORKING-STORAGE SECTION.
       01  AT-THE-END PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2 F3 F4.
           MOVE "C" TO R1.
           WRITE R1.
           MOVE "A" TO R1.
           WRITE R1.
           MOVE "B" TO R2.
           WRITE R2.
           MOVE "A" TO R3.
           WRITE R3.
           MOVE "C" TO R3.
           WRITE R3.
           MOVE "B" TO R4.
           WRITE R4.
           CLOSE F1 F2 F3 F4.
           DISPLAY "PROGRAM SEQUENCE".
           MERGE MF ON ASCENDING KEY MK
               USING F1 F2
               OUTPUT PROCEDURE IS SHOW-SEC.
           DISPLAY "SEQUENCE OF THE STATEMENT".
           MERGE MF ON ASCENDING KEY MK
               COLLATING SEQUENCE IS ABC-ORDER
               USING F3 F4
               OUTPUT PROCEDURE IS SHOW-SEC.
           STOP RUN.
       SHOW-SEC SECTION.
       SHOW-1.
           MOVE "N" TO AT-THE-END.
           PERFORM SHOW-2 UNTIL AT-THE-END = "Y".
           GO TO SHOW-EXIT.
       SHOW-2.
           RETURN MF AT END MOVE "Y" TO AT-THE-END.
           IF AT-THE-END = "N" DISPLAY MK.
       SHOW-EXIT.
           EXIT.
