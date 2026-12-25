      *>--- conformance-case
      *> id: 1985-GR-III_2-p122-reel-85
      *> rules: [1985-GR-III.2-p122, 1985-GR-III.2-p92,
      *>    1985-GR-III.2-p205]
      *> accept: [85]
      *> requires: [A.3-28, A.3-32, A.3-34]
      *> source-format: fixed
      *>---
      *> §1985:III.2 p122, I-O Mode: the state of a file after an OPEN
      *> with the I-O phrase "and before the execution of a CLOSE
      *> statement without the REEL or UNIT phrase for that file"; p92,
      *> Extend Mode, likewise. So a CLOSE with REEL or UNIT leaves the
      *> mode as it is: §1985:VII.4.2.4 GR3 F, "The file remains in the
      *> open mode".
      *> Derivation: in the I-O mode a CLOSE after CLOSE UNIT, and after
      *> CLOSE REEL, succeeds (00); if the phrase had ended the mode it
      *> would be the CLOSE of a file that is not open, 42, which the
      *> USE procedure shows, and then the run ends. In the extend mode
      *> a WRITE after CLOSE REEL succeeds (00, not 48) and adds the
      *> record after the two before it, a WRITE after CLOSE UNIT
      *> likewise, and the CLOSE succeeds. A file opened EXTEND is in
      *> the output mode too (p205), so the same lines show that mode.
      *> A CLOSE with the phrase shows only its status class, 0: it is
      *> 07 on a non-reel/unit medium and 00 on a reel/unit one
      *> (§1985:VII.1.3.5), and which medium the literal names is the
      *> implementor's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P122REEL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p122reel.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       D1P.
           DISPLAY "USE " FS.
           STOP RUN.
       END DECLARATIVES.
       MAIN-P SECTION.
       MAIN-P1.
           OPEN OUTPUT F.
           MOVE "AAAA" TO R.
           WRITE R.
           CLOSE F.
           OPEN I-O F.
           READ F AT END DISPLAY "END OF FILE".
           DISPLAY "I-O READ " FS " " R.
           CLOSE F UNIT.
           DISPLAY "I-O CLOSE UNIT " FS (1:1).
           CLOSE F.
           DISPLAY "I-O CLOSE " FS.
           OPEN I-O F.
           CLOSE F REEL.
           DISPLAY "I-O CLOSE REEL " FS (1:1).
           CLOSE F.
           DISPLAY "I-O CLOSE " FS.
           OPEN EXTEND F.
           MOVE "BBBB" TO R.
           WRITE R.
           CLOSE F REEL.
           DISPLAY "EXTEND CLOSE REEL " FS (1:1).
           MOVE "CCCC" TO R.
           WRITE R.
           DISPLAY "EXTEND WRITE " FS.
           CLOSE F UNIT.
           DISPLAY "EXTEND CLOSE UNIT " FS (1:1).
           MOVE "DDDD" TO R.
           WRITE R.
           DISPLAY "EXTEND WRITE " FS.
           CLOSE F.
           DISPLAY "EXTEND CLOSE " FS.
           OPEN INPUT F.
           PERFORM 4 TIMES
               READ F AT END DISPLAY "END OF FILE"
                   NOT AT END DISPLAY "READ " R
               END-READ
           END-PERFORM.
           CLOSE F.
           STOP RUN.
