      *>--- conformance-case
      *> id: return_performed_from_two_output_procedures
      *> rules: [GR-14.9.34.4-1, GR-14.9.34.4-3, 2014-GR-14.9.32.3-1,
      *>    2014-GR-14.9.32.3-3, 2002-GR-14.8.32.3-1,
      *>    2002-GR-14.8.32.3-3]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.9.34.4 GR1 (§2014:14.9.32.3 GR1, §2002:14.8.32.3 GR1):
      *> a RETURN is executed "within the range of an output procedure";
      *> "at any other time, the EC-FLOW-RETURN exception condition is
      *> set to exist." GR3: after the at end condition "no RETURN
      *> statement may be executed as part of the current output
      *> procedure".
      *> Both SORT statements name the same sort file. Each output
      *> procedure performs GET-ALL, which stands outside of both, so
      *> its RETURN statements are within the range of the procedure
      *> that performs it. GET-ALL ends at the at end condition; the
      *> second output procedure is another one, so it may return its
      *> records.
      *> Fails with a name of an exception condition if the range is
      *> taken for the text of the output procedure (EC-FLOW-RETURN), or
      *> if the at end condition of the first SORT is remembered in the
      *> second (EC-SORT-MERGE-RETURN).
       >>TURN EC-FLOW-RETURN EC-SORT-MERGE-RETURN CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031RTP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "m1031rtp.srt".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 SF-R.
          05 SF-K PIC 9.
          05 SF-T PIC X(6).
       WORKING-STORAGE SECTION.
       01 AT-END-SWITCH PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-RETURN
               EC-SORT-MERGE-RETURN.
       D-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           SORT SF ON ASCENDING KEY SF-K
               INPUT PROCEDURE IS IN-1
               OUTPUT PROCEDURE IS OUT-1
           SORT SF ON DESCENDING KEY SF-K
               INPUT PROCEDURE IS IN-2
               OUTPUT PROCEDURE IS OUT-2
           DISPLAY "END"
           STOP RUN.
       IN-1 SECTION.
       IN-1-P.
           MOVE "2SECOND" TO SF-R
           RELEASE SF-R
           MOVE "1FIRST" TO SF-R
           RELEASE SF-R.
       OUT-1 SECTION.
       OUT-1-P.
           DISPLAY "OUTPUT PROCEDURE 1"
           PERFORM GET-ALL.
       IN-2 SECTION.
       IN-2-P.
           MOVE "3THIRD" TO SF-R
           RELEASE SF-R
           MOVE "4FOURTH" TO SF-R
           RELEASE SF-R.
       OUT-2 SECTION.
       OUT-2-P.
           DISPLAY "OUTPUT PROCEDURE 2"
           PERFORM GET-ALL.
       GET-ALL SECTION.
       GET-ALL-P.
           MOVE "N" TO AT-END-SWITCH
           PERFORM UNTIL AT-END-SWITCH = "Y"
               RETURN SF
                   AT END MOVE "Y" TO AT-END-SWITCH
                   NOT AT END DISPLAY SF-T
               END-RETURN
           END-PERFORM.
