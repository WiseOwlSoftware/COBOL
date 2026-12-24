      *>--- conformance-case
      *> id: suite14-odo-formal-longer-than-argument
      *> rules: [GR-14.8.2.2-p4, SR-14.8.2.2-1, 2014-GR-14.8.1.1-p4,
      *>    2014-SR-14.8.1.1-1, 2002-GR-14.7.1.1-p3, 2002-SR-14.7.1.1-1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "p4 fixes the
      *>    length that the syntax rule 1 of the same subclause
      *>    compares"}
      *> control: suite14_odo_formal_maximum_length
      *> source-format: fixed
      *>---
      *> §2014:14.8.1.1 SR1: "the formal parameter shall be described
      *> with the same number or a smaller number of bytes as the
      *> corresponding argument"
      *> The maximum length of the occurs-depending formal parameter is
      *> 7 and the argument has 6 bytes, although the current length
      *> would be 4. The formal parameter may not be the longer one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1YGAXCG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(6) VALUE "3ABCDE".
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "W1YGAXCGN" AS NESTED USING W
           DISPLAY W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1YGAXCGN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 N PIC 9.
          05 T PIC X OCCURS 1 TO 6 DEPENDING ON N.
       PROCEDURE DIVISION USING L.
       MAIN-P.
           DISPLAY L
           GOBACK.
       END PROGRAM W1YGAXCGN.
       END PROGRAM W1YGAXCG.
