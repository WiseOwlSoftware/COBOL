      *>--- conformance-case
      *> id: pb7033_call_forms_85
      *> rules: [1985-SR-X.5.2.3-1, 1985-SR-X.5.2.3-2, 1985-SR-X.5.2.3-4,
      *>     1985-FMT-X.5.2.2, 1985-GR-X.5.2.4-12, 1985-GR-X.5.2.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.5.2.3 SR1: "Literal-1 must be a nonnumeric literal":
      *> calls 1, 3, 4, 5, 6 and 7 name the program by one. SR2:
      *> "Identifier-1
      *> must be defined as an alphanumeric data item such that its
      *> value
      *> can be a program-name": call 2 names it by PN, PIC X(9) holding
      *> PB7033-CB. SR4: "Identifier-2 must not be a
      *> function-identifier":
      *> every parameter is a data-name. The USING phrase is written
      *> without BY (call 1), with BY REFERENCE and BY CONTENT (call 2),
      *> with BY CONTENT alone (call 3), and the exception phrases are
      *> omitted (call 1), written with ON (calls 2 and 4) and written
      *> without ON (call 3). Calls 6 and 7 omit the words BY and ON:
      *> USING REFERENCE and CONTENT, and OVERFLOW.
      *> §1985:X.5.2.4 GR12: BY CONTENT and BY REFERENCE "are transitive
      *> across the parameters which follow them until another ... is
      *> encountered", and BY REFERENCE is assumed when neither precedes
      *> the first parameter. GR14: a called program cannot change a
      *> parameter passed BY CONTENT. GR2: after control returns, the ON
      *> EXCEPTION phrase is ignored and control passes to NOT ON
      *> EXCEPTION. GR3a: a program that cannot be made available sends
      *> control to imperative-statement-1 of ON OVERFLOW.
      *> PB7033-CB moves NEW to both parameters. The legs fail if a
      *> content parameter is changed, a reference parameter is not, the
      *> exception branch runs after a normal return, or the missing
      *> program does not take the ON OVERFLOW branch.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-CA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PN PIC X(9) VALUE "PB7033-CB".
       01  P1 PIC X(3) VALUE "ONE".
       01  P2 PIC X(3) VALUE "TWO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB7033-CB" USING P1 P2.
           DISPLAY "1 " P1 " " P2.
           MOVE "ONE" TO P1.
           MOVE "TWO" TO P2.
           CALL PN USING BY REFERENCE P1 BY CONTENT P2
               ON EXCEPTION DISPLAY "2 UNEXPECTED EXCEPTION"
               NOT ON EXCEPTION DISPLAY "2 CALLED"
           END-CALL.
           DISPLAY "2 " P1 " " P2.
           MOVE "ONE" TO P1.
           CALL "PB7033-CB" USING BY CONTENT P1 P2
               NOT EXCEPTION DISPLAY "3 CALLED"
           END-CALL.
           DISPLAY "3 " P1 " " P2.
           CALL "PB7033-NONE"
               ON OVERFLOW DISPLAY "4 OVERFLOW TAKEN"
           END-CALL.
           CALL "PB7033-NONE"
               EXCEPTION DISPLAY "5 EXCEPTION TAKEN"
           END-CALL.
           MOVE "ONE" TO P1.
           MOVE "TWO" TO P2.
           CALL "PB7033-CB" USING REFERENCE P1 CONTENT P2
               OVERFLOW DISPLAY "6 UNEXPECTED OVERFLOW"
           END-CALL.
           DISPLAY "6 " P1 " " P2.
           CALL "PB7033-NONE"
               OVERFLOW DISPLAY "7 OVERFLOW TAKEN"
           END-CALL.
           MOVE "ONE" TO P1.
           MOVE "TWO" TO P2.
           CALL "PB7033-CB" USING REFERENCE P1 CONTENT P2
               EXCEPTION DISPLAY "8 UNEXPECTED EXCEPTION"
               NOT EXCEPTION DISPLAY "8 CALLED"
           END-CALL.
           DISPLAY "8 " P1 " " P2.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-CB.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A1 PIC X(3).
       01  A2 PIC X(3).
       PROCEDURE DIVISION USING A1 A2.
       CB-PARA.
           MOVE "NEW" TO A1.
           MOVE "NEW" TO A2.
           EXIT PROGRAM.
       END PROGRAM PB7033-CB.
       END PROGRAM PB7033-CA.
