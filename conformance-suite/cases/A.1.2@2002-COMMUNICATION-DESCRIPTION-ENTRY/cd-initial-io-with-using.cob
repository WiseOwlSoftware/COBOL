      *>--- conformance-case
      *> id: cd-initial-io-with-using
      *> rules: [2002-SR-A.1.2.2-2, 1985-SR-XIV.2.2.3-2]
      *> flag: {kind: syntax, at: [85, 2002],
      *>     conflict: "the CD entry that specifies INITIAL and the
      *>       procedure division header that specifies USING"}
      *> control: cd-initial-using-io-refusal-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR2: "The INITIAL clause shall not be used in a
      *> program that specifies the USING phrase of the procedure
      *> division header." The marked entries break it: an input-output
      *> CD entry specifies INITIAL and the header USING.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4CDWT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "W".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "C4CDWTS" USING W.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM C4CDWT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4CDWTS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X.
       COMMUNICATION SECTION.
<<     CD CIO FOR INITIAL I-O.
       01 R1 PIC X(33).
<<     PROCEDURE DIVISION USING P.
       S1.
           EXIT PROGRAM.
       END PROGRAM C4CDWTS.
