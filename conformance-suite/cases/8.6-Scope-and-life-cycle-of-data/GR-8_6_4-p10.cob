      *>--- conformance-case
      *> id: GR-8_6_4-p10
      *> rules: [GR-8.6.4-p10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.6.4 (GR-8.6.4-p10): "Data items described in the
      *> linkage section, when specified as formal parameters or the
      *> returning item in an ..."
      *> A formal parameter keeps its argument's persistence per
      *> activation: a shared one changes the IN lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FRMM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           CALL "FRMR" USING A
           DISPLAY "MAIN " A
           CALL "FRMR" USING BY CONTENT A
           DISPLAY "MAIN " A
           STOP RUN.
       END PROGRAM FRMM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FRMR IS RECURSIVE.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  L PIC 9.
       LINKAGE SECTION.
       01  N PIC 9.
       PROCEDURE DIVISION USING N.
           IF N > 0
               COMPUTE L = N - 1
               CALL "FRMR" USING L
               DISPLAY "IN " N " " L
               SUBTRACT 1 FROM N
           END-IF
           GOBACK.
       END PROGRAM FRMR.
