      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1177_invoke_sort_use_not_normal
      *> rules: [GR-14.9.40.4-17]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB1177 - 14.9.40.4 GR17 for a USE procedure of a METHOD
      *> INVOKEd from the range of a SORT's input procedure: "If a USE
      *> procedure invoked while a format 1 SORT statement is active
      *> does not complete normally, the SORT statement is terminated."
      *> GR10 puts the method's statements, and the USE procedures they
      *> invoke, in the input procedure's range; 14.6.13.1.2 1) makes
      *> a RESUME or a GOBACK in the USE procedure a completion that is
      *> not normal. The SORT program has no declaratives of its own.
      *> 14.2.3 GR8: the BY REFERENCE formal "occupies the same storage
      *> area as the argument" (=> In-ARG=Y however the SORT ended).
      *> A GOBACK in the method's USE procedure is the method's return
      *> (docs/CONFORMANCE.md section 3): the return completes, so
      *> 14.9.23.4 GR8 places the result into identifier-4, and THEN
      *> the SORT is terminated in the invoker - for every INVOKE form,
      *> as a CALL's RETURNING item is delivered (14.9.4.4 GR4).
      *> EXPECTED (computed from the rules, not from a run):
      *>  I0  control - the method's USE procedure completes normally:
      *>      I0-M-USE=35 I0-M-AFTER-OPEN I0-IN-AFTER-INVOKE I0-OUT=A
      *>      I0-OUT=B I0-ARG=Y I0-RET=N I0-AFTER.
      *>  I1  RESUME AT NEXT STATEMENT => I1-M-USE=35 I1-ARG=Y I1-RET=N
      *>      I1-AFTER.
      *>  I2  GOBACK - the method returns, and the SORT is terminated
      *>      in its invoker => I2-M-USE=35 I2-ARG=Y I2-RET=N I2-AFTER.
      *>  I3  GOBACK in a method with RETURNING, INVOKEd through a
      *>      typed reference: GR8 delivers first => I3-R-USE=35
      *>      I3-ARG=Y I3-RET=Y I3-AFTER.
      *>  I4  the same through a universal object reference (14.9.23.4
      *>      GR7 c)) => I4-R-USE=35 I4-ARG=Y I4-RET=Y I4-AFTER.
      *>  I5  the same as an inline method invocation (8.4.3.4) in a
      *>      MOVE: the method returns its result to the MOVE, and the
      *>      SORT, whose range the MOVE is in, is terminated before the
      *>      MOVE stores it => I5-R-USE=35 I5-ARG=Y I5-RET=N I5-AFTER.
      *>  I6  GOBACK in a factory NEW OVERRIDE's USE procedure (a user
      *>      method, 11.7.3 SR3): the object it already created is
      *>      delivered => I6-NEW-USE=35 I6-ARG=N I6-NEW=SET I6-AFTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1177I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1177IC
           CLASS PB1177ID.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb1177i-sort-wk.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SW-REC PIC X.
       WORKING-STORAGE SECTION.
       01  T USAGE OBJECT REFERENCE PB1177IC.
       01  U USAGE OBJECT REFERENCE.
       01  T2 USAGE OBJECT REFERENCE PB1177ID.
       01  W-EOF PIC X.
       01  W-LEG PIC 9.
       01  W-RI PIC X.
       01  W-ARG.
           05 W-ARG-1 PIC X.
           05 W-ARG-N PIC 9(3) COMP.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PB1177IC "NEW" RETURNING T.
           SET U TO T.
           PERFORM RUN-LEG VARYING W-LEG FROM 0 BY 1 UNTIL W-LEG > 6.
           GOBACK.
       RUN-LEG.
           MOVE "N" TO W-ARG-1.
           MOVE "N" TO W-RI.
           SET T2 TO NULL.
           SORT SW ON ASCENDING KEY SW-REC
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P.
           DISPLAY "I" W-LEG "-ARG=" W-ARG-1.
           IF W-LEG < 6
               DISPLAY "I" W-LEG "-RET=" W-RI
           ELSE
               IF T2 = NULL
                   DISPLAY "I" W-LEG "-NEW=NULL"
               ELSE
                   DISPLAY "I" W-LEG "-NEW=SET"
               END-IF
           END-IF.
           DISPLAY "I" W-LEG "-AFTER".
       IN-P.
           MOVE "B" TO SW-REC.
           RELEASE SW-REC.
           EVALUATE W-LEG
             WHEN 3
               INVOKE T "FAILR" USING W-LEG W-ARG RETURNING W-RI
             WHEN 4
               INVOKE U "FAILR" USING W-LEG W-ARG RETURNING W-RI
             WHEN 5
               MOVE T :: "FAILR" (W-LEG W-ARG) TO W-RI
             WHEN 6
               INVOKE PB1177ID "NEW" RETURNING T2
             WHEN OTHER
               INVOKE T "FAIL" USING W-LEG W-ARG
           END-EVALUATE.
           DISPLAY "I" W-LEG "-IN-AFTER-INVOKE".
           MOVE "A" TO SW-REC.
           RELEASE SW-REC.
       OUT-P.
           MOVE "N" TO W-EOF.
           PERFORM UNTIL W-EOF = "Y"
               RETURN SW AT END MOVE "Y" TO W-EOF
                   NOT AT END DISPLAY "I" W-LEG "-OUT=" SW-REC
               END-RETURN
           END-PERFORM.
       END PROGRAM PB1177I.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1177IC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NF ASSIGN TO "pb1177i-absent.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  NF.
       01  NF-REC PIC X.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       METHOD-ID. FAIL.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-LEG PIC 9.
       01  L-ARG.
           05 L-ARG-1 PIC X.
           05 L-ARG-N PIC 9(3) COMP.
       PROCEDURE DIVISION USING L-LEG L-ARG.
       DECLARATIVES.
       D-NF SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NF.
       D-NF-P.
           DISPLAY "I" L-LEG "-M-USE=" FS.
           EVALUATE L-LEG
             WHEN 1
               RESUME AT NEXT STATEMENT
             WHEN 2
               GOBACK
           END-EVALUATE.
       END DECLARATIVES.
       M-MAIN SECTION.
       M-1.
           MOVE "Y" TO L-ARG-1.
           OPEN INPUT NF.
           DISPLAY "I" L-LEG "-M-AFTER-OPEN".
           EXIT METHOD.
       END METHOD FAIL.

       METHOD-ID. FAILR.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-LEG PIC 9.
       01  L-ARG.
           05 L-ARG-1 PIC X.
           05 L-ARG-N PIC 9(3) COMP.
       01  L-RET PIC X.
       PROCEDURE DIVISION USING L-LEG L-ARG RETURNING L-RET.
       DECLARATIVES.
       D-NR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NF.
       D-NR-P.
           DISPLAY "I" L-LEG "-R-USE=" FS.
           GOBACK.
       END DECLARATIVES.
       R-MAIN SECTION.
       R-1.
           MOVE "Y" TO L-ARG-1.
           MOVE "Y" TO L-RET.
           OPEN INPUT NF.
           DISPLAY "I" L-LEG "-R-AFTER-OPEN".
           EXIT METHOD.
       END METHOD FAILR.
       END OBJECT.
       END CLASS PB1177IC.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1177ID INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NF ASSIGN TO "pb1177i-absent3.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  NF.
       01  NF-REC PIC X.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       METHOD-ID. NEW OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING LK.
       DECLARATIVES.
       D-NN SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NF.
       D-NN-P.
           DISPLAY "I6-NEW-USE=" FS.
           GOBACK.
       END DECLARATIVES.
       N-MAIN SECTION.
       N-1.
           INVOKE SUPER "NEW" RETURNING LK.
           OPEN INPUT NF.
           DISPLAY "I6-NEW-AFTER-OPEN".
       END METHOD NEW.
       END FACTORY.
       END CLASS PB1177ID.
      *>--- test
      *> id: pb1177_method_sort_use_not_normal
      *> rules: [GR-14.9.40.4-17]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB1177 - 14.9.40.4 GR17 in a METHOD: a USE procedure of
      *> the method, invoked by an OPEN in the SORT's input procedure,
      *> ends in RESUME AT NEXT STATEMENT, so it does not complete
      *> normally (14.6.13.1.2 1)) and the SORT is terminated: the input
      *> procedure stops at the OPEN, the output procedure never runs,
      *> and control goes to the end of the SORT (=> M-AFTER). The
      *> second INVOKE proves the sort file was released.
      *> EXPECTED (computed from the rules, not from a run):
      *>    M-USE=35 / M-AFTER, twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1177M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1177MC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE OBJECT REFERENCE PB1177MC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1177MC "NEW" RETURNING T.
           INVOKE T "DOIT".
           INVOKE T "DOIT".
           GOBACK.
       END PROGRAM PB1177M.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1177MC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NF ASSIGN TO "pb1177m-absent.dat"
               FILE STATUS IS FS.
           SELECT SWK ASSIGN TO "pb1177m-sort-wk.dat".
       DATA DIVISION.
       FILE SECTION.
       FD NF.
       01 NF-REC PIC X.
       SD SWK.
       01 SW-REC PIC X.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 EOFF PIC X.
       PROCEDURE DIVISION.
       METHOD-ID. DOIT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-NF SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NF.
       D-NF-P.
           DISPLAY "M-USE=" FS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           SORT SWK ON ASCENDING KEY SW-REC
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P.
           DISPLAY "M-AFTER".
           GO TO M-END.
       IN-P.
           MOVE "B" TO SW-REC.
           RELEASE SW-REC.
           OPEN INPUT NF.
           DISPLAY "M-IN-AFTER-OPEN".
       OUT-P.
           MOVE "N" TO EOFF.
           PERFORM UNTIL EOFF = "Y"
               RETURN SWK AT END MOVE "Y" TO EOFF
                   NOT AT END DISPLAY "M-OUT=" SW-REC
               END-RETURN
           END-PERFORM.
       M-END.
           EXIT METHOD.
       END METHOD DOIT.
       END OBJECT.
       END CLASS PB1177MC.
      *>--- test
      *> id: pb1177_sort_called_goback_ec_free
      *> rules: [GR-14.9.40.4-17]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB1177 - 14.9.40.4 GR17 for a CALLed program's USE
      *> procedure that ends in GOBACK, in a compilation group that uses
      *> no exception-condition feature at all (no RESUME, no >>TURN):
      *> 14.6.13.1.2 1) makes the GOBACK a completion that is not
      *> normal, GR10 puts the CALLed program in the input procedure's
      *> range, so the SORT is terminated once the CALL has returned.
      *> 14.2.3 GR8: what the program stored through its BY REFERENCE
      *> formal is the activator's.
      *> EXPECTED (computed from the rules, not from a run):
      *>    E-SUB-USE=35 / E-ARG=Y / E-AFTER (no E-IN-AFTER-CALL, no
      *>    E-OUT lines), then the control SORT: E-OUT=A / E-OUT=B /
      *>    E-AFTER2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1177E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb1177e-sort-wk.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SW-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W-EOF PIC X.
       01  W-ARG PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "N" TO W-ARG.
           SORT SW ON ASCENDING KEY SW-REC
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P.
           DISPLAY "E-ARG=" W-ARG.
           DISPLAY "E-AFTER".
           SORT SW ON ASCENDING KEY SW-REC
               INPUT PROCEDURE IS IN-PLAIN
               OUTPUT PROCEDURE IS OUT-P.
           DISPLAY "E-AFTER2".
           GOBACK.
       IN-P.
           MOVE "B" TO SW-REC.
           RELEASE SW-REC.
           CALL "PB1177ES" USING W-ARG.
           DISPLAY "E-IN-AFTER-CALL".
           MOVE "A" TO SW-REC.
           RELEASE SW-REC.
       IN-PLAIN.
           MOVE "B" TO SW-REC.
           RELEASE SW-REC.
           MOVE "A" TO SW-REC.
           RELEASE SW-REC.
       OUT-P.
           MOVE "N" TO W-EOF.
           PERFORM UNTIL W-EOF = "Y"
               RETURN SW AT END MOVE "Y" TO W-EOF
                   NOT AT END DISPLAY "E-OUT=" SW-REC
               END-RETURN
           END-PERFORM.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1177ES.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NF ASSIGN TO "pb1177e-absent.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  NF.
       01  NF-REC PIC X.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       LINKAGE SECTION.
       01  L-ARG PIC X.
       PROCEDURE DIVISION USING L-ARG.
       DECLARATIVES.
       D-NF SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NF.
       D-NF-P.
           DISPLAY "E-SUB-USE=" FS.
           GOBACK.
       END DECLARATIVES.
       S-MAIN SECTION.
       S-1.
           MOVE "Y" TO L-ARG.
           OPEN INPUT NF.
           DISPLAY "E-SUB-AFTER-OPEN".
           GOBACK.
       END PROGRAM PB1177ES.
       END PROGRAM PB1177E.
      *>--- test
      *> id: pb1177_sort_called_use_not_normal
      *> rules: [GR-14.9.40.4-17]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB1177 - 14.9.40.4 GR17 for a USE procedure of ANOTHER
      *> runtime element: "If a USE procedure invoked while a format 1
      *> SORT statement is active does not complete normally, the SORT
      *> statement is terminated." (pb1177_sort_procedure_use_not_normal
      *> pins the SORT's own USE procedures, pb1177_invoke_sort_use_
      *> not_normal a method INVOKEd from the range.)
      *>
      *> THE RULES, LINE BY LINE:
      *>  . 14.9.40.4 GR10 / GR13: the range of the input (output)
      *>    procedure "includes all statements that are executed as the
      *>    result of a transfer of control in the range ..., as well as
      *>    all statements in declarative procedures that are executed
      *>    as a result of the execution of statements in the range" -
      *>    a CALLed program and the USE procedures its statements
      *>    invoke run while the SORT is active.
      *>  . 14.6.13.1.2 1): a declarative does not complete normally
      *>    when "An EXIT PROGRAM, GOBACK, RESUME, or STOP statement
      *>    ... is executed, or a fatal exception occurs within the
      *>    scope of the declarative". 14.9.33.4 GR1 makes a RESUME in
      *>    the scope of a global declarative a CONTINUE - executed all
      *>    the same.
      *>  . GR17 then terminates the SORT: nothing more of its range -
      *>    the rest of the CALLed program, the input procedure, the
      *>    sequence phase, the output procedure - runs, and control
      *>    goes to the end of the SORT statement (=> Ln-AFTER).
      *>  . 14.2.3 GR8: a BY REFERENCE formal "occupies the same
      *>    storage area as the argument", so what the CALLed program
      *>    stored before the failing OPEN is the activator's
      *>    (=> Ln-ARG=Y).
      *>  . DETERMINATION (docs/CONFORMANCE.md 3, kb/Work PB1177): the
      *>    CALLed program's RESUME AT procedure-name names a procedure
      *>    of an activation the termination has ended, so it is not
      *>    taken (L2); a GOBACK in its USE procedure returns to the
      *>    activator, and the SORT is terminated there (L4).
      *>
      *> THE LEGS (the expected output is computed from the rules
      *> above, not from a run):
      *>  L0  control - the CALLed program's USE procedure completes
      *>      normally: L0-SUB-USE=35 L0-SUB-AFTER-OPEN L0-IN-AFTER-CALL
      *>      L0-OUT=A L0-OUT=B L0-ARG=Y L0-AFTER.
      *>  L1  input procedure, RESUME AT NEXT STATEMENT => L1-SUB-USE=35
      *>      L1-ARG=Y L1-AFTER.
      *>  L2  input procedure, RESUME AT procedure-name => L2-SUB-USE=35
      *>      L2-ARG=Y L2-AFTER (never L2-SUB-LANDED).
      *>  L3  output procedure, RESUME AT NEXT STATEMENT => L3-OUT=A
      *>      L3-SUB-USE=35 L3-ARG=Y L3-AFTER.
      *>  L4  input procedure, GOBACK => L4-SUB-USE=35 L4-ARG=Y
      *>      L4-AFTER.
      *>  L5  an INITIAL program (twice): L5-INI-OPEN=00 L5-INI-USE=35
      *>      L5-AFTER - its activation ended with the SORT's range, and
      *>      the next activation opens the same file again
      *>      (14.9.18.4 GR2 closed it).
      *>  L6  the containing program's GLOBAL USE procedure, for a
      *>      contained program's SORT with no declaratives of its own
      *>      (14.9.49.4 GR4 b)) => L6-G-USE=35 L6-G-END L6-AFTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1177X.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb1177x-sort-wk.dat".
           SELECT NG ASSIGN TO "pb1177x-absent-g.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FSG.
           SELECT NX ASSIGN TO "pb1177x-absent-x.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SW-REC.
           05 SW-KEY PIC X.
       FD  NG IS GLOBAL.
       01  NG-REC PIC X.
       FD  NX.
       01  NX-REC PIC X.
       WORKING-STORAGE SECTION.
       01  FSG PIC XX IS GLOBAL.
       01  W-EOF PIC X.
       01  W-LEG PIC 9.
       01  W-ARG.
           05 W-ARG-1 PIC X.
           05 W-ARG-N PIC 9(3) COMP.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-G SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON NG.
       D-G-P.
           DISPLAY "L6-G-USE=" FSG.
           PERFORM D-X-P.
           DISPLAY "L6-G-END".
       D-X SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NX.
       D-X-P.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           PERFORM RUN-LEG VARYING W-LEG FROM 0 BY 1 UNTIL W-LEG > 5.
           MOVE 5 TO W-LEG.
           PERFORM RUN-LEG.
           CALL "PB1177XG".
           GOBACK.
       RUN-LEG.
           MOVE "N" TO W-ARG-1.
           EVALUATE W-LEG
             WHEN 3
               SORT SW ON ASCENDING KEY SW-KEY
                   INPUT PROCEDURE IS IN-PLAIN
                   OUTPUT PROCEDURE IS OUT-CALL
             WHEN 5
               SORT SW ON ASCENDING KEY SW-KEY
                   INPUT PROCEDURE IS IN-INI
                   OUTPUT PROCEDURE IS OUT-P
             WHEN OTHER
               SORT SW ON ASCENDING KEY SW-KEY
                   INPUT PROCEDURE IS IN-CALL
                   OUTPUT PROCEDURE IS OUT-P
           END-EVALUATE.
           IF W-LEG NOT = 5
               DISPLAY "L" W-LEG "-ARG=" W-ARG-1
           END-IF.
           DISPLAY "L" W-LEG "-AFTER".
       IN-CALL.
           MOVE "B" TO SW-REC.
           RELEASE SW-REC.
           CALL "PB1177XS" USING W-LEG W-ARG.
           DISPLAY "L" W-LEG "-IN-AFTER-CALL".
           MOVE "A" TO SW-REC.
           RELEASE SW-REC.
       IN-PLAIN.
           MOVE "B" TO SW-REC.
           RELEASE SW-REC.
           MOVE "A" TO SW-REC.
           RELEASE SW-REC.
       IN-INI.
           MOVE "B" TO SW-REC.
           RELEASE SW-REC.
           CALL "PB1177XI".
           DISPLAY "L5-IN-AFTER-CALL".
       OUT-P.
           MOVE "N" TO W-EOF.
           PERFORM UNTIL W-EOF = "Y"
               RETURN SW AT END MOVE "Y" TO W-EOF
                   NOT AT END DISPLAY "L" W-LEG "-OUT=" SW-KEY
               END-RETURN
           END-PERFORM.
       OUT-CALL.
           RETURN SW AT END CONTINUE
               NOT AT END DISPLAY "L" W-LEG "-OUT=" SW-KEY
           END-RETURN.
           CALL "PB1177XS" USING W-LEG W-ARG.
           DISPLAY "L" W-LEG "-OUT-AFTER-CALL".
           RETURN SW AT END CONTINUE
               NOT AT END DISPLAY "L" W-LEG "-OUT=" SW-KEY
           END-RETURN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1177XS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NF ASSIGN TO "pb1177x-absent-s.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  NF.
       01  NF-REC PIC X.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       LINKAGE SECTION.
       01  L-LEG PIC 9.
       01  L-ARG.
           05 L-ARG-1 PIC X.
           05 L-ARG-N PIC 9(3) COMP.
       PROCEDURE DIVISION USING L-LEG L-ARG.
       DECLARATIVES.
       D-NF SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NF.
       D-NF-P.
           DISPLAY "L" L-LEG "-SUB-USE=" FS.
           EVALUATE L-LEG
             WHEN 1
             WHEN 3
               RESUME AT NEXT STATEMENT
             WHEN 2
               RESUME AT S-LANDED
             WHEN 4
               GOBACK
           END-EVALUATE.
       END DECLARATIVES.
       S-MAIN SECTION.
       S-1.
           MOVE "Y" TO L-ARG-1.
           OPEN INPUT NF.
           DISPLAY "L" L-LEG "-SUB-AFTER-OPEN".
           GOBACK.
       S-LANDED.
           DISPLAY "L" L-LEG "-SUB-LANDED".
           GOBACK.
       END PROGRAM PB1177XS.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1177XI IS INITIAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OKF ASSIGN TO "pb1177x-initial.tmp"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS-OK.
           SELECT NF5 ASSIGN TO "pb1177x-absent-5.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS5.
       DATA DIVISION.
       FILE SECTION.
       FD  OKF.
       01  OKF-REC PIC X.
       FD  NF5.
       01  NF5-REC PIC X.
       WORKING-STORAGE SECTION.
       01  FS-OK PIC XX.
       01  FS5 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-5 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NF5.
       D-5-P.
           DISPLAY "L5-INI-USE=" FS5.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       I-MAIN SECTION.
       I-1.
           OPEN OUTPUT OKF.
           DISPLAY "L5-INI-OPEN=" FS-OK.
           OPEN INPUT NF5.
           DISPLAY "L5-INI-AFTER-OPEN".
           CLOSE OKF.
           GOBACK.
       END PROGRAM PB1177XI.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1177XG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SG ASSIGN TO "pb1177x-sort-g.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SG.
       01  SG-REC PIC X.
       WORKING-STORAGE SECTION.
       01  G-EOF PIC X.
       PROCEDURE DIVISION.
       G-1.
           SORT SG ON ASCENDING KEY SG-REC
               INPUT PROCEDURE IS G-IN
               OUTPUT PROCEDURE IS G-OUT.
           DISPLAY "L6-AFTER".
           GOBACK.
       G-IN.
           MOVE "B" TO SG-REC.
           RELEASE SG-REC.
           OPEN INPUT NG.
           DISPLAY "L6-IN-AFTER-OPEN".
       G-OUT.
           MOVE "N" TO G-EOF.
           PERFORM UNTIL G-EOF = "Y"
               RETURN SG AT END MOVE "Y" TO G-EOF
                   NOT AT END DISPLAY "L6-OUT=" SG-REC
               END-RETURN
           END-PERFORM.
       END PROGRAM PB1177XG.
       END PROGRAM PB1177X.
      *>--- test
      *> id: pb1177_sort_procedure_use_not_normal
      *> rules: [GR-14.9.40.4-17]
      *> accept: [2002]
      *> portable: unverified
      *>---
       >>TURN EC-BOUND-SUBSCRIPT EC-SORT-MERGE-ACTIVE CHECKING ON
      *> kb/Work PB1177 - 14.9.40.4 GR17: "If a USE procedure invoked
      *> while a format 1 SORT statement is active does not complete
      *> normally, the SORT statement is terminated." - for a USE
      *> procedure invoked by a statement OF THE INPUT OR OUTPUT
      *> PROCEDURE (pb367b_sort_use_not_normal pins the implicit
      *> USING/GIVING transfer).
      *>
      *> THE RULES, LINE BY LINE:
      *>  . 14.9.40.4 GR10 / GR13: the range of the input (output)
      *>    procedure "includes all statements in declarative
      *>    procedures that are executed as a result of the execution
      *>    of statements in the range" - a USE procedure an OPEN in
      *>    the procedure invokes runs while the SORT is active.
      *>  . 14.6.13.1.2 1): a declarative does not complete normally
      *>    when "An EXIT PROGRAM, GOBACK, RESUME, or STOP statement
      *>    ... is executed, or a fatal exception occurs within the
      *>    scope of the declarative".
      *>  . GR17 then terminates the SORT: nothing more of its input
      *>    procedure, sequence phase or output procedure runs.
      *>    14.9.33.4 GR2 a) puts RESUME AT NEXT STATEMENT's landing
      *>    after the raising statement "unless general rules
      *>    associated with the applicable statement specify
      *>    otherwise"; GR17 is that rule - a statement inside a
      *>    terminated SORT's procedure has no next statement to run,
      *>    so control goes to the end of the SORT (=> Ln-AFTER).
      *>  . 14.9.33.4 GR3: RESUME AT procedure-name is a GO TO; the
      *>    SORT is terminated first, so the next SORT is not one
      *>    "executed within the range" of this one (GR10 -
      *>    EC-SORT-MERGE-ACTIVE is checked ON above and stays quiet).
      *>
      *> THE LEGS (the expected output is computed from the rules
      *> above, not from a run):
      *>  L0  control - the USE procedure completes normally: the SORT
      *>      goes on => L0-USE-OK=35 L0-IN-AFTER-OPEN L0-OUT=A L0-OUT=B
      *>      L0-AFTER.
      *>  L1  input procedure, RESUME AT NEXT STATEMENT => L1-USE-IN=35
      *>      L1-AFTER (no L1-IN-AFTER-OPEN, no output procedure).
      *>  L2  input procedure, RESUME AT L2-LANDED => L2-USE-RP=35
      *>      L2-LANDED, never L2-NOT-REACHED.
      *>  L3  output procedure, after one RETURN => L3-OUT=A
      *>      L3-USE-IN=35 L3-AFTER (no L3-OUT-AFTER-OPEN, no B).
      *>  L4  a fall-off that is not normal: the GLOBAL declarative
      *>      PERFORMs a paragraph whose RESUME 14.9.33.4 GR1 makes a
      *>      CONTINUE => L4-USE-G-START L4-USE-RES L4-USE-RES-AFTER
      *>      L4-USE-G-END L4-AFTER.
      *>  L5  the fatal EC-BOUND-SUBSCRIPT inside D-F selects D-SUB,
      *>      itself a USE procedure invoked while the SORT is active;
      *>      its RESUME terminates the SORT there => L5-USE-F-START
      *>      L5-USE-SUB L5-AFTER (no L5-USE-F-END).
      *>  L6  MERGE has no GR17 (14.9.24.4): the output procedure's
      *>      OPEN is the applicable statement (14.9.33.4 GR2 a) 1.)
      *>      and the MERGE goes on => L6-OUT=A L6-USE-IN=35
      *>      L6-OUT-AFTER-OPEN L6-OUT=B L6-AFTER.
      *>  L7  the sort file is usable again => L7-OUT=Z, then DONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1177SRT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NF-IN ASSIGN TO "pb1177-absent-in.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS-IN.
           SELECT NF-RP ASSIGN TO "pb1177-absent-rp.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS-RP.
           SELECT NF-OK ASSIGN TO "pb1177-absent-ok.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS-OK.
           SELECT NF-G ASSIGN TO "pb1177-absent-g.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS-G.
           SELECT NF-F ASSIGN TO "pb1177-absent-f.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS-F.
           SELECT NF-X ASSIGN TO "pb1177-absent-x.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS-X.
           SELECT SRC-A ASSIGN TO "pb1177a.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS SA-ST.
           SELECT SRC-B ASSIGN TO "pb1177b.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS SB-ST.
           SELECT SW-FILE ASSIGN TO "pb1177w.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  NF-IN.
       01  NF-IN-REC PIC X.
       FD  NF-RP.
       01  NF-RP-REC PIC X.
       FD  NF-OK.
       01  NF-OK-REC PIC X.
       FD  NF-G.
       01  NF-G-REC PIC X.
       FD  NF-F.
       01  NF-F-REC PIC X.
       FD  NF-X.
       01  NF-X-REC PIC X.
       FD  SRC-A.
       01  SA-REC PIC X.
       FD  SRC-B.
       01  SB-REC PIC X.
       SD  SW-FILE.
       01  SW-REC.
           05  SW-KEY PIC X.
       WORKING-STORAGE SECTION.
       01  FS-IN PIC XX.
       01  FS-RP PIC XX.
       01  FS-OK PIC XX.
       01  FS-G PIC XX.
       01  FS-F PIC XX.
       01  FS-X PIC XX.
       01  SA-ST PIC XX.
       01  SB-ST PIC XX.
       01  LEG PIC XX.
       01  W-EOF PIC X.
       01  WS-N PIC 9 VALUE 9.
       01  WS-TBL.
           05  WS-T PIC X OCCURS 3 TIMES VALUE "Q".
       01  WS-X PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-IN SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NF-IN.
       D-IN-P.
           DISPLAY LEG "-USE-IN=" FS-IN.
           RESUME AT NEXT STATEMENT.
       D-RP SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NF-RP.
       D-RP-P.
           DISPLAY LEG "-USE-RP=" FS-RP.
           RESUME AT L2-LANDED.
       D-OK SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NF-OK.
       D-OK-P.
           DISPLAY LEG "-USE-OK=" FS-OK.
       D-G SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON NF-G.
       D-G-P.
           DISPLAY LEG "-USE-G-START".
           PERFORM D-RES-P.
           DISPLAY LEG "-USE-G-END".
       D-RES SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NF-X.
       D-RES-P.
           DISPLAY LEG "-USE-RES".
           RESUME AT NEXT STATEMENT.
           DISPLAY LEG "-USE-RES-AFTER".
       D-F SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NF-F.
       D-F-P.
           DISPLAY LEG "-USE-F-START".
           MOVE WS-T (WS-N) TO WS-X.
           DISPLAY LEG "-USE-F-END".
       D-SUB SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       D-SUB-P.
           DISPLAY LEG "-USE-SUB".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       L0.
           MOVE "L0" TO LEG.
           SORT SW-FILE ON ASCENDING KEY SW-KEY
               INPUT PROCEDURE IS IN-OK
               OUTPUT PROCEDURE IS OUT-ALL.
           DISPLAY "L0-AFTER".
       L1.
           MOVE "L1" TO LEG.
           SORT SW-FILE ON ASCENDING KEY SW-KEY
               INPUT PROCEDURE IS IN-RESUME-NEXT
               OUTPUT PROCEDURE IS OUT-ALL.
           DISPLAY "L1-AFTER".
       L2.
           MOVE "L2" TO LEG.
           SORT SW-FILE ON ASCENDING KEY SW-KEY
               INPUT PROCEDURE IS IN-RESUME-AT
               OUTPUT PROCEDURE IS OUT-ALL.
           DISPLAY "L2-NOT-REACHED".
       L2-LANDED.
           DISPLAY "L2-LANDED".
       L3.
           MOVE "L3" TO LEG.
           SORT SW-FILE ON ASCENDING KEY SW-KEY
               INPUT PROCEDURE IS IN-AB
               OUTPUT PROCEDURE IS OUT-RESUME-NEXT.
           DISPLAY "L3-AFTER".
       L4.
           MOVE "L4" TO LEG.
           SORT SW-FILE ON ASCENDING KEY SW-KEY
               INPUT PROCEDURE IS IN-GLOBAL
               OUTPUT PROCEDURE IS OUT-ALL.
           DISPLAY "L4-AFTER".
       L5.
           MOVE "L5" TO LEG.
           SORT SW-FILE ON ASCENDING KEY SW-KEY
               INPUT PROCEDURE IS IN-FATAL
               OUTPUT PROCEDURE IS OUT-ALL.
           DISPLAY "L5-AFTER".
       L6.
           MOVE "L6" TO LEG.
           OPEN OUTPUT SRC-A.
           MOVE "A" TO SA-REC.
           WRITE SA-REC.
           CLOSE SRC-A.
           OPEN OUTPUT SRC-B.
           MOVE "B" TO SB-REC.
           WRITE SB-REC.
           CLOSE SRC-B.
           MERGE SW-FILE ON ASCENDING KEY SW-KEY
               USING SRC-A SRC-B
               OUTPUT PROCEDURE IS OUT-RESUME-NEXT.
           DISPLAY "L6-AFTER".
       L7.
           MOVE "L7" TO LEG.
           SORT SW-FILE ON ASCENDING KEY SW-KEY
               INPUT PROCEDURE IS IN-Z
               OUTPUT PROCEDURE IS OUT-ALL.
           DISPLAY "DONE".
           GOBACK.
       IN-OK-S SECTION.
       IN-OK.
           MOVE "B" TO SW-REC.
           RELEASE SW-REC.
           OPEN INPUT NF-OK.
           DISPLAY LEG "-IN-AFTER-OPEN".
           MOVE "A" TO SW-REC.
           RELEASE SW-REC.
       IN-RESUME-NEXT-S SECTION.
       IN-RESUME-NEXT.
           MOVE "B" TO SW-REC.
           RELEASE SW-REC.
           OPEN INPUT NF-IN.
           DISPLAY LEG "-IN-AFTER-OPEN".
           MOVE "A" TO SW-REC.
           RELEASE SW-REC.
       IN-RESUME-AT-S SECTION.
       IN-RESUME-AT.
           MOVE "B" TO SW-REC.
           RELEASE SW-REC.
           OPEN INPUT NF-RP.
           DISPLAY LEG "-IN-AFTER-OPEN".
       IN-AB-S SECTION.
       IN-AB.
           MOVE "B" TO SW-REC.
           RELEASE SW-REC.
           MOVE "A" TO SW-REC.
           RELEASE SW-REC.
       IN-GLOBAL-S SECTION.
       IN-GLOBAL.
           MOVE "B" TO SW-REC.
           RELEASE SW-REC.
           OPEN INPUT NF-G.
           DISPLAY LEG "-IN-AFTER-OPEN".
       IN-FATAL-S SECTION.
       IN-FATAL.
           MOVE "B" TO SW-REC.
           RELEASE SW-REC.
           OPEN INPUT NF-F.
           DISPLAY LEG "-IN-AFTER-OPEN".
       IN-Z-S SECTION.
       IN-Z.
           MOVE "Z" TO SW-REC.
           RELEASE SW-REC.
       OUT-ALL-S SECTION.
       OUT-ALL.
           MOVE "N" TO W-EOF.
           PERFORM UNTIL W-EOF = "Y"
               RETURN SW-FILE
                   AT END MOVE "Y" TO W-EOF
                   NOT AT END DISPLAY LEG "-OUT=" SW-KEY
               END-RETURN
           END-PERFORM.
       OUT-RESUME-NEXT-S SECTION.
       OUT-RESUME-NEXT.
           RETURN SW-FILE
               AT END DISPLAY LEG "-OUT-AT-END"
               NOT AT END DISPLAY LEG "-OUT=" SW-KEY
           END-RETURN.
           OPEN INPUT NF-IN.
           DISPLAY LEG "-OUT-AFTER-OPEN".
           RETURN SW-FILE
               AT END DISPLAY LEG "-OUT-AT-END"
               NOT AT END DISPLAY LEG "-OUT=" SW-KEY
           END-RETURN.
       END PROGRAM PB1177SRT.
      *>--- test
      *> id: pb704_sort_duplicates_in_order_85
      *> rules: [GR-14.9.40.4-3]
      *> accept: [85, 2002]
      *>---
      *> kb/Work PB704 - `SORT ... WITH DUPLICATES IN ORDER` (ISO 14.9.40.2). ORDER is the phrase's own
      *> word, not a name: it rode `cobolWord`, and the 8.9 funnel - which screens every IDENTIFIER
      *> occurrence POSITION-BLIND - answered `'ORDER' is a reserved word ... and cannot be used as a
      *> user-defined word` at every edition from 2002 (8.9 reserves ORDER since 2002). The phrase is the
      *> ONLY way a program can demand 14.9.40.4 GR3's defined order for records equal on every key, so the
      *> workaround was a program whose result GR4 leaves UNDEFINED. ORDER is now a lexer token with a
      *> cobol-words.json nameSlot row (the FORMAT precedent), so the phrase parses at every edition and
      *> `01 ORDER PIC X.` still draws COBOL0901 at 2002+.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *>   14.9.40.4 GR8 a) - ASCENDING, so the record with the LOWER key is returned first: every A
      *>                      before every B.
      *>   14.9.40.4 GR3 b) - among records whose key data items are all equal, the order of return is
      *>                      "the order in which these records are released by an input procedure".
      *>                      IN-PROC releases B1 A1 B2 A2 B3 A3, so the A group returns A1 A2 A3 and the
      *>                      B group B1 B2 B3.
      *> Hence OUT=A1 A2 A3 B1 B2 B3, then DONE. Without the DUPLICATES phrase GR4 makes that order
      *> undefined, which is exactly what this phrase buys and what the rejection took away.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB704DUP85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S-FILE ASSIGN TO "pb704dup85.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  S-FILE.
       01  S-REC.
           05  S-KEY PIC X.
           05  S-TAG PIC X.
       WORKING-STORAGE SECTION.
       01  W-I   PIC 9 VALUE 0.
       01  W-EOF PIC X VALUE "N".
       01  W-SRC.
           05  FILLER PIC XX VALUE "B1".
           05  FILLER PIC XX VALUE "A1".
           05  FILLER PIC XX VALUE "B2".
           05  FILLER PIC XX VALUE "A2".
           05  FILLER PIC XX VALUE "B3".
           05  FILLER PIC XX VALUE "A3".
       01  W-SRC-R REDEFINES W-SRC.
           05  W-PAIR PIC XX OCCURS 6 TIMES.
       PROCEDURE DIVISION.
       MAIN-SECT SECTION.
       MAIN.
           SORT S-FILE ON ASCENDING KEY S-KEY
               WITH DUPLICATES IN ORDER
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           DISPLAY "DONE".
           EXIT PROGRAM.
       IN-PROC SECTION.
       IN-P.
           PERFORM VARYING W-I FROM 1 BY 1 UNTIL W-I > 6
               MOVE W-PAIR (W-I) TO S-REC
               RELEASE S-REC
           END-PERFORM.
       OUT-PROC SECTION.
       OUT-P.
           PERFORM UNTIL W-EOF = "Y"
               RETURN S-FILE AT END MOVE "Y" TO W-EOF
                   NOT AT END DISPLAY "OUT=" S-REC
               END-RETURN
           END-PERFORM.
       END PROGRAM PB704DUP85.
      *>--- test
      *> id: pb5188-sort-merge-key-index-data-item
      *> rules: [SR-13.18.60.3-10, SR-14.9.40.3-6, SR-14.9.24.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5188. §2023:13.18.60.3 SR10: "An index data item may be referenced explicitly only in a SEARCH
      *> or SET statement, a relation condition, an intrinsic function argument, an inline method invocation
      *> argument, the USING phrase of a procedure division header, or the USING phrase of a CALL or INVOKE
      *> statement." A KEY phrase references its key data item explicitly and is none of them, so the SORT key
      *> and the MERGE key SK, an index data item, are each refused (COBOL1757). §1985:VI.5.14.3 SR5's shorter
      *> list names no key either, so the refusal holds at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5188K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB5188K1".
           SELECT F2 ASSIGN TO "PB5188K2".
           SELECT F3 ASSIGN TO "PB5188K3".
           SELECT S1 ASSIGN TO "PB5188KS".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(12).
       FD  F2.
       01  R2 PIC X(12).
       FD  F3.
       01  R3 PIC X(12).
       SD  S1.
       01  SR.
           05  SK USAGE INDEX.
           05  SD1 PIC X(4).
       PROCEDURE DIVISION.
       P1.
           SORT S1 ASCENDING KEY SK USING F1 GIVING F3.
           MERGE S1 ASCENDING KEY SK USING F1 F2 GIVING F3.
           STOP RUN.
      *>--- test
      *> id: pb5276-sort-giving-same-record-area-85
      *> rules: [SR-14.9.40.3-10]
      *> portable: unverified
      *>---
      *> kb/Work PB5276. §1985:XI.4.4.3 SR9: "File-names associated with
      *>   the GIVING phrase may not be specified in the same SAME
      *>   clause", and SAME RECORD AREA is a SAME clause of the 1985
      *>   format (§1985:VII.2.13.2). OUT1 and OUT2 are the GIVING files
      *>   of the SORT and are named in one SAME RECORD AREA clause.
      *>   Expected: COBOL1757 at 85. Fails if only SAME AREA is asked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5276R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "P5276I1".
           SELECT IN2 ASSIGN TO "P5276I2".
           SELECT OUT1 ASSIGN TO "P5276O1".
           SELECT OUT2 ASSIGN TO "P5276O2".
           SELECT SW ASSIGN TO "P5276SW".
       I-O-CONTROL.
           SAME RECORD AREA FOR OUT1 OUT2.
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC PIC X(4).
       FD  IN2.
       01  IN2-REC PIC X(4).
       FD  OUT1.
       01  OUT1-REC PIC X(4).
       FD  OUT2.
       01  OUT2-REC PIC X(4).
       SD  SW.
       01  SW-REC.
           05  SK PIC X(4).
       WORKING-STORAGE SECTION.
       01  EOF1 PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN1 IN2.
           MOVE "CCCC" TO IN1-REC. WRITE IN1-REC.
           MOVE "AAAA" TO IN1-REC. WRITE IN1-REC.
           MOVE "BBBB" TO IN2-REC. WRITE IN2-REC.
           CLOSE IN1 IN2.
           SORT SW ON ASCENDING KEY SK USING IN1 IN2 GIVING OUT1 OUT2.
           OPEN INPUT OUT2.
           PERFORM UNTIL EOF1 = "Y"
              READ OUT2 AT END MOVE "Y" TO EOF1
                 NOT AT END DISPLAY OUT2-REC END-READ
           END-PERFORM.
           CLOSE OUT2.
           STOP RUN.
      *>--- test
      *> id: pb5276_sort_giving_same_record_area_2023
      *> rules: [SR-14.9.40.3-10]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5276. §2023:14.9.40.3 SR10 bars the GIVING files of
      *>   one SORT only from the same SAME AREA clause ("File-names
      *>   associated with the GIVING phrase shall not be specified in
      *>   the same SAME AREA clause"), so two of them may share a SAME
      *>   RECORD AREA clause. Each GIVING file receives the whole sorted
      *>   result; OUT2 is read back: AAAA BBBB CCCC. The same program
      *>   is refused at 85 (pb5276-sort-giving-same-record-area-85).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5276X.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "P5276I1".
           SELECT IN2 ASSIGN TO "P5276I2".
           SELECT OUT1 ASSIGN TO "P5276O1".
           SELECT OUT2 ASSIGN TO "P5276O2".
           SELECT SW ASSIGN TO "P5276SW".
       I-O-CONTROL.
           SAME RECORD AREA FOR OUT1 OUT2.
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC PIC X(4).
       FD  IN2.
       01  IN2-REC PIC X(4).
       FD  OUT1.
       01  OUT1-REC PIC X(4).
       FD  OUT2.
       01  OUT2-REC PIC X(4).
       SD  SW.
       01  SW-REC.
           05  SK PIC X(4).
       WORKING-STORAGE SECTION.
       01  EOF1 PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN1 IN2.
           MOVE "CCCC" TO IN1-REC. WRITE IN1-REC.
           MOVE "AAAA" TO IN1-REC. WRITE IN1-REC.
           MOVE "BBBB" TO IN2-REC. WRITE IN2-REC.
           CLOSE IN1 IN2.
           SORT SW ON ASCENDING KEY SK USING IN1 IN2 GIVING OUT1 OUT2.
           OPEN INPUT OUT2.
           PERFORM UNTIL EOF1 = "Y"
              READ OUT2 AT END MOVE "Y" TO EOF1
                 NOT AT END DISPLAY OUT2-REC END-READ
           END-PERFORM.
           CLOSE OUT2.
           GOBACK.
       END PROGRAM PB5276X.
      *>--- test
      *> id: pb1154-file-sort-in-f3
      *> rules: [SR-14.9.40.3-3]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.40.3 SR3 — "A SORT statement shall not appear in
      *> imperative-statement-1 of an exception-checking PERFORM statement, in an
      *> input or output procedure, or in a declarative procedure." Printed under
      *> the FORMAT 1 (file) SORT heading; this is the file format.
      *>   cite.py: OK  §2023:14.9.40.3 SR3  (Syntax rules)
      *> The statement is the only violation; the program is otherwise legal.
      *> Expected: COBOL1617, positioned at the offending statement (kb/Work PB1154).
      *> ONLY 2023 is named: the exception-checking PERFORM is new in
      *> COBOL-2023 (Annex E.3.3 item 36).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1154J.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb1154j1.dat"
               ORGANIZATION LINE SEQUENTIAL.
           SELECT F2 ASSIGN TO "pb1154j2.dat"
               ORGANIZATION LINE SEQUENTIAL.
           SELECT SF ASSIGN TO "pb1154js.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       SD SF.
       01 SR.
          05 SK PIC X(4).
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               SORT SF ASCENDING KEY SK USING F1 GIVING F2
           WHEN EC-I-O
               DISPLAY "A"
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: l1c29-sort-file-not-sd
      *> rules: [SR-14.9.40.3-4]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.40.3 SR4 — SORT file-name-1 described by an FD, not an SD
      *> Rule: "File-name-1 shall be described in a sort-merge file
      *> description entry in the data division."
      *> cite.py --check 14.9.40.3 "File-name-1 shall be described in a
      *>   sort-merge file description entry in the data division"
      *>   -> OK  §2023:14.9.40.3 SR4  (Syntax rules)
      *> WF is a sequential FD. Everything else is legal: the key WK is in
      *> WF's record (SR6 a), UF/GF are FDs (SR8), all records are 4
      *> character positions (SR5/SR11), and the program declares an SD
      *> that it simply does not name. Only SR4 is violated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C29G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT UF ASSIGN TO "L1C29GI.DAT".
           SELECT GF ASSIGN TO "L1C29GO.DAT".
           SELECT WF ASSIGN TO "L1C29GW.DAT".
           SELECT SF ASSIGN TO "L1C29GS.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  UF.
       01  UF-REC PIC X(4).
       FD  GF.
       01  GF-REC PIC X(4).
       FD  WF.
       01  WR.
           05 WK PIC X(1).
           05 WV PIC X(3).
       SD  SF.
       01  SR PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT WF ON ASCENDING KEY WK
               USING UF
               GIVING GF.
           STOP RUN.
      *>--- test
      *> id: l1c29_sort_through_thru_equivalent
      *> rules: [SR-14.9.40.3-7, 1985-SR-XI.4.4.3-5]
      *> accept: [85]
      *>---
      *> ISO §2023:14.9.40.3 SR7 — THROUGH and THRU name the same SORT procedure range
      *> Rule (§2023:14.9.40.3 SR7): "The words THROUGH and THRU are equivalent."
      *> cite.py --check 14.9.40.3 "The words THROUGH and THRU are equivalent"
      *>   -> OK  §2023:14.9.40.3 SR7  (Syntax rules)
      *> Format 1 (§2023:14.9.40.2) prints { THROUGH | THRU } in BOTH the INPUT
      *> PROCEDURE and the OUTPUT PROCEDURE phrase. Two SORTs over the same
      *> three-paragraph ranges: SORT 1 writes INPUT ... THROUGH and OUTPUT
      *> ... THRU; SORT 2 swaps the spellings. Each range has a MIDDLE
      *> paragraph, so a spelling that bound only the first or only the
      *> named paragraphs would drop records or the MID line.
      *> Derivation:
      *>  Input range IP-A..IP-B releases C/IPA1, D/IPM1, A/IPB1, B/IPB2
      *>  (all three paragraphs execute under either spelling, SR7).
      *>  SORT 1 ASCENDING on SK -> A B C D; OP-A returns the first
      *>  record ("S1 FIRST AIPB1"), OP-M prints "S1 MID", OP-B returns
      *>  the rest in order. SORT 2 DESCENDING -> D C B A, same shape
      *>  tagged S2. Keys are all distinct, so GR4 (undefined order of
      *>  equal keys) never applies.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C29A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "L1C29A.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SR.
           05 SK PIC X(1).
           05 SP PIC X(4).
       WORKING-STORAGE SECTION.
       01  EOF-FLAG PIC X VALUE "N".
       01  TAG      PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "S1" TO TAG.
           SORT SF ON ASCENDING KEY SK
               INPUT PROCEDURE IS IP-A THROUGH IP-B
               OUTPUT PROCEDURE IS OP-A THRU OP-B.
           MOVE "S2" TO TAG.
           SORT SF ON DESCENDING KEY SK
               INPUT PROCEDURE IS IP-A THRU IP-B
               OUTPUT PROCEDURE IS OP-A THROUGH OP-B.
           DISPLAY "END".
           EXIT PROGRAM.
       IP-A.
           MOVE "C" TO SK. MOVE "IPA1" TO SP.
           RELEASE SR.
       IP-M.
           MOVE "D" TO SK. MOVE "IPM1" TO SP.
           RELEASE SR.
       IP-B.
           MOVE "A" TO SK. MOVE "IPB1" TO SP.
           RELEASE SR.
           MOVE "B" TO SK. MOVE "IPB2" TO SP.
           RELEASE SR.
       OP-A.
           MOVE "N" TO EOF-FLAG.
           RETURN SF
               AT END MOVE "Y" TO EOF-FLAG
               NOT AT END DISPLAY TAG " FIRST " SK SP
           END-RETURN.
       OP-M.
           DISPLAY TAG " MID".
       OP-B.
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN SF
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY TAG " NEXT " SK SP
               END-RETURN
           END-PERFORM.
       END PROGRAM L1C29A.
