      *>--- conformance-case
      *> id: SR-8_3_2_2-p7
      *> rules: [SR-8.3.2.2-p7, 2014-SR-8.3.1.1.1-p7,
      *>    2002-SR-8.3.1.1.1-p7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.2 p7, §2014:8.3.1.1.1 p7, §2002:8.3.1.1.1 p7: "The
      *> implementor shall specify whether extended letters may be
      *> specified in user-defined words externalized to the operating
      *> environment." WiseOwl COBOL's word is yes (DOC-A.1-219,
      *> 2014-DOC-A.1-201, 2002-DOC-B.1-182): an EXTERNAL item and a
      *> program-name hold them, and CALL finds the program in either
      *> case.
      *> Fails if one of the names is refused, if the two programs have
      *> an item each, or if a CALL finds no program.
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
