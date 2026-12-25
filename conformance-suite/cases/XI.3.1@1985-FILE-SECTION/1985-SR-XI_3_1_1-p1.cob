      *>--- conformance-case
      *> id: 1985-SR-XI_3_1_1-p1
      *> rules: [1985-SR-XI.3.1.1-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85], unclosed: "the sort-merge file
      *>    description entry of SF has no period that terminates it"}
      *> control: 1985-SR-XI_3_1_1-p1-control
      *>---
      *> §1985:XI.3.1.1: "The sort-merge file description entry is
      *> terminated by a period." The entry of SF, the marked line, has
      *> none, and the record description entry of SR follows it. A
      *> compiler that lets the next level-number end the entry accepts
      *> the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X11L.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "x11l.tmp".
       DATA DIVISION.
       FILE SECTION.
<<     SD  SF RECORD CONTAINS 1 CHARACTERS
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
