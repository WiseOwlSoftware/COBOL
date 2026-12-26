      *>--- conformance-case
      *> id: 2002-GR-14_5_2_1_1-p5
      *> rules: [2002-GR-14.5.2.1.1-p5, 2014-GR-14.9.27.3-10,
      *>    2014-GR-14.6.3-p7, 2014-GR-14.6.2.1.1-p5, GR-14.9.28.4-1,
      *>    GR-14.6.2.2-p5, 2002-GR-14.8.27.3-10, GR-14.9.18.4-2,
      *>    2002-GR-14.5.3-p7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.5.2.1.1 p5, §2014:14.6.2.1.1 p5, §2023:14.6.2.2 p5
      *> (state of a program), §2023:14.9.28.4 GR1: a GOBACK or EXIT
      *> PROGRAM statement in the range of a PERFORM statement takes
      *> control out of the range.
      *> The first call of SUBP leaves the performed paragraph P1 by
      *> GOBACK, that of SUBX leaves X1 by EXIT PROGRAM. The second call
      *> of each reaches the paragraph from above: the PERFORM of the
      *> first call is no longer active, so control goes on into the next
      *> paragraph (P2, X2).
      *> Fails with AFTER PERFORM if the end of the paragraph still
      *> returns to the PERFORM of the first call.
      *> M-CALLS is performed and calls SUBG, which ends in GOBACK, and
      *> SUBE, which ends in EXIT PROGRAM. The range ends only at such a
      *> statement "specified in the same instance of the same source
      *> element as the PERFORM statement" (§2014:14.9.27.3 GR10), so
      *> M-CALLS goes on after each and returns to its PERFORM. Fails if
      *> the end of a called program discards the PERFORM of its caller.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
       M-MAIN.
           CALL "SUBP"
           CALL "SUBP"
           CALL "SUBX"
           CALL "SUBX"
           PERFORM M-CALLS
           DISPLAY "BACK"
           DISPLAY "DONE"
           STOP RUN.
       M-CALLS.
           CALL "SUBG"
           DISPLAY "IN RANGE AFTER GOBACK"
           CALL "SUBE"
           DISPLAY "IN RANGE AFTER EXIT PROGRAM".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBG.
       PROCEDURE DIVISION.
       G-MAIN.
           GOBACK.
       END PROGRAM SUBG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBE.
       PROCEDURE DIVISION.
       E-MAIN.
           EXIT PROGRAM.
       END PROGRAM SUBE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       S-MAIN.
           ADD 1 TO CNT
           IF CNT = 1
               PERFORM P1
               DISPLAY "AFTER PERFORM"
               GOBACK
           END-IF.
       P1.
           IF CNT = 1
               DISPLAY "P1 FIRST"
               GOBACK
           END-IF
           DISPLAY "P1 SECOND".
       P2.
           DISPLAY "P2"
           GOBACK.
       END PROGRAM SUBP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       S-MAIN.
           ADD 1 TO CNT
           IF CNT = 1
               PERFORM X1
               DISPLAY "AFTER PERFORM"
               EXIT PROGRAM
           END-IF.
       X1.
           IF CNT = 1
               DISPLAY "X1 FIRST"
               EXIT PROGRAM
           END-IF
           DISPLAY "X1 SECOND".
       X2.
           DISPLAY "X2"
           EXIT PROGRAM.
       END PROGRAM SUBX.
       END PROGRAM MAINP.
