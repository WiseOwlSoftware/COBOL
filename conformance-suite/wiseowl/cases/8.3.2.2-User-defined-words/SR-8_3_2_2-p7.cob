      *>--- conformance-case
      *> id: SR-8_3_2_2-p7
      *> rules: [SR-8.3.2.2-p7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.2 p7: extended letters in externalized names; CALL
      *> resolves in either case (DOC-A.1-219).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DONNÉES PIC X(4) EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "SENT" TO DONNÉES
           CALL "prüfung"
           CALL "PRÜFUNG"
           STOP RUN.
       END PROGRAM XMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRÜFUNG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DONNÉES PIC X(4) EXTERNAL.
       01 N PIC 9 VALUE 0.
       01 N-E PIC Z.
       PROCEDURE DIVISION.
       P1.
           ADD 1 TO N
           MOVE N TO N-E
           DISPLAY DONNÉES " " N-E
           GOBACK.
       END PROGRAM PRÜFUNG.
