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
      *> and the argument is not changed. The group LG of six bytes is
      *> longer than the formal parameter of four: the MOVE truncates
      *> it to ABCD. The group NG goes to the elementary numeric PIC
      *> 9(4): a MOVE of a group converts nothing, so its characters
      *> 1234 are the content of the formal parameter. A compiler that
      *> asks for equal lengths, or for a numeric argument, refuses
      *> the CALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WT94V2Z.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(2) VALUE "AB".
       01 LG.
          05 LG1 PIC X(6) VALUE "ABCDEF".
       01 NG.
          05 NG1 PIC X(1) VALUE "1".
          05 NG2 PIC X(3) VALUE "234".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "WT94V2ZN" AS NESTED USING BY CONTENT W
           DISPLAY W
           CALL "WT94V2ZN" AS NESTED USING BY CONTENT LG
           DISPLAY LG
           CALL "WT94V2ZE" AS NESTED USING BY CONTENT NG
           DISPLAY NG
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
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WT94V2ZE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LE PIC ZZZ9.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING L.
       MAIN-P.
           MOVE L TO LE
           DISPLAY LE
           MOVE 0 TO L
           GOBACK.
       END PROGRAM WT94V2ZE.
       END PROGRAM WT94V2Z.
