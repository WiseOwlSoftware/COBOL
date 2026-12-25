      *>--- conformance-case
      *> id: suite14_group_formal_by_content
      *> rules: [SR-14.8.2.2-2, 2014-SR-14.8.1.1-2, 2002-SR-14.7.1.1-2,
      *>    2002-GR-14.8.4.3-6, GR-14.9.4.4-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.8.1.1 SR2: "the conformance rules are the same as for
      *> a MOVE statement with the argument as the sending operand and
      *> the corresponding formal parameter as the receiving operand"
      *> By content the rules are those of a MOVE of the argument to the
      *> formal parameter: the shorter argument is padded with spaces,
      *> and the argument is not changed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WT94V2Z.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "WT94V2ZN" AS NESTED USING BY CONTENT W
           DISPLAY W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WT94V2ZN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 L1 PIC X(4).
       PROCEDURE DIVISION USING L.
       MAIN-P.
           DISPLAY L "."
           MOVE "Z" TO L
           GOBACK.
       END PROGRAM WT94V2ZN.
       END PROGRAM WT94V2Z.
