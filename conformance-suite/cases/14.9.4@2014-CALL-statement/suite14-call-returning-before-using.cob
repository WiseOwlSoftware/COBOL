      *>--- conformance-case
      *> id: suite14-call-returning-before-using
      *> rules: [2002-FMT-14.8.4.1, 2014-FMT-14.9.4.1]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: suite14_call_three_formats
      *> source-format: fixed
      *>---
      *> The general format of §2014:14.9.4.1 (§2002:14.8.4.1) prints
      *> the USING phrase before the RETURNING phrase, and §2014:5.2
      *> has the phrases "written in the compilation group in the
      *> sequence given in the general format". The CALL writes
      *> RETURNING first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W2E880DA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "AAA".
       01 B PIC X(3) VALUE "BBB".
       01 N PIC 9(3) VALUE 7.
       01 M PIC 9(3) VALUE 0.
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "W14CF1" RETURNING M USING BY REFERENCE A BY CONTENT B
               ON OVERFLOW DISPLAY "NOT FOUND"
           END-CALL
           MOVE M TO E
           DISPLAY "1 " A " " B E
           MOVE "AAA" TO A
           MOVE 0 TO M
           CALL "W14CF1" USING A CONTENT B RETURNING M
               ON EXCEPTION DISPLAY "NOT FOUND"
               NOT ON EXCEPTION DISPLAY "FOUND"
           END-CALL
           MOVE M TO E
           DISPLAY "2 " A " " B E
           CALL "W14CF3" AS NESTED USING BY REFERENCE A OMITTED
               BY CONTENT N + 1 BY VALUE N
           END-CALL
           DISPLAY "3 " A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W14CF1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA PIC X(3).
       01 LB PIC X(3).
       01 LR PIC 9(3).
       PROCEDURE DIVISION USING LA LB RETURNING LR.
       SUB-P.
           MOVE LB TO LA
           MOVE "ZZZ" TO LB
           MOVE 8 TO LR
           GOBACK.
       END PROGRAM W14CF1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W14CF3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC ZZ9.
       LINKAGE SECTION.
       01 LA PIC X(3).
       01 LB PIC X(3).
       01 LC PIC 9(3).
       01 LD PIC 9(3).
       PROCEDURE DIVISION USING BY REFERENCE LA OPTIONAL LB
               BY REFERENCE LC BY VALUE LD.
       SUB-P.
           IF LB IS OMITTED DISPLAY "OMITTED" END-IF
           MOVE LC TO E
           DISPLAY "CONTENT" E
           MOVE LD TO E
           DISPLAY "VALUE" E
           MOVE "NEW" TO LA
           GOBACK.
       END PROGRAM W14CF3.
       END PROGRAM W2E880DA.
