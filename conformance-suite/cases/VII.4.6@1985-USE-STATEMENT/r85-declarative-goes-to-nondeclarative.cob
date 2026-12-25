      *>--- conformance-case
      *> id: r85-declarative-goes-to-nondeclarative
      *> rules: [1985-GR-VII.4.6.4-2, 1985-GR-VIII.4.8.4-2,
      *>    1985-GR-IX.4.8.4-2, 1985-GR-XIII.4.8.4-2]
      *> flag: {kind: syntax, at: [85],
      *>    why: "both procedures are in the text"}
      *> control: 1985-GR-VII_4_6_4-2
      *> source-format: fixed
      *>---
      *> §1985:VII.4.6.4 GR2 (and §1985:VIII.4.8.4 GR2, §1985:IX.4.8.4
      *> GR2, §1985:XIII.4.8.4 GR2): "Within a declarative procedure,
      *> there must be no reference to any nondeclarative procedures."
      *> The USE procedure goes to M-END, a nondeclarative paragraph.
      *> Its control goes to a paragraph of the declarative section.
      *> Fails if only the operands of PERFORM are checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7GTND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ-FILE ASSIGN TO "r7gtnd.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SQ-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ-FILE.
       01  SQ-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  SQ-STATUS PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SQ-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON SQ-FILE.
       SQ-ERR-1.
           DISPLAY "USE PROCEDURE STATUS " SQ-STATUS.
<<         GO TO M-END.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT SQ-FILE.
           MOVE "REC-0001" TO SQ-REC.
           WRITE SQ-REC.
           CLOSE SQ-FILE.
           OPEN INPUT SQ-FILE.
           READ SQ-FILE.
           READ SQ-FILE.
           CLOSE SQ-FILE.
       M-END.
           STOP RUN.
