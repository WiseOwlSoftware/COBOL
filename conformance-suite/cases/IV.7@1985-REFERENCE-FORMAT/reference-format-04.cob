      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5924-end-declaratives-section-follows-85
      *> rules: [1985-SR-IV.7.5-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.7.5 (cite.py: OK):
      *> "must each appear on a line by itself"
      *> A section header following END DECLARATIVES on its line is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DECL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5924D".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       D1-P.
           DISPLAY "ERR".
       END DECLARATIVES. M SECTION.
       M-P.
           DISPLAY "DECL".
           STOP RUN.
      *>--- test
      *> id: pb5924-end-program-area-b-85
      *> rules: [1985-SR-IV.7.6-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.7.6 (cite.py: OK):
      *> "The end program header must start in area A"
      *> END PROGRAM beginning in area B is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENDB.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "ENDB".
           STOP RUN.
           END PROGRAM ENDB.
      *>--- test
      *> id: pb5924-end-program-column-9-85
      *> rules: [1985-SR-IV.7.6-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.7.6 (cite.py: OK):
      *> "The end program header must start in area A"
      *> END PROGRAM beginning in column 9 (area A) compiles and runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENDP.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "ENDP".
           EXIT PROGRAM.
        END PROGRAM ENDP.
