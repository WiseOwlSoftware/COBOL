*>--- conformance-case
*> id: pb8080_declarative_completion_sort
*> rules: [GR-14.6.13.1.2-1, GR-14.9.40.4-17, 2014-GR-14.6.12.1.1-1,
*>    2014-GR-14.9.36.3-17, 2002-GR-14.5.12.1.1-1, 2002-GR-14.8.36.3-16]
*> accept: {from: 2002}
*> requires: [A.3-46]
*> source-format: free
*> portable: unverified
*>---
      *> When a declarative completes normally, by edition, seen in a SORT
      *> whose input procedure ran it: "If a USE procedure invoked while a
      *> format 1 SORT statement is active does not complete normally, the
      *> SORT statement is terminated" (§2002:14.8.36.3 GR16,
      *> §2014:14.9.36.3 GR17, §2023:14.9.40.4 GR17).
      *>
      *> THE RULE OF COBOL-2002 AND COBOL-2014 (§2002:14.5.12.1.1 GR1,
      *> §2014:14.6.12.1.1 GR1) names statements only: none of "An EXIT
      *> FUNCTION, EXIT METHOD, EXIT PROGRAM, GOBACK, RESUME, or STOP
      *> statement that is specified in this function, method, or program is
      *> executed within the scope of the declarative". COBOL-2023 adds "or
      *> a fatal exception occurs within the scope of the declarative"
      *> (§2023:14.6.13.1.2 GR1).
      *>
      *> Every leg releases B, raises the nonfatal EC-USER-xxx, whose
      *> declarative runs to its end, and then releases A. A SORT that goes
      *> on prints INPUT GOES ON and returns A and B; a terminated one does
      *> neither and control goes to the statement after it.
      *>   L1: the declarative does nothing else. Normal at every edition:
      *>       the SORT goes on. Without this leg a SORT that always ended
      *>       would pass the others.
      *>   L2: its ADD overflows N, and the ON SIZE ERROR phrase takes the
      *>       fatal EC-SIZE-TRUNCATION, whose checking is on. No statement
      *>       of the list is executed: normal at COBOL-2002 and COBOL-2014,
      *>       the SORT goes on. A fatal exception occurred: not normal at
      *>       COBOL-2023, the SORT ends.
      *>   L3: it CALLs a program whose ON SIZE ERROR phrase takes the
      *>       fatal EC-SIZE-ZERO-DIVIDE. As L2: "within the scope of the
      *>       declarative" covers what the declarative activates.
      *>   L4: L2 with EC-SIZE-TRUNCATION not turned on in the
      *>       declarative. The phrase itself enables the checking of the
      *>       size error condition (§2002:14.6.4, §2014:14.7.4,
      *>       §2023:14.7.5), so the answers are L2's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8080S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "PB8080S.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD S.
       01 SR PIC X.
       WORKING-STORAGE SECTION.
       01 LEG PIC 9.
       01 LEG-X PIC X.
       01 N PIC 9 VALUE 9.
       01 E PIC X.
       >>TURN EC-USER-PLAIN EC-USER-SIZE EC-USER-CALL EC-USER-OFF EC-SIZE-TRUNCATION CHECKING ON
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-PLAIN SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-PLAIN.
       D-PLAIN-1.
           DISPLAY "L" LEG-X " USE".
       D-SIZE SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-SIZE.
       D-SIZE-1.
           ADD 1 TO N
               ON SIZE ERROR DISPLAY "L" LEG-X " SIZE ERROR PHRASE"
           END-ADD.
           DISPLAY "L" LEG-X " USE END".
       D-CALL SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-CALL.
       D-CALL-1.
           CALL "PB8080SUB".
           DISPLAY "L" LEG-X " USE END".
       >>TURN EC-SIZE-TRUNCATION CHECKING OFF
       D-OFF SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-OFF.
       D-OFF-1.
           ADD 1 TO N
               ON SIZE ERROR DISPLAY "L" LEG-X " SIZE ERROR PHRASE"
           END-ADD.
           DISPLAY "L" LEG-X " USE END".
       END DECLARATIVES.
       M SECTION.
       M-1.
           PERFORM VARYING LEG FROM 1 BY 1 UNTIL LEG > 4
               MOVE LEG TO LEG-X
               MOVE "N" TO E
               SORT S ON ASCENDING KEY SR
                   COLLATING SEQUENCE IS ISO-SEQ
                   INPUT PROCEDURE IS INP
                   OUTPUT PROCEDURE IS OUTP
               DISPLAY "L" LEG-X " AFTER SORT"
           END-PERFORM.
           STOP RUN.
       INP SECTION.
       INP-1.
           MOVE "B" TO SR.
           RELEASE SR.
           EVALUATE LEG
               WHEN 1 RAISE EXCEPTION EC-USER-PLAIN
               WHEN 2 RAISE EXCEPTION EC-USER-SIZE
               WHEN 3 RAISE EXCEPTION EC-USER-CALL
               WHEN 4 RAISE EXCEPTION EC-USER-OFF
           END-EVALUATE.
           DISPLAY "L" LEG-X " INPUT GOES ON".
           MOVE "A" TO SR.
           RELEASE SR.
       OUTP SECTION.
       OUTP-1.
           PERFORM UNTIL E = "Y"
               RETURN S
                   AT END MOVE "Y" TO E
                   NOT AT END DISPLAY "L" LEG-X " RECORD " SR
               END-RETURN
           END-PERFORM.
       END PROGRAM PB8080S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8080SUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z PIC 9 VALUE 0.
       01 Q PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       M SECTION.
       M-1.
           DIVIDE Z INTO Q
               ON SIZE ERROR DISPLAY "SUB SIZE ERROR PHRASE"
           END-DIVIDE.
           GOBACK.
       END PROGRAM PB8080SUB.
