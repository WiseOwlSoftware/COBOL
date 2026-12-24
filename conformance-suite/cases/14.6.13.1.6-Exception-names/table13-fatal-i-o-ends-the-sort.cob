      *>--- conformance-case
      *> id: table13-fatal-i-o-ends-the-sort
      *> rules: [GR-14.6.13.1.6-T13.55, GR-14.6.13.1.6-T13.56,
      *>     GR-14.6.13.1.6-T13.57, GR-14.6.13.1.6-T13.58]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.1.6 Table 13 gives EC-I-O-LINAGE,
      *> EC-I-O-LOGIC-ERROR (I-O status 4x), EC-I-O-PERMANENT-ERROR
      *> (3x) and EC-I-O-RECORD-CONTENT the category Fatal, and
      *> EC-I-O-RECORD-OPERATION the category nonfatal. The end of the
      *> run unit does not show the category, because "The implementor
      *> may either continue or terminate the execution of the run
      *> unit" after a fatal I-O status (9.1.13.1). A SORT statement
      *> shows it. A declarative does not complete normally if "a fatal
      *> exception occurs within the scope of the declarative"
      *> (14.6.13.1.2 1)), and "If a USE procedure invoked while a
      *> format 1 SORT statement is active does not complete normally,
      *> the SORT statement is terminated" (14.9.40.4 17)). In each leg
      *> the input procedure raises the nonfatal EC-USER-LEG; its
      *> declarative calls a program that meets the condition of the
      *> leg and resumes in its own WHEN phrase. Legs 1 to 4 meet a
      *> fatal condition: the SORT ends and control goes to the
      *> statement after it. Leg 5 meets the nonfatal one: the SORT
      *> goes on. The reading: the scope of the declarative covers the
      *> program that it calls, as in
      *> pb8080_declarative_completion_sort.
      *> Fails if a name is given the other category: SORT GOES ON
      *> prints for a name of legs 1 to 4, or does not for leg 5.
       >>TURN EC-USER-LEG CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOFATAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "IOFATAL.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  S.
       01  SR       PIC X.
       WORKING-STORAGE SECTION.
       01  LEG      PIC 9.
       01  LEG-X    PIC X.
       01  E        PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-LEG.
       D1-P.
           CALL "IOSUB" USING LEG-X.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           PERFORM VARYING LEG FROM 1 BY 1 UNTIL LEG > 5
               MOVE LEG TO LEG-X
               MOVE "N" TO E
               SORT S ON ASCENDING KEY SR
                   COLLATING SEQUENCE IS ISO-SEQ
                   INPUT PROCEDURE IS IN-PROC
                   OUTPUT PROCEDURE IS OUT-PROC
               DISPLAY "L" LEG-X " AFTER SORT"
           END-PERFORM
           STOP RUN.
       IN-PROC SECTION.
       I1.
           MOVE "B" TO SR
           RELEASE SR
           RAISE EXCEPTION EC-USER-LEG
           DISPLAY "L" LEG-X " SORT GOES ON".
       OUT-PROC SECTION.
       O1.
           PERFORM UNTIL E = "Y"
               RETURN S
                   AT END MOVE "Y" TO E
                   NOT AT END DISPLAY "L" LEG-X " RECORD " SR
               END-RETURN
           END-PERFORM.
       END PROGRAM IOFATAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOSUB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "NOFILE13.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR       PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS       PIC XX.
       LINKAGE SECTION.
       01  L        PIC X.
       PROCEDURE DIVISION USING L.
       P1.
           PERFORM
               EVALUATE L
                   WHEN "1" OPEN INPUT F
                   WHEN "2" CLOSE F
                   WHEN "3" RAISE EXCEPTION EC-I-O-RECORD-CONTENT
                   WHEN "4" RAISE EXCEPTION EC-I-O-LINAGE
                   WHEN "5" RAISE EXCEPTION EC-I-O-RECORD-OPERATION
               END-EVALUATE
           WHEN EC-I-O
               DISPLAY "L" L " "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               RESUME AT NEXT STATEMENT
           END-PERFORM
           GOBACK.
       END PROGRAM IOSUB.
