      *>--- conformance-case
      *> id: send-replacing-without-advancing-85
      *> rules: [1985-FMT-XIV.3.6.2, 2002-FMT-A.2.6.1]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.3.6.2 (§2002:A.2.6.1), format 2: the ADVANCING
      *> phrase and [REPLACING LINE] are two brackets, so REPLACING
      *> LINE may be written where the ADVANCING phrase is left out.
      *> No statement reaches the SENDs: the destinations are the
      *> implementor's. The program is translated and shows its line.
      *> Fails if REPLACING is taken only as the end of an ADVANCING
      *> phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDREP85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-A PIC X(5) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  COUT FOR OUTPUT
           DESTINATION COUNT IS OUT-CNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STAT
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SEND REPLACING LINE".
           STOP RUN.
       NEVER-REACHED.
           SEND COUT FROM T-A WITH EMI REPLACING LINE.
           SEND COUT FROM T-A WITH EGI REPLACING.
