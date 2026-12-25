      *>--- conformance-case
      *> id: purge-updates-the-error-key-85
      *> rules: [1985-GR-XIV.3.4.4-3]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.3.4.4 GR3: "The content of the status key data item
      *> and the content of the error key data item (if applicable) of
      *> the area referenced by cd-name-1 are updated by the MCS."
      *> §1985:XIV.2.2.5: "One or more destinations unknown. Action
      *> completed for known destinations."
      *> QZNODEST is defined to no message control system, so it is an
      *> unknown destination: the PURGE statement sets the status key to
      *> 20 (Table 1) and the error key to 1 (Table 2). Both hold a Z
      *> before it, which a PURGE that updates nothing leaves.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRGERRK.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  COUT FOR OUTPUT
           DESTINATION COUNT IS CNT
           TEXT LENGTH IS LEN
           STATUS KEY IS STAT
           ERROR KEY IS ERR
           SYMBOLIC DESTINATION IS DEST.
       PROCEDURE DIVISION.
       M-P.
           MOVE 1 TO CNT.
           MOVE "ZZ" TO STAT.
           MOVE "Z" TO ERR.
           MOVE "QZNODEST" TO DEST.
           PURGE COUT.
           DISPLAY "STATUS " STAT " ERROR " ERR.
           STOP RUN.
