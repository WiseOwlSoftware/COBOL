      *>--- conformance-case
      *> id: suite02_file_name_without_global_is_local
      *> rules: [GR-13.4.5.1-p2, 2014-GR-13.4.4-p2, 2002-GR-13.3.4-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.4.5.1 p2 (§2014:13.4.4 and §2002:13.3.4 the same):
      *> "The file description entry also determines whether a
      *> file-name is a local name or a global name."
      *> R7AFLO and R7AFLM, which it contains, each have a file FA;
      *> only the entry of R7AFLO has GLOBAL. The name FA of R7AFLM is
      *> local, so R7AFLI, contained in R7AFLM and without a file of
      *> its own, refers to the file of R7AFLO and reads OUTER. A
      *> compiler that makes the name of R7AFLM known to R7AFLI reads
      *> INNER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7AFLO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "R7AFLO.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FA IS GLOBAL.
       01  FA-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  W PIC X(5) GLOBAL.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FA
           MOVE "OUTER" TO FA-REC
           WRITE FA-REC
           CLOSE FA
           CALL "R7AFLM"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7AFLM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "R7AFLM.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  FM-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FA
           MOVE "INNER" TO FM-REC
           WRITE FM-REC
           CLOSE FA
           CALL "R7AFLI"
           OPEN INPUT FA
           READ FA INTO W AT END MOVE "NONE" TO W END-READ
           DISPLAY "R7AFLM " W
           CLOSE FA
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7AFLI.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN INPUT FA
           READ FA INTO W AT END MOVE "NONE" TO W END-READ
           DISPLAY "R7AFLI " W
           CLOSE FA
           GOBACK.
       END PROGRAM R7AFLI.
       END PROGRAM R7AFLM.
       END PROGRAM R7AFLO.
