      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-8-only-receive
      *> rules: [2002-GR-A.1.2.3-8, 2002-GR-A.1.2.3-9, 2002-GR-A.2.1.3-2]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR8: "The content of the data item referenced by
      *> data-name-5 is not updated by the MCS other than as part of the
      *> execution of a RECEIVE statement" (MESSAGE DATE); GR9 says the
      *> same of data-name-6 (MESSAGE TIME). §2002:A.2.1.3 GR2: testing
      *> the queue "causes the content of the data items referenced by
      *> data-name-10 (STATUS KEY) and data-name-11 (MESSAGE COUNT) ... to
      *> be appropriately updated".
      *> The program presets the date, time, status key and count and runs
      *> ACCEPT MESSAGE COUNT against queue Q1. Whatever the MCS holds of
      *> Q1 (§2002:A.1.2.3 GR4):
      *> - the date and time keep their preset content (not a RECEIVE);
      *> - the status key is one table A.1 (§2002:A.1.2.4) lists for
      *>   ACCEPT MESSAGE COUNT: 00, 20 (queue unknown, no action taken)
      *>   or an implementor-defined 9x, never the preset ZZ;
      *> - with status 20 ("No action taken") the count keeps its preset.
      *> DISABLE INPUT and ENABLE INPUT of the same queue are no
      *> RECEIVE either, and the date and time are kept after each.
      *> An implementation that writes the date or time outside a RECEIVE,
      *> leaves the status key alone or changes the count of an unknown
      *> queue prints another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GR8OR.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CIN FOR INPUT
           SYMBOLIC QUEUE IS IN-Q
           MESSAGE DATE IS IN-DATE
           MESSAGE TIME IS IN-TIME
           STATUS KEY IS IN-STAT
           MESSAGE COUNT IS IN-CNT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "Q1" TO IN-Q.
           MOVE 123456 TO IN-DATE.
           MOVE 12345678 TO IN-TIME.
           MOVE "ZZ" TO IN-STAT.
           MOVE 999999 TO IN-CNT.
           ACCEPT CIN MESSAGE COUNT.
           PERFORM SHOW-DATE-TIME.
           IF IN-STAT = "00" OR IN-STAT = "20"
              OR IN-STAT (1:1) = "9"
               DISPLAY "STATUS SET"
           ELSE
               DISPLAY "STATUS " IN-STAT
           END-IF.
           IF IN-STAT = "20" AND IN-CNT NOT = 999999
               DISPLAY "COUNT CHANGED"
           ELSE
               DISPLAY "COUNT AS TABLE A.1"
           END-IF.
           DISABLE INPUT CIN.
           DISPLAY "AFTER DISABLE".
           PERFORM SHOW-DATE-TIME.
           ENABLE INPUT CIN.
           DISPLAY "AFTER ENABLE".
           PERFORM SHOW-DATE-TIME.
           STOP RUN.
       SHOW-DATE-TIME.
           IF IN-DATE = 123456
               DISPLAY "DATE KEPT"
           ELSE
               DISPLAY "DATE CHANGED"
           END-IF.
           IF IN-TIME = 12345678
               DISPLAY "TIME KEPT"
           ELSE
               DISPLAY "TIME CHANGED"
           END-IF.
