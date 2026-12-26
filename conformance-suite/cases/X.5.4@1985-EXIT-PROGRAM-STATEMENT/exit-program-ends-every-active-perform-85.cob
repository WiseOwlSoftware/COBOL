      *>--- conformance-case
      *> id: exit-program-ends-every-active-perform-85
      *> rules: [1985-GR-X.5.4.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.5.4.4 GR2: "The program state of the called program is
      *> not altered except that the ends of the ranges of all PERFORM
      *> statements executed by that called program are considered to
      *> have been reached."
      *> At the first call EPS performs PA, PA performs PB, and PB
      *> executes EXIT PROGRAM while both PERFORM statements are active:
      *> PA, PB. The second call goes to PB and on through the ends of
      *> PB and PA to PC: PB, PA, PC. A compiler that keeps the inner
      *> PERFORM active returns to it from the end of PB and shows
      *> WRONG INNER; one that ends only the inner PERFORM returns from
      *> the end of PA to the outer one and shows WRONG OUTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EPM.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "EPS".
           DISPLAY "BACK 1".
           CALL "EPS".
           DISPLAY "BACK 2".
           STOP RUN.
       END PROGRAM EPM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EPS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P-START.
           ADD 1 TO CNT.
           IF CNT = 2
               GO TO PB.
           PERFORM PA.
           DISPLAY "WRONG OUTER".
           EXIT PROGRAM.
       PB.
           DISPLAY "PB".
           IF CNT = 1
               EXIT PROGRAM.
       PA.
           DISPLAY "PA".
           IF CNT = 1
               PERFORM PB
               DISPLAY "WRONG INNER".
       PC.
           DISPLAY "PC".
           EXIT PROGRAM.
       END PROGRAM EPS.
