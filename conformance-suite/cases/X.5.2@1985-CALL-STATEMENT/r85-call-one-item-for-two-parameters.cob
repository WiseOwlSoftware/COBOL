      *>--- conformance-case
      *> id: r85-call-one-item-for-two-parameters
      *> rules: [1985-GR-X.5.2.4-13]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.5.2.4 GR13: "If the BY REFERENCE phrase is either
      *> specified or implied for a parameter, the object program
      *> operates as if the corresponding data item in the called
      *> program occupies the same storage area as the data item in the
      *> calling program." A stands for both parameters of the first
      *> CALL (BY REFERENCE is implied) and B for both of the second
      *> (it is specified). X and Y are therefore one storage area
      *> while the called program runs: what is moved to X is read in
      *> Y, before the return.
      *> Fails if the parameters are copied at the CALL and back at the
      *> return: the called program then prints Y OLD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R10ONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(3) VALUE "OLD".
       01  B PIC X(3) VALUE "OLD".
       PROCEDURE DIVISION.
       P1.
           CALL "R10ONES" USING A A.
           DISPLAY "A " A.
           CALL "R10ONES" USING BY REFERENCE B B.
           DISPLAY "B " B.
           STOP RUN.
       END PROGRAM R10ONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R10ONES.
       DATA DIVISION.
       LINKAGE SECTION.
       01  X PIC X(3).
       01  Y PIC X(3).
       PROCEDURE DIVISION USING X Y.
       P1.
           MOVE "NEW" TO X.
           DISPLAY "Y " Y.
           EXIT PROGRAM.
       END PROGRAM R10ONES.
