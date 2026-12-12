*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb432-varying-from-nonnumeric-literal
*> rules: [SR-14.9.28.3-3, FMT-14.9.28.2]
*> portable: unverified
*>---
      *> kb/Work PB432 — ISO §2023:14.9.28.3 SR3: "Each literal shall be numeric." The varying-phrase's FROM slot
      *> is parsed as a superset of the brace group so the LEGAL figurative ZERO can reach the binder at all
      *> (§2023:8.3.3.6.3 SR1 permits it precisely because SR3 restricts the literal to numeric); the prohibition
      *> half is enforced at bind by the ONE numeric-context literal reading, which names SR3 as the rule that
      *> closes this operand list rather than citing §2023:8.8.1.1 alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB432NEGSPACE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM VARYING I FROM SPACE BY 1 UNTIL I > 3
               CONTINUE
           END-PERFORM
           STOP RUN.
*>--- test
*> id: pb4865-perform-varying-parenthesized-identifier
*> rules: [SR-14.9.28.3-4]
*> portable: unverified
*>---
      *> PB4865 - the same rule for a parenthesized data item: (K) is an arithmetic expression (ISO §2023:8.8.1.1), not the identifier-4 that
      *> §2023:14.9.28.2 prints for the BY phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPV4865I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 99.
       01 K PIC 99 VALUE 2.
       PROCEDURE DIVISION.
           PERFORM VARYING I FROM 1 BY (K) UNTIL I > 5
               DISPLAY I
           END-PERFORM
           STOP RUN.
       END PROGRAM NEGPV4865I.
*>--- test
*> id: pb4865-perform-varying-parenthesized-user-function
*> rules: [SR-14.9.28.3-4]
*> portable: unverified
*>---
      *> PB4865 - ISO §2023:8.8.1.1 makes a parenthesized operand an arithmetic expression, and §2023:14.9.28.2 prints { identifier-4 | literal-2 } for BY
      *> and { identifier-3 | index-name-2 | literal-1 } for FROM, so (FUNCTION TWO) is refused in BY, where the unparenthesized form is not.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TWO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 2 TO R
           GOBACK.
       END FUNCTION TWO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPV4865P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 9 INDEXED BY IX.
       01 J PIC 99.
       PROCEDURE DIVISION.
           PERFORM VARYING IX FROM 1 BY (FUNCTION TWO) UNTIL IX > 5
               SET J TO IX
               DISPLAY "BY " J
           END-PERFORM
           STOP RUN.
       END PROGRAM NEGPV4865P.
*>--- test
*> id: pb4865-perform-varying-signed-identifier
*> rules: [SR-14.9.28.3-4]
*> portable: unverified
*>---
      *> PB4865 - the same rule for a separated sign: + K is an arithmetic expression (ISO §2023:8.8.1.1), not the identifier-4 that §2023:14.9.28.2 prints
      *> for the BY phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPV4865J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 99.
       01 K PIC 99 VALUE 2.
       PROCEDURE DIVISION.
           PERFORM VARYING I FROM 1 BY + K UNTIL I > 5
               DISPLAY I
           END-PERFORM
           STOP RUN.
       END PROGRAM NEGPV4865J.
*>--- test
*> id: pb4865-perform-varying-signed-user-function
*> rules: [SR-14.9.28.3-4]
*> portable: unverified
*>---
      *> PB4865 - a unary sign SEPARATED from its operand is a unary operator applied to an expression (ISO §2023:8.8.1.1; §2023:8.3.3.3.2 SR2 puts only
      *> an ADJACENT sign inside a literal), so BY + FUNCTION TWO is no identifier-4 of §2023:14.9.28.2 and is refused.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TWO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 2 TO R
           GOBACK.
       END FUNCTION TWO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPV4865S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 9 INDEXED BY IX.
       01 J PIC 99.
       PROCEDURE DIVISION.
           PERFORM VARYING IX FROM 1 BY + FUNCTION TWO UNTIL IX > 5
               SET J TO IX
               DISPLAY "BY " J
           END-PERFORM
           STOP RUN.
       END PROGRAM NEGPV4865S.
*>--- test
*> id: pb4865-perform-varying-user-function-below-2002
*> rules: [SR-14.9.28.3-4]
*> portable: unverified
*>---
      *> PB4865 - the twin of pb4865_perform_varying_user_function_integer_operand below COBOL-2002: a user-defined function and
      *> its FUNCTION-ID paragraph do not exist in COBOL-85 (ISO/IEC 1989:2002 Annex F.2), so the program is refused there.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TWO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 2 TO R
           GOBACK.
       END FUNCTION TWO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPV4865.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 9 INDEXED BY IX.
       01 I PIC 99.
       01 J PIC 99.
       PROCEDURE DIVISION.
           PERFORM VARYING IX FROM 1 BY FUNCTION TWO UNTIL IX > 5
               SET J TO IX
               DISPLAY "BY " J
           END-PERFORM
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 2
               AFTER IX FROM FUNCTION TWO BY 1 UNTIL IX > 3
               SET J TO IX
               DISPLAY "AFTER " I " " J
           END-PERFORM
           STOP RUN.
       END PROGRAM NEGPV4865.
*>--- test
*> id: pb4865-perform-varying-user-function-not-integer
*> rules: [SR-14.9.28.3-4]
*> portable: unverified
*>---
      *> PB4865 - the other arm of the per-evaluation carrier: SR4 a) wants an integer data item, and FRAC returns PIC 9V9, so it is
      *> refused in BY and in AFTER FROM although the carrier is transparent to the type.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FRAC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9V9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 2 TO R
           GOBACK.
       END FUNCTION FRAC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPV4865N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FRAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 9 INDEXED BY IX.
       01 I PIC 99.
       01 J PIC 99.
       PROCEDURE DIVISION.
           PERFORM VARYING IX FROM 1 BY FUNCTION FRAC UNTIL IX > 5
               SET J TO IX
           END-PERFORM
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 2
               AFTER IX FROM FUNCTION FRAC BY 1 UNTIL IX > 3
               SET J TO IX
           END-PERFORM
           STOP RUN.
       END PROGRAM NEGPV4865N.
*>--- test
*> id: pb4865_perform_varying_user_function_integer_operand
*> rules: [SR-14.9.28.3-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> PB4865 - an index-name is varied, so ISO §2023:14.9.28.3 SR4a asks of the identifier in the associated FROM and BY phrases an
      *> integer data item. FUNCTION TWO is a user-defined function-identifier (§2023:8.4.3.1.2 Format 1) that references a temporary item
      *> the function RETURNs, PIC 9, an integer. Evaluating it activates the function, so the binder carries the activation with
      *> the operand; SR4 a) reads the integer through that carrier. IX counts 1, 3, 5 by the function in BY; in the AFTER phrase
      *> IX starts at the function's value 2 and runs to 3 for each of the two values of I.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TWO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 2 TO R
           GOBACK.
       END FUNCTION TWO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4865ACCEPT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 9 INDEXED BY IX.
       01 I PIC 99.
       01 J PIC 99.
       PROCEDURE DIVISION.
           PERFORM VARYING IX FROM 1 BY FUNCTION TWO UNTIL IX > 5
               SET J TO IX
               DISPLAY "BY " J
           END-PERFORM
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 2
               AFTER IX FROM FUNCTION TWO BY 1 UNTIL IX > 3
               SET J TO IX
               DISPLAY "AFTER " I " " J
           END-PERFORM
           GOBACK.
       END PROGRAM PB4865ACCEPT.
*>--- test
*> id: pb434-until-exit-under-varying
*> rules: [SR-14.9.28.3-8]
*> portable: unverified
*>---
      *> kb/Work PB434 - ISO/IEC 1989:2023 14.9.28.3 SR8: "The UNTIL EXIT phrase shall not be specified in a
      *> PERFORM statement with or under a PERFORM statement with the VARYING phrase or either the TEST BEFORE
      *> or TEST AFTER phrase". SUB-P is performed OUT OF LINE from inside a VARYING PERFORM, so by
      *> 14.9.28.4 GR1 ("The range includes all statements that are executed as the result of a transfer of
      *> control in the range of the PERFORM statement") its UNTIL EXIT PERFORM is under it. This used to
      *> compile and print 0002; it now draws COBOL2954 at SUB-P's PERFORM. The inline shapes and the
      *> "with" arm are pinned row by row in PerformUntilExitPlacementTests.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB434UV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9(4) VALUE 0.
       01 N PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 2
               PERFORM SUB-P
           END-PERFORM
           DISPLAY N
           STOP RUN.
       SUB-P.
           PERFORM UNTIL EXIT
               ADD 1 TO N
               EXIT PERFORM
           END-PERFORM.
*>--- test
*> id: pb434-varying-until-exit
*> rules: [SR-14.9.28.3-8]
*> portable: unverified
*>---
      *> kb/Work PB434 - ISO/IEC 1989:2023 14.9.28.3 SR8: "The UNTIL EXIT phrase shall not be specified in a
      *> PERFORM statement with or under a PERFORM statement with the VARYING phrase or either the TEST BEFORE
      *> or TEST AFTER phrase". The varying-phrase prints "UNTIL condition-1" only (14.9.28.2), and this
      *> PERFORM writes UNTIL EXIT there. It used to be a bare COBOL0001 naming no rule; the grammar now spells
      *> EXIT in every UNTIL of a PERFORM so the binder names the rule: COBOL2954 at every edition, beside
      *> COBOL0900 below 2023, where UNTIL EXIT (14.9.28.4 GR11) does not exist at all.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB434VX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING I FROM 1 BY 1 UNTIL EXIT
               DISPLAY I
               EXIT PERFORM
           END-PERFORM
           STOP RUN.
*>--- test
*> id: pb434_until_exit_unbarred
*> rules: [SR-14.9.28.3-8]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB434 - ISO/IEC 1989:2023 14.9.28.3 SR8: "The UNTIL EXIT phrase shall not be specified in a
      *> PERFORM statement with or under a PERFORM statement with the VARYING phrase or either the TEST BEFORE
      *> or TEST AFTER phrase" (negative pb434-until-exit-under-varying, COBOL2954). This golden pins what
      *> the rule does NOT reach, each case running its 14.9.28.4 GR11 loop ("condition-1 never evaluates as
      *> true") to its EXIT PERFORM:
      *>   - UNTIL EXIT under a TIMES PERFORM: neither VARYING nor TEST;
      *>   - UNTIL EXIT under an until-phrase that WRITES no TEST phrase: SR1's assumed TEST BEFORE is not
      *>     "specified" (SR1 governs the until-phrase UNTIL EXIT itself is, so it cannot count);
      *>   - UNTIL EXIT in a paragraph that follows a VARYING PERFORM's range in the text but is not in it
      *>     (14.9.28.4 GR4: the range is SUB-A alone), performed by a TIMES PERFORM.
      *> EXPECTED OUTPUT, derived line by line:
      *>   TIMES 0002      the outer loop runs 2 times; each inner UNTIL EXIT loop adds 1 once, then exits
      *>   UNTIL 0032      M goes 1, 2, 3 before M > 2 holds: 3 passes, each adding 10 (2 + 30)
      *>   VARYING 0003 0232   SUB-A runs for K = 1, 2, 3 (C = 3); SUB-B runs 2 times adding 100 (32 + 200)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB434UX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC 9(4) VALUE 0.
       01 K PIC 9(4) VALUE 0.
       01 M PIC 9(4) VALUE 0.
       01 N PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM 2 TIMES
               PERFORM UNTIL EXIT
                   ADD 1 TO N
                   EXIT PERFORM
               END-PERFORM
           END-PERFORM
           DISPLAY "TIMES " N
           PERFORM UNTIL M > 2
               ADD 1 TO M
               PERFORM UNTIL EXIT
                   ADD 10 TO N
                   EXIT PERFORM
               END-PERFORM
           END-PERFORM
           DISPLAY "UNTIL " N
           PERFORM SUB-A VARYING K FROM 1 BY 1 UNTIL K > 3
           PERFORM SUB-B 2 TIMES
           DISPLAY "VARYING " C " " N
           GOBACK.
       SUB-A.
           ADD 1 TO C.
       SUB-B.
           PERFORM UNTIL EXIT
               ADD 100 TO N
               EXIT PERFORM
           END-PERFORM.
END PROGRAM PB434UX.
