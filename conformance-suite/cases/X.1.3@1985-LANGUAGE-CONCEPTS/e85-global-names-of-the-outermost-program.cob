      *>--- conformance-case
      *> id: e85-global-names-of-the-outermost-program
      *> rules: [1985-GR-X.1.3.6-2, 1985-GR-X.1.3.7-2,
      *>    1985-GR-X.1.3.8.2-1, 1985-GR-X.1.3.8.2-3, 1985-GR-X.1.3.8-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.1.3.6 GR2: a contained program may refer to data with
      *> the global attribute "either in the containing program or in any
      *> program which directly or indirectly contains the containing
      *> program"; §1985:X.1.3.7 GR2 says the same of a global file-name,
      *> and §1985:X.1.3.8.2 GR1 and GR3 b.2 apply the rule to further
      *> containing programs.
      *> S7DGL1 contains S7DGL2, which contains S7DGL3, which contains
      *> S7DGL4. The global item G-TEXT and the global file G-FILE are
      *> described in S7DGL1 alone. S7DGL4 refers to both: S7DGL1
      *> indirectly contains S7DGL3, the program that contains S7DGL4.
      *> The item G-TEXT of S7DGL2 is not global, so it does not belong
      *> to the names of S7DGL4. The outermost program then sees the
      *> changed item and reads the record that the innermost one has
      *> written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DGL1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G-FILE ASSIGN TO "S7DGL.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  G-FILE IS GLOBAL.
       01  G-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  G-TEXT IS GLOBAL PIC X(6) VALUE "OUTER1".
       PROCEDURE DIVISION.
       P1.
           CALL "S7DGL2".
           DISPLAY "IN 1 " G-TEXT.
           OPEN INPUT G-FILE.
           READ G-FILE AT END DISPLAY "NO RECORD".
           DISPLAY "RECORD " G-REC.
           CLOSE G-FILE.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DGL2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G-TEXT PIC X(6) VALUE "LOCAL2".
       PROCEDURE DIVISION.
       P1.
           CALL "S7DGL3".
           DISPLAY "IN 2 " G-TEXT.
       P2.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DGL3.
       PROCEDURE DIVISION.
       P1.
           CALL "S7DGL4".
       P2.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DGL4.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "IN 4 " G-TEXT.
           MOVE "INNER4" TO G-TEXT.
           OPEN OUTPUT G-FILE.
           MOVE "FROM-4" TO G-REC.
           WRITE G-REC.
           CLOSE G-FILE.
       P2.
           EXIT PROGRAM.
       END PROGRAM S7DGL4.
       END PROGRAM S7DGL3.
       END PROGRAM S7DGL2.
       END PROGRAM S7DGL1.
