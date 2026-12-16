      *>--- conformance-case
      *> id: pb5577-validate-activates-checking-off
      *> rules: [GR-14.9.50.4-4, GR-14.9.50.4-6, GR-13.18.31.4-3,
      *>    GR-13.18.63.4-27, GR-8.4.3.2.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.50 VALIDATE (§2002:14.8.46) with no
      *> exception-name of the facility enabled. The stages still
      *> execute (§2023:14.9.50.4 GR4: "Each stage is executed for all
      *> the elements of the operand before each next stage"), so the
      *> functions their conditions reference are activated
      *> (§2023:8.4.3.2.4 GR1: the value "is determined when the
      *> function is referenced at runtime"):
      *>   - stage three evaluates B's content-validation entry's WHEN
      *>     condition (§2023:13.18.63.4 GR27: "If the WHEN phrase is
      *>     specified, condition-1 is evaluated"): "ACTIVATED C";
      *>   - stage four evaluates A's INVALID clause's condition-1
      *>     (§2023:13.18.31.4 GR3): "ACTIVATED R";
      *>   - D is invalid on format, so its INVALID clause is not
      *>     evaluated (§2023:14.9.50.4 GR5: "a data item that is
      *>     invalid on content does not undergo a relation check";
      *>     §2023:13.18.31.4 GR2).
      *> Stage three runs before stage four (GR4), so C precedes R.
      *> Nothing is raised: no EC-VALIDATE checking is enabled.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TRACE6.
       DATA DIVISION.
       LINKAGE SECTION.
       01  TAG           PIC X.
       01  RES           PIC 9.
       PROCEDURE DIVISION USING TAG RETURNING RES.
           DISPLAY "ACTIVATED " TAG
           MOVE 1 TO RES
           GOBACK.
       END FUNCTION TRACE6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TRACE6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A         PIC X VALUE "A"
                         INVALID WHEN FUNCTION TRACE6("R") = 0.
           05  B         PIC X VALUE "B".
               88  B-OK  VALUE "B" VALID WHEN FUNCTION TRACE6("C") = 1.
           05  D         PIC 9 VALUE 1
                         INVALID WHEN FUNCTION TRACE6("D") = 0.
       01  G-X REDEFINES G PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY "1 all valid"
           VALIDATE G
           DISPLAY "2 D invalid on format"
           MOVE "ABX" TO G-X
           VALIDATE G
           DISPLAY "done"
           STOP RUN.
       END PROGRAM PB5577K.
