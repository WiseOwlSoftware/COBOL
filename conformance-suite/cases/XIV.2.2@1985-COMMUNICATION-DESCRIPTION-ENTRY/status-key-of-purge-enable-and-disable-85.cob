      *>--- conformance-case
      *> id: status-key-of-purge-enable-and-disable-85
      *> rules: [1985-GR-XIV.2.2.4-21, 1985-GR-XIV.2.2.5-p1,
      *>    1985-GR-XIV.2.2.5-T1, 1985-GR-XIV.3.4.4-3]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.2.2.4 GR21: "The content of the data item referenced
      *> by data-name-3, indicates the status condition of the
      *> previously executed SEND, PURGE, ENABLE OUTPUT, or DISABLE
      *> OUTPUT statement."
      *> §1985:XIV.2.2.5: "Destination count invalid. No action taken."
      *> §1985:XIV.3.4.4 GR3: "The content of the status key data item
      *> and the content of the error key data item (if applicable) of
      *> the area referenced by cd-name-1 are updated by the MCS."
      *> The count 0 is outside the range 1 through 2 that the CD
      *> allows, whatever destinations the message control system knows,
      *> so each statement completes with the status key 30 (Table 1,
      *> page XIV-15, whose line 30 is marked for each of them). The
      *> program sets the status key to ZZ before each one, so a
      *> statement that does not update it shows ZZ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STATPED.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  COUT FOR OUTPUT
           DESTINATION COUNT IS CNT
           TEXT LENGTH IS LEN
           STATUS KEY IS STAT
           DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS ERR
           SYMBOLIC DESTINATION IS DEST.
       PROCEDURE DIVISION.
       M-P.
           MOVE 0 TO CNT.
           MOVE "ZZ" TO STAT.
           PURGE COUT.
           DISPLAY "PURGE   " STAT.
           MOVE "ZZ" TO STAT.
           ENABLE OUTPUT COUT.
           DISPLAY "ENABLE  " STAT.
           MOVE "ZZ" TO STAT.
           DISABLE OUTPUT COUT.
           DISPLAY "DISABLE " STAT.
           STOP RUN.
