      *>--- conformance-case
      *> id: 1985-SR-XI_3_1_1-p1-control
      *> rules: [1985-SR-XI.3.1.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-XI_3_1_1-p1: the same program, in which
      *> a period terminates the sort-merge file description entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X11L-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "x11l.tmp".
       DATA DIVISION.
       FILE SECTION.
<<     SD  SF RECORD CONTAINS 1 CHARACTERS.
       01  SR PIC X.
       WORKING-STORAGE SECTION.
       01  EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       P-0.
           SORT SF ON ASCENDING KEY SR
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P.
           DISPLAY "SORTED".
           STOP RUN.
       IN-P SECTION.
       IN-1.
           MOVE "Z" TO SR.
           RELEASE SR.
       OUT-P SECTION.
       OUT-1.
           RETURN SF AT END MOVE "Y" TO EOF-SW.
           IF EOF-SW = "N"
               DISPLAY "GOT " SR.
