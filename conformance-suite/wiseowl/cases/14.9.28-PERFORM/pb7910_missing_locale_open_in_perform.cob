      *>--- conformance-case
      *> id: pb7910_missing_locale_open_in_perform
      *> rules: [GR-8.2.1-p11, GR-14.9.28.4-17]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.4 GR17: "If during the execution of
      *> imperative-statement-1 an exception condition associated with
      *> a WHEN phrase is raised, imperative-statement-2 is executed."
      *> The condition is §2023:8.2.1's EC-LOCALE-MISSING, raised by the
      *> OPEN whose key sequence names a locale that is not available,
      *> and the I-O status is set "prior to the execution of any
      *> applicable exception processing statements" (§2023:9.1.13.1):
      *> the WHEN phrase sees an unsuccessful status. The leg fails if
      *> the OPEN succeeds or the status is stale. RESUME goes on with
      *> the statement after the OPEN (§2023:14.6.13.1.3 GR4 NOTE 1:
      *> the condition is fatal, so the run unit ends without it).
       >>TURN EC-LOCALE-MISSING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7910D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET BAD IS LOCALE XX
           LOCALE XX IS "xx-NOWHERE".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO "PB7910D"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC RECORD KEY IS IX-K
               COLLATING SEQUENCE OF IX-K IS BAD
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD IX.
       01 IXR.
          02 IX-K PIC X(2).
          02 IX-D PIC X(2).
       WORKING-STORAGE SECTION.
       01 FS PIC XX VALUE "??".
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               OPEN OUTPUT IX
               DISPLAY "RESUMED"
           WHEN EC-LOCALE-MISSING
               IF FS = "??" OR FS (1:1) = "0"
                   DISPLAY "RAISED, STATUS " FS
               ELSE
                   DISPLAY "RAISED, UNSUCCESSFUL"
               END-IF
               RESUME AT NEXT STATEMENT
           END-PERFORM
           DISPLAY "END"
           STOP RUN.
