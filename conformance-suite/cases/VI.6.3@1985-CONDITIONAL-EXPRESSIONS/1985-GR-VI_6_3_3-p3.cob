      *>--- conformance-case
      *> id: 1985-GR-VI_6_3_3-p3
      *> rules: [1985-GR-VI.6.3.3-p3]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: 1985-GR-VI_6_3_3-p3-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.3: "The result of such implied insertion must
      *> comply with the rules of table 1 on page VI-60."
      *> In A = 1 AND NOT NOT 2 no relational operator follows a NOT, so
      *> both are logical (GRL2.2) and the insertion gives NOT NOT A =
      *> 2: "the pair 'NOT NOT' is not permissible" (§1985:VI.6.3.2.3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C3INS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A       PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         IF A = 1 AND NOT NOT 2
               DISPLAY "T"
           ELSE
               DISPLAY "F"
           END-IF.
           STOP RUN.
