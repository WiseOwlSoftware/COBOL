      *>--- conformance-case
      *> id: perform_controls_initial_in_function_and_method
      *> rules: [GR-14.6.2.2-p5, 2014-GR-14.6.2.1.1-p5,
      *>    2002-GR-14.5.2.1.1-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:14.6.2.2 p5 (GR-14.6.2.2-p5): "Whenever
      *> an instance of a function, method, or program is activated, the
      *> control mechanisms for all PERFORM statements contained in that
      *> instance of the function, method, or program are set to their
      *> initial states and the initial program collating sequences are
      *> in effect."
      *> The same initial PERFORM controls for a recursive function and
      *> a recursive method activation.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. RECF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DEPTH PIC 9 VALUE 0.
       LOCAL-STORAGE SECTION.
       01 L PIC 9.
       01 LX PIC X.
       01 X PIC X.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
       P0.
           ADD 1 TO DEPTH
           MOVE DEPTH TO L
           MOVE L TO R LX
           IF L = 2 GO TO PA END-IF
           PERFORM PA 2 TIMES
           DISPLAY "F D1 DONE"
           GOBACK.
       PA.
           DISPLAY "F PA " LX
           IF L = 1 AND DEPTH = 1
               MOVE FUNCTION RECF TO X
               DISPLAY "F BACK " X
           END-IF.
       PB.
           DISPLAY "F PB " LX.
       END FUNCTION RECF.
       IDENTIFICATION DIVISION.
       CLASS-ID. RC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DEPTH PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 L PIC 9.
       01 LX PIC X.
       PROCEDURE DIVISION.
       P0.
           ADD 1 TO DEPTH
           MOVE DEPTH TO L
           MOVE L TO LX
           IF L = 2 GO TO PA END-IF
           PERFORM PA 2 TIMES
           DISPLAY "M D1 DONE"
           GOBACK.
       PA.
           DISPLAY "M PA " LX
           IF L = 1 AND DEPTH = 1
               INVOKE SELF "M"
               DISPLAY "M BACK"
           END-IF.
       PB.
           DISPLAY "M PB " LX.
       END METHOD M.
       END OBJECT.
       END CLASS RC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PCTLFM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION RECF
           CLASS RC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE RC.
       01 V PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE FUNCTION RECF TO V
           DISPLAY "V " V
           INVOKE RC "NEW" RETURNING O
           INVOKE O "M"
           STOP RUN.
       END PROGRAM PCTLFM.
