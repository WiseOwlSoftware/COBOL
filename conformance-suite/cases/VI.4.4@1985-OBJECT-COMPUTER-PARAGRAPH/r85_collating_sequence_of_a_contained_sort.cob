      *>--- conformance-case
      *> id: r85_collating_sequence_of_a_contained_sort
      *> rules: [1985-GR-VI.4.4.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.4.4 GR2: "All clauses of the OBJECT-COMPUTER
      *> paragraph apply to the program in which they are explicitly or
      *> implicitly specified and to any program contained within that
      *> program."
      *> The contained program sorts and names no collating sequence,
      *> neither in its SORT statement nor in a paragraph of its own,
      *> so the ascending order is that of REV, the program collating
      *> sequence of the program that contains it: Z, A, 9, 3. ASCII
      *> would give 3, 9, A, Z and EBCDIC A, Z, 3, 9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85CT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "Z" "T" "M" "B" "A" "9" "3" "0".
       PROCEDURE DIVISION.
       M.
           CALL "OWN85CT1".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85CT1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "own85ct".
       DATA DIVISION.
       FILE SECTION.
       SD  S.
       01  SR PIC X.
       WORKING-STORAGE SECTION.
       01  E PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       M SECTION.
       M1.
           SORT S ON ASCENDING KEY SR
               INPUT PROCEDURE IS P-IN
               OUTPUT PROCEDURE IS P-OUT.
       M2.
           EXIT PROGRAM.
       P-IN SECTION.
       P1.
           MOVE "3" TO SR. RELEASE SR.
           MOVE "A" TO SR. RELEASE SR.
           MOVE "Z" TO SR. RELEASE SR.
           MOVE "9" TO SR. RELEASE SR.
       P-OUT SECTION.
       P2.
           PERFORM P3 UNTIL E = 1.
           GO TO P4.
       P3.
           RETURN S AT END MOVE 1 TO E
               NOT AT END DISPLAY SR
           END-RETURN.
       P4.
           EXIT.
       END PROGRAM OWN85CT1.
       END PROGRAM OWN85CT.
