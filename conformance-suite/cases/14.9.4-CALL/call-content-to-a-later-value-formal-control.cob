      *>--- conformance-case
      *> id: call-content-to-a-later-value-formal-control
      *> rules: [2002-SR-14.8.4.2-16, 2014-SR-14.9.4.2-19,
      *>    SR-14.9.4.3-19]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of call-content-to-a-later-value-formal: W-B has no
      *> phrase of its own.
      *> §2002:14.8.4.3 GR9 (§2014:14.9.4.3 GR9, §2023:14.9.4.4 GR9):
      *> with the NESTED phrase an argument without any of the keywords
      *> is passed as its formal parameter says: "When the BY VALUE
      *> phrase is specified or implied for the corresponding formal
      *> parameter, BY VALUE is assumed." The BY CONTENT phrase of W-A
      *> is not transitive here; that rule is one of the other formats.
      *> Fails if BY CONTENT is taken to apply to W-B: the program is
      *> then refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031CLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9(4) VALUE 5.
       01 W-B PIC 9(4) VALUE 6.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "M1031CLCS" AS NESTED USING BY CONTENT W-A
               W-B
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031CLCS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       01 L-B PIC 9(4).
       PROCEDURE DIVISION USING BY REFERENCE L-A
           BY VALUE L-B.
       P1.
           IF L-A = 5 AND L-B = 6 DISPLAY "FIVE SIX" END-IF
           GOBACK.
       END PROGRAM M1031CLCS.
       END PROGRAM M1031CLC.
