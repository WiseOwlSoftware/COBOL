      *>--- conformance-case
      *> id: w85_pb7175_destination_count_invalid
      *> rules: [1985-GR-XIV.2.2.4-17, 1985-GR-XIV.2.2.4-21,
      *>    1985-GR-XIV.2.2.5-T1, 1985-GR-XIV.2.2.5-p1,
      *>    1985-GR-XIV.3.4.4-3, 1985-GR-XIV.3.6.4-4,
      *>    2002-GR-A.1.2.3-17]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> A portable witness (kb/Work PB7175): a destination
      *> count outside the range the CD allows is an error the MCS
      *> reports before any queue or destination is consulted. "During
      *> the execution of a SEND, PURGE, ENABLE OUTPUT, or DISABLE
      *> OUTPUT statement, the content of the data item referenced by
      *> data-name-1 will indicate to the MCS the number of symbolic
      *> destinations that are to be used", and when it is outside the
      *> range 1 through integer-1 "an error condition is indicated,
      *> no action is taken for any destination, and the execution of
      *> the SEND ... statement is terminated" (§1985:XIV.2.2.4
      *> GR17). Table 1 (§1985:XIV.2.2.5 p1, page XIV-15) gives that
      *> condition the status key 30, "Destination count invalid. No
      *> action taken." (GR21), and the MCS updates the status key of
      *> the CD as part of the SEND (§1985:XIV.3.6.4 GR4) and the PURGE
      *> (§1985:XIV.3.4.4 GR3).
      *> The program may be "scheduled for execution through the
      *> normal means available in the program's operating
      *> environment" (§1985:II.7.3.1.1), so it runs
      *> its statements itself. The TEXT LENGTH is the size of the
      *> sending item, so no text-length condition exists, and the
      *> destination count is the only invalid item: the line the run
      *> shows is 30 under every implementor. Only the 30 line of
      *> Table 1 is shown; the other lines turn on queues and
      *> destinations the implementor defines.
      *> §2002:A.1.2.3 GR17 and table A.1 have the same rule and line.
      *> COUT1 has no table, so one destination is assumed (count 0
      *> and count 2, below and above the range 1 through 1). Fails
      *> if the upper bound is tested only when there is a table;
      *> COUT2 has DESTINATION TABLE OCCURS 2 TIMES (count 0 and count
      *> 3, below and above the range 1 through 2, for SEND, and
      *> count 0 for PURGE).
      *> A SEND statement of format 1, without an indicator, stores the
      *> status key as well: ZZ would stay if only format 2 did.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7175A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG PIC X(10) VALUE "HELLOWORLD".
       COMMUNICATION SECTION.
       CD  COUT1 FOR OUTPUT
           DESTINATION COUNT IS CNT1
           TEXT LENGTH IS LEN1
           STATUS KEY IS STAT1
           ERROR KEY IS ERR1
           SYMBOLIC DESTINATION IS DEST1.
       CD  COUT2 FOR OUTPUT
           DESTINATION COUNT IS CNT2
           TEXT LENGTH IS LEN2
           STATUS KEY IS STAT2
           DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS ERR2
           SYMBOLIC DESTINATION IS DEST2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 10 TO LEN1.
           MOVE 0 TO CNT1.
           SEND COUT1 FROM MSG WITH EMI.
           DISPLAY "LEVEL 1 COUNT 0 STATUS " STAT1.
           MOVE 2 TO CNT1.
           MOVE "ZZ" TO STAT1.
           SEND COUT1 FROM MSG WITH EMI.
           DISPLAY "LEVEL 1 COUNT 2 STATUS " STAT1.
           MOVE 0 TO CNT1.
           MOVE "ZZ" TO STAT1.
           SEND COUT1 FROM MSG.
           DISPLAY "FORMAT 1 COUNT 0 STATUS " STAT1.
           MOVE 10 TO LEN2.
           MOVE 0 TO CNT2.
           SEND COUT2 FROM MSG WITH EMI.
           DISPLAY "TABLE COUNT 0 STATUS " STAT2.
           MOVE 3 TO CNT2.
           SEND COUT2 FROM MSG WITH EMI.
           DISPLAY "TABLE COUNT 3 STATUS " STAT2.
           MOVE 0 TO CNT2.
           PURGE COUT2.
           DISPLAY "PURGE COUNT 0 STATUS " STAT2.
           STOP RUN.
