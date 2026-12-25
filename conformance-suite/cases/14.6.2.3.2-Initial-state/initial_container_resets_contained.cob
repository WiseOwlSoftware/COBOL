      *>--- conformance-case
      *> id: initial_container_resets_contained
      *> rules: [GR-14.6.2.3.2-1, GR-14.6.2.3.2-2,
      *>    2002-GR-14.5.2.1.2.1-2, 2014-GR-14.6.2.1.2.1-2,
      *>    2002-GR-14.5.2.1.2.1-1, 2014-GR-14.6.2.1.2.1-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.6.2.3.2: "Static data is placed in the initial state:
      *> 1) The first time the function, method, or program in which it
      *> is described is activated in a run unit. 2) The first time the
      *> program in which it is described is activated after the
      *> execution of an activating statement referencing a program
      *> that possesses the initial attribute and directly or
      *> indirectly contains the program." OUTER is an initial program;
      *> it contains MIDDLE, which contains INNER. Neither is initial
      *> or recursive. Each counts its activations in static data, and
      *> MIDDLE leaves its file open. OUTER is called twice and calls
      *> MIDDLE twice each time. The first activation of each pass
      *> prints 1 (case 1 in pass 1, case 2 in pass 2, INNER as the
      *> indirectly contained one), the second 2. OPENED prints in both
      *> passes, because the file connector is initialized to no open
      *> mode. FREECOUNT is not contained in an initial program: its
      *> data keeps its value.
      *> Fails if pass 2 finds the last-used data: it then prints 3 and
      *> 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ICMAIN.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "PASS 1"
           CALL "OUTER"
           CALL "FREECOUNT"
           DISPLAY "PASS 2"
           CALL "OUTER"
           CALL "FREECOUNT"
           STOP RUN.
       END PROGRAM ICMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER IS INITIAL PROGRAM.
       PROCEDURE DIVISION.
       P1.
           CALL "MIDDLE"
           CALL "MIDDLE"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDDLE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT M-FILE ASSIGN TO "ICMID.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  M-FILE.
       01  M-REC     PIC X(4).
       WORKING-STORAGE SECTION.
       01  N         PIC 9 VALUE 0.
       01  N-X       PIC X.
       01  FS        PIC XX VALUE "--".
       PROCEDURE DIVISION.
       P1.
           ADD 1 TO N
           MOVE N TO N-X
           DISPLAY "MIDDLE " N-X
           IF N-X = "1"
               OPEN OUTPUT M-FILE
               IF FS = "00" DISPLAY "OPENED"
               ELSE DISPLAY "STATUS " FS END-IF
           END-IF
           CALL "INNER"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N         PIC 9 VALUE 0.
       01  N-X       PIC X.
       PROCEDURE DIVISION.
       P1.
           ADD 1 TO N
           MOVE N TO N-X
           DISPLAY "INNER " N-X
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM MIDDLE.
       END PROGRAM OUTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FREECOUNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N         PIC 9 VALUE 0.
       01  N-X       PIC X.
       PROCEDURE DIVISION.
       P1.
           ADD 1 TO N
           MOVE N TO N-X
           DISPLAY "FREECOUNT " N-X
           GOBACK.
       END PROGRAM FREECOUNT.
