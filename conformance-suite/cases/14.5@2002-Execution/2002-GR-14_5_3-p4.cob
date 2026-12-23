      *>--- conformance-case
      *> id: 2002-GR-14_5_3-p4
      *> rules: [2002-GR-14.5.3-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.3: "The procedure branching statement EXIT
      *> PROGRAM causes an explicit transfer of control only when the
      *> statement is executed in a called program." The one program
      *> executes the same EXIT PROGRAM twice. Activated as the main
      *> program it is not called, so the statement transfers no
      *> control and the DISPLAY after it runs; then it calls
      *> EXITSUB, where the EXIT PROGRAM does transfer control to the
      *> caller and the DISPLAY after it is not reached.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXITMAIN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "MAIN BEFORE"
           EXIT PROGRAM.
       NEXT-PARA.
           DISPLAY "MAIN AFTER"
           CALL "EXITSUB"
           DISPLAY "MAIN END"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXITSUB.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SUB BEFORE"
           EXIT PROGRAM.
       NEXT-PARA.
           DISPLAY "SUB AFTER".
       END PROGRAM EXITSUB.
       END PROGRAM EXITMAIN.
