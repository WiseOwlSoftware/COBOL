      *>--- conformance-case
      *> id: send_unsuccessful_without_phrase
      *> rules: [GR-14.9.38.4-3, GR-14.9.38.4-5, FMT-14.9.38.2]
      *> accept: {from: 2023}
      *> requires: [A.3-4, A.3-46]
      *> source-format: fixed
      *>---
      *> Fails if an unsuccessful SEND without ON EXCEPTION ends the
      *> run, or if control does not come back from WHEN to the end of
      *> the SEND.
      *> §2023:14.9.38.4 GR3 b) 3.: without a WHEN phrase and a
      *> declarative "control is transferred to the end of the SEND
      *> statement": AFTER 1.
      *> GR3 b) 1.: the WHEN phrase of the exception-checking PERFORM
      *> that names the condition gets control, then "control is then
      *> transferred to the end of the SEND statement": WHEN, then AFTER
      *> 2. No message server of the name is running (GR5,
      *> EC-MCS-NO-SERVER).
      *> GR3 b) 3. in format 2: T is null and identifies no requestor,
      *> so the SEND is unsuccessful (GR7), and with neither phrase nor
      *> declarative control goes to its end: AFTER 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDNOPH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 R PIC X(7) VALUE "REQUEST".
       PROCEDURE DIVISION.
       M-P.
           SEND "NO-SUCH-SERVER-24" FROM R RETURNING T END-SEND
           DISPLAY "AFTER 1"
           PERFORM
               SEND "NO-SUCH-SERVER-24" FROM R RETURNING T END-SEND
               DISPLAY "AFTER 2"
           WHEN EC-MCS-NO-SERVER
               DISPLAY "WHEN"
           END-PERFORM
           SET T TO NULL
           SEND TO T FROM R END-SEND
           DISPLAY "AFTER 3"
           DISPLAY "END"
           STOP RUN.
