      *>--- conformance-case
      *> id: perform_goes_on_after_a_recursive_activation_leaves
      *> rules: [GR-14.9.28.4-1, 2014-GR-14.9.27.3-10,
      *>    2002-GR-14.8.27.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.4 GR1 (§2014:14.9.27.3 GR10, §2002:14.8.27.3
      *> GR10): the range of a PERFORM statement has the statements
      *> executed as the result of a transfer of control in it, except
      *> for that by an EXIT PROGRAM or GOBACK statement "specified in
      *> the same instance of the same source element as the PERFORM
      *> statement".
      *> Instance 1 of RECP performs P1, which calls RECP twice.
      *> Instances 2 and 3 perform the same P1 of the same source
      *> element; 2 leaves it by GOBACK, 3 by EXIT PROGRAM. Those are
      *> statements of other instances, so instance 1 is still in the
      *> range of its PERFORM: P1 goes on after each CALL, and its end
      *> returns to the PERFORM.
      *> N counts the activations, and the instances share it
      *> (working-storage); ME is the number of the instance
      *> (local-storage).
      *> Fails if the active PERFORM statements are kept for the
      *> program and not for the instance, so that the GOBACK or the
      *> EXIT PROGRAM of 2 or 3 discards the PERFORM of 1: the end of
      *> P1 then goes on into P2 (FELL INTO P2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECP IS RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       LOCAL-STORAGE SECTION.
       01  ME PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 1 TO N
           MOVE N TO ME
           PERFORM P1
           DISPLAY "AFTER PERFORM " ME
           STOP RUN.
       P1.
           DISPLAY "P1 " ME
           IF ME = "2"
               GOBACK
           END-IF
           IF ME = "3"
               EXIT PROGRAM
           END-IF
           CALL "RECP"
           DISPLAY "AFTER GOBACK " ME
           CALL "RECP"
           DISPLAY "AFTER EXIT PROGRAM " ME.
       P2.
           DISPLAY "FELL INTO P2 " ME
           STOP RUN.
       END PROGRAM RECP.
