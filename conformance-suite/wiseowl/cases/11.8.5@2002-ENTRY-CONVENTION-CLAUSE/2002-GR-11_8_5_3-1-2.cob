      *>--- conformance-case
      *> id: 2002-GR-11_8_5_3-1-2
      *> rules: [2002-GR-11.8.5.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:11.8.5.3 GR1: the clause specifies the convention for
      *> activating the runtime element of the source element that
      *> writes it. ECSUB writes ENTRY-CONVENTION IS COBOL (WiseOwl's
      *> one defined name, docs/conformance 2002-DOC-B.1-44), so it is
      *> activated by the COBOL convention: the CALL literal in another
      *> case reaches it (8.3.1.1.1) and the arguments pass by
      *> reference, and its working storage persists across calls.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(3) VALUE 5.
       01 WS-ED  PIC ZZ9.
       PROCEDURE DIVISION.
           CALL "ecsub" USING WS-NUM
               ON EXCEPTION DISPLAY "MISSED"
           END-CALL
           MOVE WS-NUM TO WS-ED
           DISPLAY WS-ED
           CALL "EcSub" USING WS-NUM
               ON EXCEPTION DISPLAY "MISSED"
           END-CALL
           MOVE WS-NUM TO WS-ED
           DISPLAY WS-ED
           STOP RUN.
       END PROGRAM ECMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECSUB.
       OPTIONS.
           ENTRY-CONVENTION IS COBOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 N-E PIC X.
       LINKAGE SECTION.
       01 LK-NUM PIC 9(3).
       PROCEDURE DIVISION USING LK-NUM.
           ADD 1 TO N
           MOVE N TO N-E
           DISPLAY "IN SUB " N-E
           ADD 37 TO LK-NUM
           GOBACK.
       END PROGRAM ECSUB.
