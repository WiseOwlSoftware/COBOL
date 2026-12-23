      *>--- conformance-case
      *> id: 2002-DOC-B_1-136
      *> rules: [2002-DOC-B.1-136, 2014-DOC-A.1-150]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:12.3.6.3 GR3b with docs/conformance 2002-DOC-B.1-136:
      *> no storage of a file in a SAME SORT AREA clause is allocated
      *> to the sort. F3 shares its record area with F5 (SAME RECORD
      *> AREA), which stays open during the sort, so a sort that
      *> borrowed the area of F3 would change the record the input
      *> and output procedures read there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEREC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F3 ASSIGN TO "f3.dat".
           SELECT F5 ASSIGN TO "f5.dat".
           SELECT OU ASSIGN TO "ou.dat".
           SELECT SD1 ASSIGN TO "sd1.dat".
       I-O-CONTROL.
           SAME RECORD AREA FOR F3 F5
           SAME SORT AREA FOR SD1 F3.
       DATA DIVISION.
       FILE SECTION.
       FD F3.
       01 R3 PIC X(10).
       FD F5.
       01 R5 PIC X(10).
       FD OU.
       01 RO PIC X(10).
       SD SD1.
       01 RS PIC X(10).
       WORKING-STORAGE SECTION.
       01 I PIC 9(4).
       01 BAD PIC 9(4) VALUE 0.
       01 EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F5
           SORT SD1 ON ASCENDING KEY RS
               INPUT PROCEDURE IS INP
               OUTPUT PROCEDURE IS OUTP
           CLOSE F5
           DISPLAY "BAD " BAD
           STOP RUN.
       INP.
           MOVE "KEEP-F5-IN" TO R5
           PERFORM VARYING I FROM 1000 BY -1 UNTIL I = 0
               MOVE SPACES TO RS
               MOVE I TO RS
               RELEASE RS
               IF R5 NOT = "KEEP-F5-IN" ADD 1 TO BAD END-IF
           END-PERFORM
           DISPLAY "INP " R5.
       OUTP.
           MOVE 0 TO I
           PERFORM UNTIL EOF-SW = "Y"
               RETURN SD1 AT END MOVE "Y" TO EOF-SW
               NOT AT END
                   ADD 1 TO I
                   IF R5 NOT = "KEEP-F5-IN" ADD 1 TO BAD END-IF
               END-RETURN
           END-PERFORM
           DISPLAY "OUTP " R5 " " I.
