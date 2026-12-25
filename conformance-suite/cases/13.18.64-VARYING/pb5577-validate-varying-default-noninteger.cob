      *>--- conformance-case
      *> id: pb5577-validate-varying-default-noninteger
      *> rules: [GR-13.18.64.4-4, GR-13.18.64.4-6, GR-13.18.18.4-3,
      *>    2002-GR-13.16.62.3-6, 2002-GR-13.16.17.3-3,
      *>    2002-GR-13.16.62.3-4]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12, A.4.14]
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.64 VARYING clause (§2002:13.16.62) in a
      *> VALIDATE statement (§2023:14.9.50).
      *>   - a counter is "part of the identifier in the DEFAULT clause"
      *>     (§2023:13.18.64.4 GR4 NOTE): AMT(2) is a space, invalid on
      *>     format, so its default DEF-T(J) with J = 2, 8, is what
      *>     the DESTINATION clause moves (§2023:13.18.18.4 GR3); the
      *>     other occurrences move their content: OUT-G is 1 8 3;
      *>   - BY STEP-V, 0.5, is a noninteger value: with
      *>     EC-VALIDATE-VARYING checking on, the exception condition
      *>     is set to exist and the statement is unsuccessful (GR6),
      *>     so its declarative runs once and RESUME NEXT STATEMENT
      *>     continues after the statement;
      *>   - with the checking off the statement completes silently.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PV2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  STEP-V        PIC 9V9 VALUE 0.5.
       01  DEFS.
           05  DEF-T     PIC 9 OCCURS 3.
       01  REC.
           05  ROW       OCCURS 3 VARYING J.
               10  AMT   PIC 9 DEFAULT DEF-T(J) DESTINATION OUT-T(J).
       01  REC2.
           05  ROW2      OCCURS 2 VARYING Q FROM 1 BY STEP-V.
               10  B     PIC X INVALID WHEN Q > 5.
       01  OUT-G.
           05  OUT-T     PIC 9 OCCURS 3.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-VARYING SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-VARYING.
       D-V.
           DISPLAY "  EC-VALIDATE-VARYING"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           MOVE "789" TO DEFS
           MOVE "1 3" TO REC
           VALIDATE REC
           DISPLAY "defaults " OUT-G
           >>TURN EC-VALIDATE-VARYING CHECKING ON
           VALIDATE REC2
           DISPLAY "after noninteger"
           >>TURN EC-VALIDATE-VARYING CHECKING OFF
           VALIDATE REC2
           DISPLAY "checking off"
           STOP RUN.
       END PROGRAM PV2.
