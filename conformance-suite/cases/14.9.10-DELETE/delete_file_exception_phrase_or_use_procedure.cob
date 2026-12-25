      *>--- conformance-case
      *> id: delete_file_exception_phrase_or_use_procedure
      *> rules: [GR-14.9.10.4-20]
      *> accept: {from: 2023}
      *> requires: [A.3-31, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.10.4 GR20 c): "If the ON EXCEPTION phrase is
      *> specified in the DELETE FILE statement, any applicable
      *> exception processing statements are not executed and control
      *> is transferred to the imperative-statement-3 specified in the
      *> ON EXCEPTION phrase." d): without the phrase the applicable
      *> USE procedure is executed. G has the file open with sharing
      *> with no other, so each DELETE FILE statement of F has the
      *> status 62, which is not fatal. The first has no phrase: the
      *> USE procedure displays its line. The second has it: only the
      *> line of the phrase stands there. A compiler that executes both
      *> displays a second USE line, one that ignores the phrase no
      *> line of it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3DEU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "A3DEU.DAT"
               SHARING WITH NO OTHER FILE STATUS IS ST.
           SELECT G ASSIGN TO "A3DEU.DAT"
               SHARING WITH NO OTHER.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR PIC X(4).
       FD  G.
       01  GR PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       D1-P.
           DISPLAY "USE " ST.
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           OPEN OUTPUT G
           DELETE FILE F
           DISPLAY "WITHOUT THE PHRASE " ST
           MOVE "--" TO ST
           DELETE FILE F
               ON EXCEPTION DISPLAY "PHRASE " ST
           END-DELETE
           DISPLAY "WITH THE PHRASE " ST
           CLOSE G
           STOP RUN.
