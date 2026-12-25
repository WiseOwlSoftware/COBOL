      *>--- conformance-case
      *> id: strong14-commit-contained-recursive
      *> rules: [SR-14.9.7.3-1]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: strong14-commit-placement-legal
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *>---
      *> §2023:14.9.7.3 SR1: "This statement shall not be specified in
      *> a recursive source element." The program that has the
      *> statement is contained in a recursive program, and the
      *> RECURSIVE clause makes the program and any programs contained
      *> within it recursive. Fails if the marked line is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CMM.
       PROCEDURE DIVISION.
           DISPLAY "COMMIT PLACES"
           GOBACK.
       END PROGRAM S14CMM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CMS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SWK ASSIGN TO "s14cm-sort".
           SELECT M1 ASSIGN TO "s14cm-m1" ORGANIZATION IS SEQUENTIAL.
           SELECT M2 ASSIGN TO "s14cm-m2" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD SWK.
       01 SW-REC.
           05 SW-KEY PIC 9.
       FD M1.
       01 M1-REC PIC 9.
       FD M2.
       01 M2-REC PIC 9.
       WORKING-STORAGE SECTION.
       01 AT-END-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           COMMIT
           SORT SWK ON ASCENDING KEY SW-KEY
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN.
           MERGE SWK ON ASCENDING KEY SW-KEY
               USING M1 M2
               OUTPUT PROCEDURE IS DRAIN2.
           COMMIT.
           GOBACK.
       FEED.
           MOVE 1 TO SW-KEY
           RELEASE SW-REC.
           CONTINUE.
       DRAIN.
           RETURN SWK AT END MOVE "Y" TO AT-END-SW END-RETURN.
           CONTINUE.
       DRAIN2.
           RETURN SWK AT END MOVE "Y" TO AT-END-SW END-RETURN.
           CONTINUE.
       END PROGRAM S14CMS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CMR IS RECURSIVE.
       PROCEDURE DIVISION.
       P1.
           CONTINUE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CMC.
       PROCEDURE DIVISION.
       P2.
<<         COMMIT.
       END PROGRAM S14CMC.
       END PROGRAM S14CMR.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. S14CMF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9.
       PROCEDURE DIVISION RETURNING RES.
       P3.
           CONTINUE.
       END FUNCTION S14CMF.
