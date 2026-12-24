      *>--- conformance-case
      *> id: pb7770_io_control_two_groups_2023
      *> rules: [FMT-12.4.6.2]
      *> accept: {from: 2023}
      *> constructs: [apply-commit-clause-2023]
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7770 - the spellings two independent groups give.
      *> §2023:12.4.6.2 prints "I-O-CONTROL . [ [ apply-commit-clause]
      *> . ] [ [ { same-clause }... ]. ]" and "The apply-commit and same
      *> clauses may be specified in any order" (page rendered). Each
      *> group is omitted, or its period alone, or its clauses and its
      *> period (§2023:5.2.6.2), and either may come first:
      *>   G1  both groups as their period alone      (. . .)
      *>   G2  a lone period, then the SAME sentence
      *>   G3  the APPLY COMMIT sentence, a lone period
      *>   G4  a lone period, the APPLY COMMIT sentence
      *>   G5  both sentences, SAME first
      *> Expected: the group compiles and each program displays its
      *> line. Why it can fail: a period of an empty group refused, or
      *> counted against the other group's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7770GM.
       PROCEDURE DIVISION.
       P.
           CALL "PB7770G1".
           CALL "PB7770G2".
           CALL "PB7770G3".
           CALL "PB7770G4".
           CALL "PB7770G5".
           STOP RUN.
       END PROGRAM PB7770GM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7770G1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB7770G1F1.dat".
           SELECT F2 ASSIGN TO "PB7770G1F2.dat".
           SELECT F3 ASSIGN TO "PB7770G1F3.dat".
       I-O-CONTROL. . .
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R-F1 PIC X.
       FD F2.
       01 R-F2 PIC X.
       FD F3.
       01 R-F3 PIC X.
       PROCEDURE DIVISION.
       P.
           DISPLAY "G1".
           GOBACK.
       END PROGRAM PB7770G1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7770G2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB7770G2F1.dat".
           SELECT F2 ASSIGN TO "PB7770G2F2.dat".
           SELECT F3 ASSIGN TO "PB7770G2F3.dat".
       I-O-CONTROL. . SAME AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R-F1 PIC X.
       FD F2.
       01 R-F2 PIC X.
       FD F3.
       01 R-F3 PIC X.
       PROCEDURE DIVISION.
       P.
           DISPLAY "G2".
           GOBACK.
       END PROGRAM PB7770G2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7770G3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB7770G3F1.dat".
           SELECT F2 ASSIGN TO "PB7770G3F2.dat".
           SELECT F3 ASSIGN TO "PB7770G3F3.dat".
       I-O-CONTROL. APPLY COMMIT ON F3. .
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R-F1 PIC X.
       FD F2.
       01 R-F2 PIC X.
       FD F3.
       01 R-F3 PIC X.
       PROCEDURE DIVISION.
       P.
           DISPLAY "G3".
           GOBACK.
       END PROGRAM PB7770G3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7770G4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB7770G4F1.dat".
           SELECT F2 ASSIGN TO "PB7770G4F2.dat".
           SELECT F3 ASSIGN TO "PB7770G4F3.dat".
       I-O-CONTROL. . APPLY COMMIT ON F3.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R-F1 PIC X.
       FD F2.
       01 R-F2 PIC X.
       FD F3.
       01 R-F3 PIC X.
       PROCEDURE DIVISION.
       P.
           DISPLAY "G4".
           GOBACK.
       END PROGRAM PB7770G4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7770G5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB7770G5F1.dat".
           SELECT F2 ASSIGN TO "PB7770G5F2.dat".
           SELECT F3 ASSIGN TO "PB7770G5F3.dat".
       I-O-CONTROL. SAME AREA FOR F1 F2. APPLY COMMIT ON F3.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R-F1 PIC X.
       FD F2.
       01 R-F2 PIC X.
       FD F3.
       01 R-F3 PIC X.
       PROCEDURE DIVISION.
       P.
           DISPLAY "G5".
           GOBACK.
       END PROGRAM PB7770G5.
