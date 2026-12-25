*>--- conformance-case
*> id: pb163_global_local_storage
*> rules: [GR-8.4.6.2.1-2, SR-13.18.27.3-1, GR-13.18.27.4-2, FMT-13.18.27.2, GR-13.16.1-p1,
*>    2014-SR-13.18.27.2-1, FMT-13.16.2, 2014-GR-8.4.5.1-2]
*> accept: {from: 2014}
*> source-format: free
*>---
      *> kb/Work PB163 - ISO 13.18.27.3 SR1b: GLOBAL may be specified on a level-1 entry in the file,
      *> working-storage, LOCAL-STORAGE, or linkage section. The registration pass scanned WS only, so a
      *> GLOBAL LOCAL-STORAGE item was UNDEFINED in every containee (COBOL1639 on conforming source).
      *> Derived: the containee reads the container's per-activation LS through the containment bridge
      *> (13.18.27 GR2) - SEES=0007.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GLSP.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 LS-X GLOBAL PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN.
           CALL "GLSC"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GLSC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  LS-X-E PIC ZZZ9.
       PROCEDURE DIVISION.
       P.
           MOVE LS-X TO LS-X-E
           DISPLAY "SEES=" LS-X-E
           GOBACK.
       END PROGRAM GLSC.
       END PROGRAM GLSP.
