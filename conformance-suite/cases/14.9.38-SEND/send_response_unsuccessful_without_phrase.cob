      *>--- conformance-case
      *> id: send_response_unsuccessful_without_phrase
      *> rules: [GR-14.9.38.4-3, GR-14.9.38.4-7]
      *> accept: {from: 2023}
      *> requires: [A.3-4, A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.9.38.4 GR3 for format 2, the SEND to a requestor. T
      *> is null and identifies no run unit, so by GR7 an exception
      *> condition "is raised, and the execution of the SEND statement
      *> is unsuccessful".
      *> GR3 b) 2.: without ON EXCEPTION and without a WHEN phrase the
      *> applicable USE declarative is executed, then control goes to
      *> the end of the SEND: DECL, AFTER 1.
      *> GR3 a): with ON EXCEPTION, imperative-statement-1 gets
      *> control, and b) with its declarative does not apply: ON EXC,
      *> AFTER 2.
      *> GR3 b) 1.: the WHEN phrase of the exception-checking PERFORM
      *> comes before the declarative, then control goes to the end of
      *> the SEND: WHEN, AFTER 3.
      *> GR3 b) 2. again: the WHEN phrase of the last PERFORM names
      *> another condition, so there is "no applicable WHEN phrase" and
      *> the declarative is executed: DECL, AFTER 4. Fails if any
      *> exception-checking PERFORM round the SEND keeps it out.
      *> WHEN and USE name EC-MCS, the level 2 name, because the name
      *> in GR7, EC-MCS-NO-RECEIVER, is not in Table 13. Fails if the
      *> SEND is unsuccessful but no exception condition is raised, if
      *> the declarative runs besides ON EXCEPTION, or if format 2 goes
      *> to its end only.
       >>TURN EC-MCS CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDRNOP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 R PIC X(6) VALUE "ANSWER".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-MCS.
       D-P.
           DISPLAY "DECL".
       END DECLARATIVES.
       MAIN-S SECTION.
       M-P.
           SET T TO NULL
           SEND TO T FROM R END-SEND
           DISPLAY "AFTER 1"
           SEND TO T FROM R
               ON EXCEPTION DISPLAY "ON EXC"
           END-SEND
           DISPLAY "AFTER 2"
           PERFORM
               SEND TO T FROM R END-SEND
               DISPLAY "AFTER 3"
           WHEN EC-MCS
               DISPLAY "WHEN"
           END-PERFORM
           PERFORM
               SEND TO T FROM R END-SEND
               DISPLAY "AFTER 4"
           WHEN EC-RANGE
               DISPLAY "WRONG WHEN"
           END-PERFORM
           DISPLAY "END"
           STOP RUN.
